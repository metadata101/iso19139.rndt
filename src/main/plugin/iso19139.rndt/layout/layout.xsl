<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:gmd="http://www.isotc211.org/2005/gmd" xmlns:gts="http://www.isotc211.org/2005/gts"
                xmlns:gco="http://www.isotc211.org/2005/gco" xmlns:gmx="http://www.isotc211.org/2005/gmx"
                xmlns:srv="http://www.isotc211.org/2005/srv" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
                xmlns:gml="http://www.opengis.net/gml/3.2"
                xmlns:gml320="http://www.opengis.net/gml"
                xmlns:xlink="http://www.w3.org/1999/xlink"
                xmlns:gn="http://www.fao.org/geonetwork"
                xmlns:gn-fn-core="http://geonetwork-opensource.org/xsl/functions/core"
                xmlns:gn-fn-metadata="http://geonetwork-opensource.org/xsl/functions/metadata"
                xmlns:gn-fn-iso19139="http://geonetwork-opensource.org/xsl/functions/profiles/iso19139"
                xmlns:exslt="http://exslt.org/common" exclude-result-prefixes="#all">

  <xsl:include href="utility-tpl.xsl"/>
  <xsl:include href="layout-custom-fields.xsl"/>

  <xsl:variable name="iso19139RNDTschema" select="/root/gui/schemas/iso19139.rndt"/>
  <xsl:variable name="iso19139RNDTlabels" select="$iso19139RNDTschema/labels"/>
  <xsl:variable name="iso19139RNDTcodelists" select="$iso19139RNDTschema/codelists"/>

  <!-- Codelists of the editor: those of the plugin where it defines them (Italian labels, RNDT values only, e.g.
       dataset, series and service as hierarchy level), those of iso19139 for the others. -->
  <xsl:variable name="iso19139RNDTeditorCodelists">
    <codelists>
      <xsl:copy-of select="$iso19139RNDTcodelists/codelist"/>
      <xsl:copy-of select="$iso19139codelists/codelist[not(@name = $iso19139RNDTcodelists/codelist/@name)]"/>
    </codelists>
  </xsl:variable>

  <!-- Same, without "service" as hierarchy level: for datasets and series. -->
  <xsl:variable name="iso19139RNDTdataCodelists">
    <codelists>
      <xsl:copy-of select="$iso19139RNDTeditorCodelists/codelists/codelist[@name != 'gmd:MD_ScopeCode']"/>
      <codelist name="gmd:MD_ScopeCode">
        <xsl:copy-of select="$iso19139RNDTeditorCodelists/codelists/codelist[@name = 'gmd:MD_ScopeCode']/entry[code != 'service']"/>
      </codelist>
    </codelists>
  </xsl:variable>

  <!-- The fields with a codelist are built by the iso19139 layout, which reads the codelists of iso19139 unless it
       gets others: for the RNDT records it gets the ones above. -->
  <xsl:template mode="mode-iso19139" priority="2000" match="*[*/@codeList]|*[gn:element/gn:text]">
    <xsl:param name="schema" select="$schema" required="no"/>
    <xsl:param name="labels" select="$labels" required="no"/>
    <xsl:param name="overrideLabel" select="''" required="no"/>
    <xsl:param name="refToDelete" required="no"/>
    <xsl:param name="config" required="no"/>
    <xsl:choose>
      <xsl:when test="$schema = 'iso19139.rndt'">
        <xsl:next-match>
          <xsl:with-param name="schema" select="$schema"/>
          <xsl:with-param name="labels" select="$labels"/>
          <xsl:with-param name="codelists" select="if (self::gmd:hierarchyLevel) then $iso19139RNDTdataCodelists/codelists
                                                           else $iso19139RNDTeditorCodelists/codelists"/>
          <xsl:with-param name="overrideLabel" select="$overrideLabel"/>
          <xsl:with-param name="refToDelete" select="$refToDelete"/>
          <xsl:with-param name="config" select="$config"/>
        </xsl:next-match>
      </xsl:when>
      <xsl:otherwise>
        <xsl:next-match>
          <xsl:with-param name="schema" select="$schema"/>
          <xsl:with-param name="labels" select="$labels"/>
          <xsl:with-param name="overrideLabel" select="$overrideLabel"/>
          <xsl:with-param name="refToDelete" select="$refToDelete"/>
          <xsl:with-param name="config" select="$config"/>
        </xsl:next-match>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
</xsl:stylesheet>
