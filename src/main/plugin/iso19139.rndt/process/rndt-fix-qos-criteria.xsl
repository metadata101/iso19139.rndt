<?xml version="1.0" encoding="UTF-8"?>
<!--
  Batch fix for records created up to the 4.4 port: the "Qualità dei servizi"
  process and the service templates wrote the INSPIRE quality of service
  criteria with a URI that does not exist,
    http://inspire.ec.europa.eu/metadata-codelist/QualityOfServiceCriteriaCode/<code>
  (the templates also without the hyphen in "metadata-codelist"). The code list is
    http://inspire.ec.europa.eu/metadata-codelist/QualityOfServiceCriteria/<code>
  The same process also wrote two units of measure with a leading space.
  Records already correct are left unchanged.
-->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:geonet="http://www.fao.org/geonetwork"
                xmlns:gmd="http://www.isotc211.org/2005/gmd"
                xmlns:gmx="http://www.isotc211.org/2005/gmx"
                xmlns:xlink="http://www.w3.org/1999/xlink"
                version="2.0"
                exclude-result-prefixes="#all">

  <xsl:variable name="wrongCriteria"
                select="'^https?://inspire\.ec\.europa\.eu/metadata-?codelist/QualityOfServiceCriteriaCode/'"/>

  <xsl:template match="gmd:nameOfMeasure/gmx:Anchor/@xlink:href[matches(., $wrongCriteria)]">
    <xsl:variable name="fixed"
                  select="replace(., $wrongCriteria,
                                  'http://inspire.ec.europa.eu/metadata-codelist/QualityOfServiceCriteria/')"/>
    <xsl:message select="concat('rndt-fix-qos-criteria: ', ., ' -> ', $fixed)"/>
    <xsl:attribute name="xlink:href" select="$fixed"/>
  </xsl:template>

  <xsl:template match="gmd:valueUnit/@xlink:href[. != normalize-space(.)]">
    <xsl:attribute name="xlink:href" select="normalize-space(.)"/>
  </xsl:template>

  <xsl:template match="@*|node()">
    <xsl:copy>
      <xsl:apply-templates select="@*|node()"/>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="geonet:*" priority="2"/>

</xsl:stylesheet>
