package org.fao.geonet.schema.iso19139_rndt;


import com.google.common.collect.ImmutableSet;
import org.fao.geonet.kernel.schema.AssociatedResource;
import org.fao.geonet.schema.iso19139.ISO19139SchemaPlugin;
import org.fao.geonet.utils.Xml;
import org.jdom.Element;
import org.jdom.filter.ElementFilter;

import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

import static org.fao.geonet.schema.iso19139.ISO19139Namespaces.*;
import org.fao.geonet.utils.Log;
import org.jdom.JDOMException;
import org.jdom.Namespace;

public class ISO19139RNDTSchemaPlugin extends ISO19139SchemaPlugin {

    public static final String IDENTIFIER = "iso19139.rndt";

    public static ImmutableSet<Namespace> rndtNamespaces;

    // Value of the "id" parameter of a URL, up to the next parameter or fragment.
    // Core's pattern stops at ':', which every RNDT identifier contains.
    private static final Pattern RECORD_ID_PATTERN = Pattern.compile(".*[iI][dD]=([^&#]*).*");
        
    static {
        rndtNamespaces = ImmutableSet.<Namespace>builder()
            .add(GCO)
            .add(GMX)
            .add(GMD)
            .add(SRV)
            .build();
    }
    
    public ISO19139RNDTSchemaPlugin() {
        super();
    }

    @Override
    public String getIdentifier() {
        return IDENTIFIER;
    }

    /**
     * RNDT encodes the parent (series) as gmd:citation/gmd:CI_Citation/gmd:series/gmd:CI_Series/gmd:issueIdentification,
     * not as gmd:parentIdentifier, which is ignored as in the GeoNetwork 3 version of this plugin. GeoNetwork 4 looks
     * parents up with this method (associated resources, DCAT formatters): the parents are the issueIdentification
     * values, except the identifier of the resource itself.
     */
    @Override
    public Set<AssociatedResource> getAssociatedParents(Element metadata) {
        Set<AssociatedResource> parents = new HashSet<>();

        String resourceId = getResourceId(metadata);
        ElementFilter elementFilter = new ElementFilter("issueIdentification", GMD);
        Set<String> filtered = Xml.filterElementValues(
            metadata,
            elementFilter,
            "CharacterString", GCO,
            null);
        filtered.removeIf(s -> s.equals(resourceId));
        for (String uuid : filtered) {
            parents.add(new AssociatedResource(uuid, "", ""));
        }
        return parents;
    }

    @Override
    public Set<String> getAssociatedParentUUIDs(Element metadata) {
        return getAssociatedParents(metadata)
            .stream()
            .map(AssociatedResource::getUuid)
            .collect(Collectors.toSet());
    }

    /**
     * As in iso19139, the dataset id is the "id" parameter of operatesOn/@xlink:href, else @uuidref.
     * Core cuts that parameter at the first ':' (c_d612:... becomes c_d612), so services never listed
     * their datasets. Same rule as the index-operatesOn override in index.xsl.
     */
    @Override
    public Set<AssociatedResource> getAssociatedDatasets(Element metadata) {
        Set<AssociatedResource> datasets = new HashSet<>();
        try {
            for (Object o : Xml.selectNodes(metadata, "*//srv:operatesOn", rndtNamespaces.asList())) {
                Element ref = (Element) o;
                String url = ref.getAttributeValue("href", XLINK, "");
                String title = ref.getAttributeValue("title", XLINK, "");
                String uuid = ref.getAttributeValue("uuidref", "");
                if (uuid.isEmpty()) {
                    uuid = ref.getTextNormalize();
                }
                Matcher matcher = RECORD_ID_PATTERN.matcher(url);
                if (matcher.matches() && !matcher.group(1).isEmpty()) {
                    uuid = matcher.group(1).replaceAll("%3[aA]", ":");
                }
                datasets.add(new AssociatedResource(uuid, "", "", url, title));
            }
        } catch (JDOMException ex) {
            Log.error(Log.JEEVES, "Error getting the datasets of a service", ex);
        }
        return datasets;
    }

    protected String getResourceId(Element metadata) {
       final String resourceIdPath = "gmd:identificationInfo/*/gmd:citation/gmd:CI_Citation/gmd:identifier/gmd:MD_Identifier/gmd:code/gco:CharacterString";
       
       try {
          return Xml.selectString(metadata, resourceIdPath, rndtNamespaces.asList());
       } catch (JDOMException ex) {
          Log.error(Log.JEEVES, "Error getting resource ID", ex);
          return null;
       }
    }

}
