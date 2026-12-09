/*
 * Copyright (C) 2001-2016 Food and Agriculture Organization of the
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

import org.junit.Test;

import javax.xml.transform.Transformer;
import javax.xml.transform.TransformerFactory;
import javax.xml.transform.stream.StreamResult;
import javax.xml.transform.stream.StreamSource;
import java.io.StringReader;
import java.io.StringWriter;
import java.nio.file.Paths;

import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

/**
 * present/csw/hide-individual-name.xsl, imported by every CSW output of this plugin: the individual name of a
 * responsible party never leaves the catalogue.
 */
public class CswHideIndividualNameTest {

    private static final String HIDE_INDIVIDUAL_NAME =
        Paths.get("src/main/plugin/iso19139.rndt/present/csw/hide-individual-name.xsl")
            .toAbsolutePath().toUri().toString();

    private static final String RECORD =
        "<gmd:MD_Metadata xmlns:gmd=\"http://www.isotc211.org/2005/gmd\""
            + " xmlns:gco=\"http://www.isotc211.org/2005/gco\" xmlns:gmx=\"http://www.isotc211.org/2005/gmx\""
            + " xmlns:xlink=\"http://www.w3.org/1999/xlink\">"
            + "<gmd:contact><gmd:CI_ResponsibleParty>"
            + "<gmd:individualName><gco:CharacterString>Mario Rossi</gco:CharacterString></gmd:individualName>"
            + "<gmd:organisationName><gco:CharacterString>Comune di Roma</gco:CharacterString></gmd:organisationName>"
            + "<gmd:positionName><gco:CharacterString>Responsabile SIT</gco:CharacterString></gmd:positionName>"
            + "</gmd:CI_ResponsibleParty></gmd:contact>"
            + "<gmd:contact><gmd:CI_ResponsibleParty>"
            + "<gmd:individualName><gmx:Anchor xlink:href=\"http://example.org/p/1\">Giulia Bianchi</gmx:Anchor></gmd:individualName>"
            + "<gmd:organisationName><gco:CharacterString>Regione Lazio</gco:CharacterString></gmd:organisationName>"
            + "</gmd:CI_ResponsibleParty></gmd:contact>"
            + "<gmd:contact><gmd:CI_ResponsibleParty>"
            + "<gmd:individualName><gco:CharacterString>Solo Nome</gco:CharacterString></gmd:individualName>"
            + "</gmd:CI_ResponsibleParty></gmd:contact>"
            + "</gmd:MD_Metadata>";

    @Test
    public void theIndividualNameIsGone() throws Exception {
        String out = hideIndividualName();
        assertFalse(out, out.contains("Mario Rossi"));
        assertFalse(out, out.contains("Giulia Bianchi"));
        assertFalse(out, out.contains("Solo Nome"));
        assertFalse(out, out.contains("example.org/p/1"));
    }

    @Test
    public void theOtherNamesAreKept() throws Exception {
        String out = hideIndividualName();
        assertTrue(out, out.contains("Comune di Roma"));
        assertTrue(out, out.contains("Regione Lazio"));
        assertTrue(out, out.contains("Responsabile SIT"));
    }

    /** A party named by the individual only keeps the element, with no value: ISO 19115 asks for one name. */
    @Test
    public void thePartyWithNoOtherNameKeepsAWithheldName() throws Exception {
        String out = hideIndividualName();
        assertTrue(out, out.contains("<gmd:individualName gco:nilReason=\"withheld\"/>"));
        assertTrue(out, out.split("<gmd:individualName", -1).length - 1 == 1);
    }

    /**
     * Runs the record through the stylesheet, as a CSW output does: the root template cleans it up and hands it
     * to the output of the core, here an identity transform.
     */
    private static String hideIndividualName() throws Exception {
        String xsl = "<xsl:stylesheet version=\"2.0\" xmlns:xsl=\"http://www.w3.org/1999/XSL/Transform\">"
            + "<xsl:include href=\"" + HIDE_INDIVIDUAL_NAME + "\"/>"
            + "<xsl:template match=\"@*|node()\">"
            + "<xsl:copy><xsl:apply-templates select=\"@*|node()\"/></xsl:copy>"
            + "</xsl:template>"
            + "</xsl:stylesheet>";
        // Saxon, as GeoNetwork runs the stylesheets of a schema plugin: the stylesheet is XSLT 2.0.
        Transformer transformer = TransformerFactory.newInstance("net.sf.saxon.TransformerFactoryImpl", null)
            .newTransformer(new StreamSource(new StringReader(xsl)));
        StringWriter out = new StringWriter();
        transformer.transform(new StreamSource(new StringReader(RECORD)), new StreamResult(out));
        return out.toString();
    }
}
