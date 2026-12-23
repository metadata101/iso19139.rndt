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

import org.junit.Test;

import javax.xml.transform.TransformerFactory;
import javax.xml.transform.stream.StreamResult;
import javax.xml.transform.stream.StreamSource;
import java.io.StringReader;
import java.io.StringWriter;
import java.nio.file.Path;
import java.nio.file.Paths;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertTrue;

/** Suggestion rndt-fix-temporal-dates: begin and end of the temporal extent as dates. */
public class FixTemporalDatesXslTest {

    private static final Path PROCESS =
        Paths.get("src/main/plugin/iso19139.rndt/process/rndt-fix-temporal-dates.xsl").toAbsolutePath();

    /** Stands for iso19139/process/process-utility.xsl, which is not in this module. */
    private static final String PROCESS_UTILITY =
        "<xsl:stylesheet version=\"2.0\" xmlns:xsl=\"http://www.w3.org/1999/XSL/Transform\""
            + " xmlns:geonet=\"http://www.fao.org/geonetwork\">"
            + "<xsl:param name=\"guiLang\" select=\"'eng'\"/>"
            + "<xsl:function name=\"geonet:i18n\"><xsl:param name=\"loc\"/><xsl:param name=\"id\"/>"
            + "<xsl:param name=\"lang\"/></xsl:function>"
            + "</xsl:stylesheet>";

    @Test
    public void dateTimesLoseTheTime() throws Exception {
        assertFixed("2020-01-01T10:00:00", "2020-01-01", "2020-12-31T23:59:59Z", "2020-12-31");
        assertFixed("2020-01-01T10:00:00.000+01:00", "2020-01-01", "2020-12-31 23:59", "2020-12-31");
    }

    @Test
    public void datesLoseTheTimeZone() throws Exception {
        assertFixed("2020-01-01Z", "2020-01-01", "2020-12-31+01:00", "2020-12-31");
    }

    @Test
    public void yearsAndMonthsBecomeTheirFirstOrLastDay() throws Exception {
        assertFixed("2009", "2009-01-01", "2009", "2009-12-31");
        assertFixed("2020-02", "2020-02-01", "2020-02", "2020-02-29");
        assertFixed("2009-12", "2009-12-01", "2009-12", "2009-12-31");
    }

    @Test
    public void rndtDatesAreLeftAlone() throws Exception {
        assertFixed("2009-01-01", "2009-01-01", "20091231", "20091231");
        assertFixed("", "", "", "");
    }

    @Test
    public void valuesWithNoDateAreLeftAlone() throws Exception {
        assertFixed("31/12/2009", "31/12/2009", "2009-13", "2009-13");
        assertFixed("2009-02-31T00:00:00", "2009-02-31T00:00:00", "ignota", "ignota");
    }

    @Test
    public void attributesAreKept() throws Exception {
        String out = process("<gml:beginPosition indeterminatePosition=\"after\">2020-01-01T10:00:00</gml:beginPosition>");
        assertTrue(out, out.contains("<gml:beginPosition indeterminatePosition=\"after\">2020-01-01</gml:beginPosition>"));
    }

    private static void assertFixed(String begin, String expectedBegin, String end, String expectedEnd) throws Exception {
        String out = process("<gml:beginPosition>" + begin + "</gml:beginPosition>"
            + "<gml:endPosition>" + end + "</gml:endPosition>");
        assertEquals(expectedBegin, value(out, "beginPosition"));
        assertEquals(expectedEnd, value(out, "endPosition"));
    }

    private static String value(String xml, String element) {
        int start = xml.indexOf("<gml:" + element + ">");
        return start < 0 ? "" : xml.substring(start + element.length() + 6, xml.indexOf("</gml:" + element + ">"));
    }

    private static String process(String positions) throws Exception {
        String record = "<gmd:MD_Metadata xmlns:gmd=\"http://www.isotc211.org/2005/gmd\""
            + " xmlns:gml=\"http://www.opengis.net/gml/3.2\"><gmd:identificationInfo><gmd:MD_DataIdentification>"
            + "<gmd:extent><gmd:EX_Extent><gmd:temporalElement><gmd:EX_TemporalExtent><gmd:extent><gml:TimePeriod>"
            + positions
            + "</gml:TimePeriod></gmd:extent></gmd:EX_TemporalExtent></gmd:temporalElement></gmd:EX_Extent></gmd:extent>"
            + "</gmd:MD_DataIdentification></gmd:identificationInfo></gmd:MD_Metadata>";
        // Saxon, as GeoNetwork runs the stylesheets of a schema plugin: the stylesheet is XSLT 2.0.
        TransformerFactory factory = TransformerFactory.newInstance("net.sf.saxon.TransformerFactoryImpl", null);
        factory.setURIResolver((href, base) -> href.contains("iso19139/process/process-utility.xsl")
            ? new StreamSource(new StringReader(PROCESS_UTILITY), "stub:process-utility.xsl") : null);
        StringWriter out = new StringWriter();
        factory.newTransformer(new StreamSource(PROCESS.toFile()))
            .transform(new StreamSource(new StringReader(record)), new StreamResult(out));
        return out.toString();
    }
}
