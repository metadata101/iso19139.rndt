<?xml version="1.0" encoding="UTF-8"?>
<!--
  RNDT and INSPIRE identify a responsible party by its organisation and its
  position, never by the person holding it, so the individual name is taken
  out of the record before any CSW output is built from it. Imported by every
  output of this plugin: each one reads the ISO 19139 record, but the DCAT and
  ISO 19115-3 ones read it through conversions of their own, and this is the
  single point they all pass through.
-->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:gmd="http://www.isotc211.org/2005/gmd"
                xmlns:gco="http://www.isotc211.org/2005/gco"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                exclude-result-prefixes="#all"
                version="2.0">

  <!--
    The record is cleaned up, then handed to the output of the core: the second
    pass comes back here, and the flag tells it to go on. xsl:for-each would
    lose the current template rule, and with it xsl:next-match.
  -->
  <xsl:template match="/" priority="1000">
    <xsl:param name="individualNameHidden" as="xs:boolean" select="false()" tunnel="yes"/>
    <xsl:choose>
      <xsl:when test="$individualNameHidden">
        <xsl:next-match/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:variable name="record">
          <xsl:apply-templates select="." mode="rndt-hide-individual-name"/>
        </xsl:variable>
        <xsl:apply-templates select="$record">
          <xsl:with-param name="individualNameHidden" select="true()" tunnel="yes"/>
        </xsl:apply-templates>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template mode="rndt-hide-individual-name" match="@*|node()">
    <xsl:copy>
      <xsl:apply-templates select="@*|node()" mode="rndt-hide-individual-name"/>
    </xsl:copy>
  </xsl:template>

  <!--
    Left in place, with no value, when it is the only name of the party: ISO
    19115 asks for at least one of individualName, organisationName and
    positionName.
  -->
  <xsl:template mode="rndt-hide-individual-name" match="gmd:individualName">
    <xsl:if test="empty(../(gmd:organisationName|gmd:positionName)[normalize-space(.) != ''])">
      <gmd:individualName gco:nilReason="withheld"/>
    </xsl:if>
  </xsl:template>

</xsl:stylesheet>
