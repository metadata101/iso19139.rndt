package org.fao.geonet.schema.iso19139_rndt;

import com.google.common.base.Optional;
import jeeves.server.context.ServiceContext;
import org.fao.geonet.constants.Geonet;
import org.fao.geonet.domain.AbstractMetadata;
import org.fao.geonet.domain.Group;
import org.fao.geonet.domain.ISODate;
import org.fao.geonet.domain.MetadataDraft;
import org.fao.geonet.domain.MetadataType;
import org.fao.geonet.kernel.UpdateDatestamp;
import org.fao.geonet.kernel.datamanager.IMetadataSchemaUtils;
import org.fao.geonet.kernel.datamanager.draft.DraftMetadataManager;
import org.fao.geonet.kernel.search.IndexingMode;
import org.fao.geonet.kernel.search.submission.IDeletionSubmitter;
import org.fao.geonet.kernel.search.submission.IIndexSubmitter;
import org.fao.geonet.repository.GroupRepository;
import org.fao.geonet.utils.Xml;
import org.jdom.Element;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.HashMap;

/**
 * Metadata manager of the RNDT profile: RNDT rules when a record is inserted, on top of the working copies of
 * GeoNetwork 4. It replaces the core manager (bean "metadataManager", primary), so it extends DraftMetadataManager:
 * with BaseMetadataManager, editing an approved record changed the published record instead of creating a working
 * copy, because the core creates working copies only when the metadata manager is a DraftMetadataManager.
 * <p>
 * Two things are specific to RNDT:
 * <ul>
 * <li>update-fixed-info.xsl needs the description of the group owning the record, which holds the iPA code the
 * profile puts in front of the file identifier (RC.3) and of the resource identifier (RC.11). It is added to the
 * environment built by the core, see {@link #buildUpdateFixedInfoEnv};</li>
 * <li>update-fixed-info may therefore change the UUID of a record which is being inserted, which the core does not
 * expect: the new UUID has to be set on the record and replaced wherever the old one was used.</li>
 * </ul>
 */
public class RNDTMetadataManager extends DraftMetadataManager {

    private static final Logger LOGGER_DATA_MANAGER = LoggerFactory.getLogger(Geonet.DATA_MANAGER);

    private static final String RNDT_SCHEMA = "iso19139.rndt";

    @Autowired
    private IMetadataSchemaUtils metadataSchemaUtils;

    @Autowired
    private GroupRepository groupRepository;

    /**
     * Group owning the record being inserted. A record which is not saved yet has no id to read the group from, and
     * update-fixed-info runs on the thread which is inserting it.
     */
    private final ThreadLocal<Integer> newRecordGroupOwner = new ThreadLocal<>();

    @Override
    public AbstractMetadata insertMetadata(ServiceContext context, AbstractMetadata newMetadata, Element metadataXml,
                                           IndexingMode indexingMode, boolean updateFixedInfo, UpdateDatestamp updateDatestamp,
                                           boolean fullRightsForGroup, IIndexSubmitter indexSubmittor) throws Exception {
        final String schema = newMetadata.getDataInfo().getSchemaId();

        if (newMetadata.getDataInfo().getType() == MetadataType.METADATA) {
            // This var should catch the case when a new metadata is uploaded and the UUID is recreated
            boolean forceUFI = RNDT_SCHEMA.equals(schema) && !newMetadata.getUuid().contains(":");
            if (!updateFixedInfo && forceUFI) {
                LOGGER_DATA_MANAGER.warn("Forcing updateFixedInfo");
            }
            if (updateFixedInfo || forceUFI) {
                // the core applies this before update-fixed-info
                setNamespacePrefixUsingSchemas(schema, metadataXml);
                metadataXml = updateFixedInfoOfNewRecord(context, newMetadata, metadataXml, updateDatestamp);
                // applied here, so that the UUID it may have changed is handled below
                updateFixedInfo = false;
            }
        }

        return super.insertMetadata(context, newMetadata, metadataXml, indexingMode, updateFixedInfo, updateDatestamp,
            fullRightsForGroup, indexSubmittor);
    }

    /**
     * Removes a record, and for a working copy also its document in the search index.
     * <p>
     * Since GeoNetwork 4.4.13 (asynchronous indexing) DraftMetadataManager removes a record from the index by UUID. A
     * working copy has the UUID of its approved record but its own document, "&lt;uuid&gt;-draft": after "cancel the
     * working copy" the draft stayed in the search results and in the editor board, although it was no longer in the
     * database. GeoNetwork 4.4.12 removed the document by id, as done here.
     * Core bug: https://github.com/geonetwork/core-geonetwork/issues/9652 (remove this override once it is fixed).
     */
    @Override
    public void deleteMetadata(ServiceContext context, String metadataId, IDeletionSubmitter submitter) throws Exception {
        boolean isDraft = metadataUtils.findOne(metadataId) instanceof MetadataDraft;
        super.deleteMetadata(context, metadataId, submitter);
        if (isDraft) {
            getSearchManager().deleteByQuery(String.format("+id:%s", metadataId), submitter);
        }
    }

    /**
     * Applies update-fixed-info to a record which is not saved yet and takes over the UUID it returns.
     */
    private Element updateFixedInfoOfNewRecord(ServiceContext context, AbstractMetadata newMetadata, Element metadataXml,
                                               UpdateDatestamp updateDatestamp) throws Exception {
        final String schema = newMetadata.getDataInfo().getSchemaId();
        final String oldUuid = newMetadata.getUuid();

        newRecordGroupOwner.set(newMetadata.getSourceInfo().getGroupOwner());
        try {
            metadataXml = updateFixedInfo(schema, Optional.<Integer>absent(), oldUuid, metadataXml, null,
                updateDatestamp, context);
        } finally {
            newRecordGroupOwner.remove();
        }

        // RNDT UFI may change the UUID by adding the IPA code
        String newUuid = metadataUtils.extractUUID(schema, metadataXml);
        if (!oldUuid.equals(newUuid)) {
            LOGGER_DATA_MANAGER.warn("Changing metadata UUID from " + oldUuid + " --> " + newUuid);
            newMetadata.setUuid(newUuid);

            // check if the old UUID has to be replaced elsewhere (maybe the graphicOverview, even if it will point to a not existing resource
            Path styleSheet = metadataSchemaUtils.getSchemaDir(schema).resolve("rndt_replace.xsl");
            if (Files.exists(styleSheet)) {
                HashMap<String, Object> params = new HashMap<>();
                params.put("src", oldUuid);
                params.put("trg", newUuid);
                metadataXml = Xml.transform(metadataXml, styleSheet, params);
            }
        }
        return metadataXml;
    }

    /**
     * Adds to the environment of update-fixed-info.xsl the group owning the record, which the core does not provide
     * (GeoNetwork issue #9619).
     */
    @Override
    protected Element buildUpdateFixedInfoEnv(String schema, Optional<Integer> metadataId, String uuid,
                                              String parentUuid, UpdateDatestamp updateDatestamp,
                                              AbstractMetadata metadata, ServiceContext context) throws Exception {
        Element env = super.buildUpdateFixedInfoEnv(schema, metadataId, uuid, parentUuid, updateDatestamp, metadata,
            context);

        // gmd:dateStamp is taken from env/changeDate and has to be the date of this change, while the core puts
        // there the change date recorded on the record
        Element changeDate = env.getChild("changeDate");
        if (changeDate != null) {
            changeDate.setText(new ISODate().toString());
        }

        return addGroupToEnv(env, metadata != null
            ? metadata.getSourceInfo().getGroupOwner()
            : newRecordGroupOwner.get());
    }

    private Element addGroupToEnv(Element env, Integer groupOwner) {
        // Records may have no owner group (e.g. imported or harvested): findById does not accept null
        Group group = groupOwner == null ? null : groupRepository.findById(groupOwner).orElse(null);

        Element groupEl = new Element("group");
        // No group, or a group without description: no iPA code (update-fixed-info.xsl keeps the identifier)
        String description = group == null || group.getDescription() == null ? "" : group.getDescription();
        groupEl.addContent(new Element("description").setText(description));
        env.addContent(groupEl);
        return env;
    }
}
