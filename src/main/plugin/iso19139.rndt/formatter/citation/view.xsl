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
  RNDT citation, used by the record view ("Cite" button) and by xsl-view
  with citation=true. Same as the iso19139 citation of the GeoNetwork core,
  except where authors and publishers come from.

  The core takes them only from the points of contact of the resource, by
  role (author: custodian, author, coAuthor; publisher: publisher). RNDT
  records always give their point of contact the role "pointOfContact" and
  name the owner, author and publisher of the data as cited responsible
  parties, so the citation had neither. Offer the cited responsible parties
  as points of contact too, and count the owner (and originator) as author.
  The authorRoles and publisherRoles parameters still apply.
-->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:gmd="http://www.isotc211.org/2005/gmd"
                version="2.0"
                exclude-result-prefixes="#all">

  <xsl:import href="../../../iso19139/formatter/citation/view.xsl"/>

  <xsl:param name="authorRoles"
             select="'owner,originator,custodian,author,coAuthor'"/>

  <xsl:template match="/">
    <xsl:variable name="citationMetadata">
      <xsl:apply-templates mode="rndt-citation" select="$metadata"/>
    </xsl:variable>
    <xsl:variable name="citationInfo">
      <xsl:call-template name="get-iso19139-citation">
        <xsl:with-param name="metadata" select="$citationMetadata/*"/>
        <xsl:with-param name="language" select="$language"/>
      </xsl:call-template>
    </xsl:variable>
    <xsl:apply-templates mode="citation" select="$citationInfo"/>
  </xsl:template>

  <xsl:template mode="rndt-citation" match="@*|node()">
    <xsl:copy>
      <xsl:apply-templates mode="rndt-citation" select="@*|node()"/>
    </xsl:copy>
  </xsl:template>

  <xsl:template mode="rndt-citation" match="gmd:identificationInfo/*">
    <xsl:copy>
      <xsl:apply-templates mode="rndt-citation" select="@*|node()"/>
      <xsl:for-each select="gmd:citation/*/gmd:citedResponsibleParty">
        <gmd:pointOfContact>
          <xsl:copy-of select="*"/>
        </gmd:pointOfContact>
      </xsl:for-each>
    </xsl:copy>
  </xsl:template>

</xsl:stylesheet>
