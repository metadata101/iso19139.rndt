/*
 * Copyright (C) 2001-2026 Food and Agriculture Organization of the
 * United Nations (FAO-UN), United Nations World Food Programme (WFP)
 * and United Nations Environment Programme (UNEP)
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2 of the License, or (at
 * your option) any later version.
 *
 * This program is distributed in the hope that it will be useful, but
 * WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU
 * General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the Free Software
 * Foundation, Inc., 51 Franklin St, Fifth Floor, Boston, MA 02110-1301, USA
 *
 * Contact: Jeroen Ticheler - FAO - Viale delle Terme di Caracalla 2,
 * Rome - Italy. email: geonetwork@osgeo.org
 */


package org.fao.geonet.schema.iso19139_rndt;

import net.sf.saxon.Controller;
import net.sf.saxon.event.Sink;
import org.jdom.Element;
import org.jdom.Namespace;
import org.jdom.input.SAXBuilder;
import org.jdom.output.XMLOutputter;
import org.jdom.xpath.XPath;
import org.junit.BeforeClass;
import org.junit.Test;

import javax.xml.transform.Templates;
import javax.xml.transform.Transformer;
import javax.xml.transform.TransformerFactory;
import javax.xml.transform.stream.StreamResult;
import javax.xml.transform.stream.StreamSource;
import java.io.File;
import java.io.StringReader;
import java.io.StringWriter;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Collections;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertTrue;

/**
 * The RNDT identifier chain written by update-fixed-info.xsl (RC.3, RC.11, R1.1): iPA of the owner group,
 * fileIdentifier, resource identifier, series identifier (issueIdentification), and the parent that GeoNetwork
 * finds from it. The stylesheets run in the same order, and with the same uuid, group and parent, as in GeoNetwork:
 * <ul>
 * <li>new record: the core replaces the uuid of the source record with the new one and runs update-fixed-info
 * without the group, with parentUuid for a child; RNDTMetadataManager runs it again on insert, with the group and
 * without parentUuid, then replaces the uuid with the new identifier in the texts of the record
 * (rndt_replace.xsl);</li>
 * <li>save (editor, processes, batch editing): env/uuid is the fileIdentifier of the record, env/group its
 * current owner group.</li>
 * </ul>
 * Changing the owner group does not run update-fixed-info: here "moved" is the first save after the change.
 */
public class UpdateFixedInfoChainTest {

    private static final Path PLUGIN = Paths.get("src/main/plugin/iso19139.rndt").toAbsolutePath();

    /**
     * Stands for iso19139/convert/functions.xsl, which is not in this module. update-fixed-info.xsl uses only
     * these templates of it, and none has a part in the identifiers.
     */
    private static final String ISO19139_FUNCTIONS =
        "<xsl:stylesheet version=\"2.0\" xmlns:xsl=\"http://www.w3.org/1999/XSL/Transform\">"
            + "<xsl:template name=\"langId_from_gmdlanguage19139\"><xsl:param name=\"gmdlanguage\"/>ita</xsl:template>"
            + "<xsl:template name=\"getMimeTypeFile\"><xsl:param name=\"datadir\"/><xsl:param name=\"fname\"/></xsl:template>"
            + "<xsl:template name=\"getMimeTypeUrl\"><xsl:param name=\"linkage\"/></xsl:template>"
            + "</xsl:stylesheet>";

    private static final Namespace GMD = Namespace.getNamespace("gmd", "http://www.isotc211.org/2005/gmd");
    private static final Namespace GCO = Namespace.getNamespace("gco", "http://www.isotc211.org/2005/gco");

    private static final String FILE_ID = "gmd:fileIdentifier/gco:CharacterString";
    private static final String CITATION = "gmd:identificationInfo/*/gmd:citation/gmd:CI_Citation";
    private static final String RESOURCE_ID = CITATION + "/gmd:identifier/gmd:MD_Identifier/gmd:code/gco:CharacterString";
    private static final String SERIES_ID =
        CITATION + "/gmd:series/gmd:CI_Series/gmd:issueIdentification/gco:CharacterString";

    /** The uuids that GeoNetwork gives to a new record, to a copy of it and to a new series. */
    private static final String LEVEL = "gmd:hierarchyLevel/gmd:MD_ScopeCode";
    private static final String SCOPE_LEVEL =
        "gmd:dataQualityInfo/gmd:DQ_DataQuality/gmd:scope/gmd:DQ_Scope/gmd:level/gmd:MD_ScopeCode";
    private static final String LEVEL_NAME = "gmd:hierarchyLevelName/gco:CharacterString";
    private static final String RECORD = "11111111-2222-3333-4444-555555555555";
    private static final String COPY = "22222222-3333-4444-5555-666666666666";
    private static final String SERIES = "99999999-8888-7777-6666-555555555555";

    private static Templates updateFixedInfo;
    private static Templates rndtReplace;
    private static Templates parentAdd;
    private static Element vectorTemplate;

    @BeforeClass
    public static void setUp() throws Exception {
        // Saxon, as GeoNetwork runs the stylesheets of a schema plugin
        TransformerFactory factory = TransformerFactory.newInstance("net.sf.saxon.TransformerFactoryImpl", null);
        factory.setURIResolver((href, base) -> href.equals("../iso19139/convert/functions.xsl")
            ? new StreamSource(new StringReader(ISO19139_FUNCTIONS), "stub:functions.xsl") : null);
        updateFixedInfo = factory.newTemplates(new StreamSource(PLUGIN.resolve("update-fixed-info.xsl").toFile()));
        rndtReplace = factory.newTemplates(new StreamSource(PLUGIN.resolve("rndt_replace.xsl").toFile()));
        parentAdd = factory.newTemplates(new StreamSource(PLUGIN.resolve("process/parent-add.xsl").toFile()));
        vectorTemplate = template("iso-19139.rndt-template-vector.xml");
    }

    // ------------------------------------------------------------------ new records

    /** Datasets and services: services have no series in the template, it is added. */
    @Test
    public void newRecordTakesTheIpaOfItsGroup() throws Exception {
        File[] templates = PLUGIN.resolve("templates").toFile()
            .listFiles((dir, name) -> name.startsWith("iso-19139.rndt-template-"));
        assertEquals("record templates", 9, templates.length);
        for (File file : templates) {
            Element md = create(template(file.getName()), RECORD, "c_aaa");
            assertChain(file.getName(), md, "c_aaa:" + RECORD, "c_aaa:" + RECORD, "c_aaa:" + RECORD);
            assertParent(null, md);
        }
    }

    @Test
    public void childPointsToItsSeries() throws Exception {
        Element child = createChild(series("c_aaa"), "c_aaa");
        assertChain(child, "c_aaa:" + RECORD, "c_aaa:" + RECORD, "c_aaa:" + SERIES);
        assertParent("c_aaa:" + SERIES, child);
        // gmd:parentIdentifier is the previous transmission of the file, not the series (RC.2)
        assertNull(text(child, "gmd:parentIdentifier"));
    }

    @Test
    public void copyOfAChildStaysInTheSeries() throws Exception {
        Element copy = create(createChild(series("c_aaa"), "c_aaa"), COPY, "c_aaa");
        assertChain(copy, "c_aaa:" + COPY, "c_aaa:" + COPY, "c_aaa:" + SERIES);
        assertParent("c_aaa:" + SERIES, copy);
    }

    /** The texts with the uuid, such as the address of a thumbnail, get the new identifier. */
    @Test
    public void textsWithTheUuidGetTheNewIdentifier() throws Exception {
        Element source = template("iso-19139.rndt-template-vector.xml");
        select(source, CITATION + "/gmd:title/gco:CharacterString")
            .setText("http://localhost/records/" + text(source, FILE_ID) + "/attachments/a.png");
        assertEquals("http://localhost/records/c_aaa:" + RECORD + "/attachments/a.png",
            text(create(source, RECORD, "c_aaa"), CITATION + "/gmd:title/gco:CharacterString"));
    }

    @Test
    public void officeCodeIsPartOfThePrefix() throws Exception {
        Element md = save(create(vectorTemplate, RECORD, "c_aaa:uff"), "c_aaa:uff");
        assertChain(md, "c_aaa:uff:" + RECORD, "c_aaa:uff:" + RECORD, "c_aaa:uff:" + RECORD);
    }

    /** Resource and series identifier are marked as not defined, and set once the group has an iPA. */
    @Test
    public void groupWithoutIpa() throws Exception {
        Element md = create(vectorTemplate, RECORD, null);
        assertChain(md, RECORD, "NON DEFINITO__" + RECORD, "NON DEFINITO__" + RECORD);
        assertParent(null, md);
        md = save(md, "c_aaa");
        assertChain(md, "c_aaa:" + RECORD, "c_aaa:" + RECORD, "c_aaa:" + RECORD);
        assertParent(null, md);
    }

    // ------------------------------------------------------------------ saved in the same group

    @Test
    public void savingAgainChangesNothing() throws Exception {
        Element flat = save(series("c_aaa"), "c_aaa");
        assertChain(flat, "c_aaa:" + SERIES, "c_aaa:" + SERIES, "c_aaa:" + SERIES);
        Element child = save(createChild(series("c_aaa"), "c_aaa"), "c_aaa");
        assertChain(child, "c_aaa:" + RECORD, "c_aaa:" + RECORD, "c_aaa:" + SERIES);
    }

    /** The resource identifier may differ from the fileIdentifier, e.g. in an imported record. */
    @Test
    public void ownResourceIdentifierIsKept() throws Exception {
        Element md = save(withOwnResourceIdentifier(), "c_aaa");
        assertChain(md, "c_aaa:" + SERIES, "c_aaa:dataset-1", "c_aaa:dataset-1");
        assertParent(null, md);
    }

    /** gmd:parentIdentifier holds the previous transmission of the file (RC.2): kept, and not a parent. */
    @Test
    public void previousTransmissionIsNotAParent() throws Exception {
        Element md = series("c_aaa");
        Element previous = new Element("parentIdentifier", GMD)
            .addContent(new Element("CharacterString", GCO).setText("c_aaa:previous"));
        md.addContent(md.indexOf(md.getChild("fileIdentifier", GMD)) + 1, previous);
        md = save(md, "c_aaa");
        assertEquals("c_aaa:previous", text(md, "gmd:parentIdentifier/gco:CharacterString"));
        assertChain(md, "c_aaa:" + SERIES, "c_aaa:" + SERIES, "c_aaa:" + SERIES);
        assertParent(null, md);
    }

    // ------------------------------------------------------------------ moved to a group with another iPA:
    // same behaviour as the 3.x plugin, described in the README and discussed in issue #46

    @Test
    public void movedRecordTakesTheNewIpa() throws Exception {
        Element md = save(series("c_aaa"), "c_bbb");
        assertChain(md, "c_bbb:" + SERIES, "c_bbb:" + SERIES, "c_bbb:" + SERIES);
        assertParent(null, md);
    }

    @Test
    public void movedRecordLosesItsOwnResourceIdentifier() throws Exception {
        Element md = save(withOwnResourceIdentifier(), "c_bbb");
        assertChain(md, "c_bbb:" + SERIES, "c_bbb:" + SERIES, "c_bbb:" + SERIES);
    }

    @Test
    public void movedChildLosesItsSeries() throws Exception {
        Element child = save(createChild(series("c_aaa"), "c_aaa"), "c_bbb");
        assertChain(child, "c_bbb:" + RECORD, "c_bbb:" + RECORD, "c_bbb:" + RECORD);
        assertParent(null, child);
    }

    @Test
    public void childCreatedInAnotherGroupLosesItsSeries() throws Exception {
        Element child = createChild(series("c_aaa"), "c_bbb");
        assertChain(child, "c_bbb:" + RECORD, "c_bbb:" + RECORD, "c_bbb:" + RECORD);
        assertParent(null, child);
    }

    @Test
    public void movedToAGroupWithoutIpaNothingChanges() throws Exception {
        Element child = save(createChild(series("c_aaa"), "c_aaa"), null);
        assertChain(child, "c_aaa:" + RECORD, "c_aaa:" + RECORD, "c_aaa:" + SERIES);
        assertParent("c_aaa:" + SERIES, child);
        Element md = save(withOwnResourceIdentifier(), null);
        assertChain(md, "c_aaa:" + SERIES, "c_aaa:dataset-1", "c_aaa:dataset-1");
    }

    /** The steps in the README: move the series, move the child, link the child to the series again. */
    @Test
    public void movedChildCanBeLinkedAgainToItsMovedSeries() throws Exception {
        Element series = save(series("c_aaa"), "c_bbb");
        Element child = save(createChild(series("c_aaa"), "c_aaa"), "c_bbb");
        child = linkToSeries(child, text(series, FILE_ID), "c_bbb");
        assertChain(child, "c_bbb:" + RECORD, "c_bbb:" + RECORD, "c_bbb:" + SERIES);
        assertParent("c_bbb:" + SERIES, child);
    }

    @Test
    public void linkToASeriesWithAnotherIpaIsLost() throws Exception {
        Element child = linkToSeries(create(vectorTemplate, RECORD, "c_bbb"), "c_aaa:" + SERIES, "c_bbb");
        assertChain(child, "c_bbb:" + RECORD, "c_bbb:" + RECORD, "c_bbb:" + RECORD);
        assertParent(null, child);
    }

    // ------------------------------------------------------------------ hierarchy level

    @Test
    public void seriesTemplateIsASeries() throws Exception {
        Element series = create(template("iso-19139.rndt-template-series.xml"), SERIES, "c_aaa");
        assertEquals("series", select(series, LEVEL).getAttributeValue("codeListValue"));
        assertEquals("series", select(series, SCOPE_LEVEL).getAttributeValue("codeListValue"));
        assertEquals("Serie", text(series, LEVEL_NAME));
    }

    /** A child is a copy of its series, but it is a dataset. */
    @Test
    public void childOfASeriesIsADataset() throws Exception {
        Element series = create(template("iso-19139.rndt-template-series.xml"), SERIES, "c_aaa");
        Element child = createChild(series, "c_aaa");
        assertChain(child, "c_aaa:" + RECORD, "c_aaa:" + RECORD, "c_aaa:" + SERIES);
        assertParent("c_aaa:" + SERIES, child);
        assertEquals("dataset", select(child, LEVEL).getAttributeValue("codeListValue"));
        assertEquals("dataset", select(child, SCOPE_LEVEL).getAttributeValue("codeListValue"));
        assertNull(text(child, LEVEL_NAME));
        // a copy of the series is a series
        assertEquals("series", select(create(series, COPY, "c_aaa"), LEVEL).getAttributeValue("codeListValue"));
    }

    /** The names the plugin sets for a level do not stay when the level is another one. */
    @Test
    public void levelNameFollowsTheLevel() throws Exception {
        assertEquals("Serie", levelName("series", null));
        assertEquals("Serie", levelName("series", "servizio"));
        assertNull(levelName("dataset", null));
        assertNull(levelName("dataset", "Serie"));
        assertNull(levelName("dataset", "servizio"));
    }

    @Test
    public void ownLevelNameIsKept() throws Exception {
        assertEquals("Serie storica", levelName("series", "Serie storica"));
        assertEquals("Mosaico", levelName("dataset", "Mosaico"));
    }

    /** The level name after a save, null when there is none. */
    private static String levelName(String level, String name) throws Exception {
        Element md = create(vectorTemplate, RECORD, "c_aaa");
        Element code = select(md, LEVEL);
        code.setAttribute("codeListValue", level).setText(level);
        if (name != null) {
            Element levelName = new Element("hierarchyLevelName", GMD)
                .addContent(new Element("CharacterString", GCO).setText(name));
            md.addContent(md.indexOf(code.getParentElement()) + 1, levelName);
        }
        Element saved = save(md, "c_aaa");
        assertTrue("one level name at most", saved.getChildren("hierarchyLevelName", GMD).size() < 2);
        return text(saved, LEVEL_NAME);
    }

    // ------------------------------------------------------------------ what GeoNetwork does

    private static Element series(String ipa) throws Exception {
        return create(vectorTemplate, SERIES, ipa);
    }

    private static Element createChild(Element series, String ipa) throws Exception {
        return create(series, RECORD, ipa, text(series, FILE_ID));
    }

    private static Element create(Element source, String uuid, String ipa) throws Exception {
        return create(source, uuid, ipa, null);
    }

    private static Element create(Element source, String uuid, String ipa, String parentUuid) throws Exception {
        Element md = parse(toXml(source).replace(text(source, FILE_ID), uuid));
        md = updateFixedInfo(md, uuid, null, parentUuid);
        md = updateFixedInfo(md, uuid, ipa, null);
        String newUuid = text(md, FILE_ID);
        if (newUuid.equals(uuid)) {
            return md;
        }
        Transformer transformer = quiet(rndtReplace);
        transformer.setParameter("src", uuid);
        transformer.setParameter("trg", newUuid);
        return transform(transformer, toXml(md));
    }

    private static Element save(Element md, String ipa) throws Exception {
        return updateFixedInfo(md, text(md, FILE_ID), ipa, null);
    }

    /** Associated resources, link to a parent: the process and the save are one step. */
    private static Element linkToSeries(Element md, String seriesUuid, String ipa) throws Exception {
        Transformer transformer = parentAdd.newTransformer();
        transformer.setParameter("parentUuid", seriesUuid);
        return save(transform(transformer, toXml(md)), ipa);
    }

    private static Element updateFixedInfo(Element md, String uuid, String ipa, String parentUuid) throws Exception {
        Transformer transformer = quiet(updateFixedInfo);
        String description = ipa == null ? "" : "Gruppo di test.\n iPA:" + ipa + ":";
        return transform(transformer, "<root>" + toXml(md) + "<env><uuid>" + uuid + "</uuid>"
            + "<changeDate>2026-12-22T10:00:00</changeDate>"
            + (parentUuid == null ? "" : "<parentUuid>" + parentUuid + "</parentUuid>")
            + "<siteURL>http://localhost:8080/geonetwork/srv</siteURL><node>srv</node>"
            + "<group><description>" + description + "</description></group></env></root>");
    }

    /** The stylesheets log every step. */
    private static Transformer quiet(Templates stylesheet) throws Exception {
        Transformer transformer = stylesheet.newTransformer();
        ((Controller) transformer).setMessageEmitter(new Sink());
        return transformer;
    }

    // ------------------------------------------------------------------ records

    private static Element template(String name) throws Exception {
        return parse(new String(Files.readAllBytes(PLUGIN.resolve("templates").resolve(name)), StandardCharsets.UTF_8));
    }

    /** A flat dataset of c_aaa whose resource identifier is not its fileIdentifier. */
    private static Element withOwnResourceIdentifier() throws Exception {
        Element md = series("c_aaa");
        select(md, RESOURCE_ID).setText("c_aaa:dataset-1");
        select(md, SERIES_ID).setText("c_aaa:dataset-1");
        return md;
    }

    private static Element transform(Transformer transformer, String xml) throws Exception {
        StringWriter out = new StringWriter();
        transformer.transform(new StreamSource(new StringReader(xml)), new StreamResult(out));
        return parse(out.toString());
    }

    private static Element parse(String xml) throws Exception {
        return new SAXBuilder().build(new StringReader(xml)).detachRootElement();
    }

    private static String toXml(Element md) {
        return new XMLOutputter().outputString(md);
    }

    private static Element select(Element md, String path) throws Exception {
        XPath xpath = XPath.newInstance(path);
        xpath.addNamespace(GMD);
        xpath.addNamespace(GCO);
        return (Element) xpath.selectSingleNode(md);
    }

    private static String text(Element md, String path) throws Exception {
        Element element = select(md, path);
        return element == null ? null : element.getTextTrim();
    }

    // ------------------------------------------------------------------ assertions

    private static void assertChain(Element md, String fileId, String resourceId, String seriesId) throws Exception {
        assertChain("record", md, fileId, resourceId, seriesId);
    }

    private static void assertChain(String record, Element md, String fileId, String resourceId, String seriesId)
        throws Exception {
        assertEquals(record + ": fileIdentifier", fileId, text(md, FILE_ID));
        assertEquals(record + ": resource identifier", resourceId, text(md, RESOURCE_ID));
        assertEquals(record + ": series identifier", seriesId, text(md, SERIES_ID));
    }

    /** The parent GeoNetwork shows for the record; null when it has none. */
    private static void assertParent(String parent, Element md) {
        assertEquals("parent", parent == null ? Collections.emptySet() : Collections.singleton(parent),
            new ISO19139RNDTSchemaPlugin().getAssociatedParentUUIDs(md));
    }
}
