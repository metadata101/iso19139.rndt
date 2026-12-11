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
  RNDT records are ISO 19139: same "eu-dcat-ap-hvd" formatter as the iso19139 schema of
  the GeoNetwork core (same version as this plugin), keeping the whole
  "codiceIPA:uuid" identifier (see ../rndt-dcat-identifier.xsl), with the format of the
  distributions and the owner (../rndt-dcat-agents-format.xsl), and a URI for the
  related records of the catalogue (../rndt-dcat-related-record.xsl).
-->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                version="2.0">

  <xsl:import href="../../../iso19139/formatter/eu-dcat-ap-hvd/view.xsl"/>

  <xsl:include href="../rndt-dcat-identifier.xsl"/>
  <xsl:include href="../rndt-dcat-agents-format.xsl"/>
  <xsl:include href="../rndt-dcat-related-record.xsl"/>

</xsl:stylesheet>
