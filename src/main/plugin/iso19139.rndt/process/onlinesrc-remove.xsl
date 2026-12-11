<?xml version="1.0" encoding="UTF-8"?>
<!--
  ~ Copyright (C) 2001-2016 Food and Agriculture Organization of the
  ~ United Nations (FAO-UN), United Nations World Food Programme (WFP)
  ~ and United Nations Environment Programme (UNEP)
  ~
  ~ This program is free software; you can redistribute it and/or modify
  ~ it under the terms of the GNU General Public License as published by
  ~ the Free Software Foundation; either version 2 of the License, or (at
  ~ your option) any later version.
  ~
  ~ This program is distributed in the hope that it will be useful, but
  ~ WITHOUT ANY WARRANTY; without even the implied warranty of
  ~ MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU
  ~ General Public License for more details.
  ~
  ~ You should have received a copy of the GNU General Public License
  ~ along with this program; if not, write to the Free Software
  ~ Foundation, Inc., 51 Franklin St, Fifth Floor, Boston, MA 02110-1301, USA
  ~
  ~ Contact: Jeroen Ticheler - FAO - Viale delle Terme di Caracalla 2,
  ~ Rome - Italy. email: geonetwork@osgeo.org
  -->

<!--
Stylesheet used to remove a reference to a online resource.
-->
<xsl:stylesheet xmlns:geonet="http://www.fao.org/geonetwork"
                xmlns:gmd="http://www.isotc211.org/2005/gmd"
                xmlns:gco="http://www.isotc211.org/2005/gco"
                xmlns:gmx="http://www.isotc211.org/2005/gmx"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:digestUtils="java:org.apache.commons.codec.digest.DigestUtils"
                exclude-result-prefixes="#all"
                version="2.0">

  <!--
      The iso19139 4.4 process, with two RNDT changes:
      - names and protocols may be gmx:Anchor (gmd:name/*, gmd:protocol/*);
      - the url/name fallback works (iso19139 tests $url != null, always false).

      resourceHash (md5 of the onLine, as in extract-relations.xsl) and resourceIdx
      (its position) identify the link the panel removes; without them, url and name do.

      example:
        onlinesrc-remove?url=http://geonetwork.org/resource.txt&name=test
    -->

  <xsl:param name="resourceHash" select="''"/>
  <xsl:param name="resourceIdx" select="''"/>
  <xsl:param name="url" select="''"/>
  <xsl:param name="name" select="''"/>

  <xsl:template match="//gmd:MD_DigitalTransferOptions/gmd:onLine" priority="2">
    <!-- Same position as in extract-relations.xsl -->
    <xsl:variable name="position" select="count(//gmd:MD_DigitalTransferOptions/gmd:onLine[current() >> .]) + 1"/>
    <xsl:variable name="online" select="gmd:CI_OnlineResource"/>

    <xsl:variable name="matchesUrlAndName"
                  select="$url != ''
                          and normalize-space($online/gmd:linkage/gmd:URL) = $url
                          and ($online/gmd:name/(gco:CharacterString|gmx:Anchor)/normalize-space() = normalize-space($name)
                               or $online/gmd:name//gmd:LocalisedCharacterString = $name
                               or $online/gmd:protocol/*/normalize-space() = 'WWW:DOWNLOAD-1.0-http--download')"/>

    <xsl:if test="not(
                      $online[gmd:linkage/gmd:URL != ''] and
                      ($resourceIdx = '' or $position = xs:integer($resourceIdx)) and
                      ($resourceHash != '' or $matchesUrlAndName) and
                      ($resourceHash = '' or digestUtils:md5Hex(normalize-space(.)) = $resourceHash)
                   )">
      <xsl:copy>
        <xsl:apply-templates select="@*|node()"/>
      </xsl:copy>
    </xsl:if>
  </xsl:template>

  <!-- Do a copy of every node and attribute -->
  <xsl:template match="@*|node()">
    <xsl:copy>
      <xsl:apply-templates select="@*|node()"/>
    </xsl:copy>
  </xsl:template>

  <!-- Always remove geonet:* elements. -->
  <xsl:template match="geonet:*" priority="2"/>

</xsl:stylesheet>
