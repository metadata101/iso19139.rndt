<?xml version="1.0" encoding="UTF-8"?>
<!--
  CSW output of RNDT records: the iso19139 one of the GeoNetwork core,
  without the individual name of the contacts.
-->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:gmd="http://www.isotc211.org/2005/gmd"
                exclude-result-prefixes="#all"
                version="2.0">
  <xsl:import href="../../../iso19139/present/csw/gmd-summary.xsl"/>
  <xsl:import href="hide-individual-name.xsl"/>

  <!-- Remove empty topic categories, as gmd-full.xsl does (https://github.com/metadata101/iso19139.rndt/issues/25). -->
  <xsl:template match="gmd:topicCategory[not(gmd:MD_TopicCategoryCode)]"/>
</xsl:stylesheet>
