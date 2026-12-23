<?xml version="1.0" encoding="UTF-8"?>
<!--
  ~ Copyright (C) 2001-2026 Food and Agriculture Organization of the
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
  -->

<!--
  Elasticsearch indexing of RNDT subtemplates (GeoNetwork 4.4.x): the iso19139
  indexing, with a different label for responsible parties.
-->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:gmd="http://www.isotc211.org/2005/gmd"
                xmlns:gco="http://www.isotc211.org/2005/gco"
                xmlns:util="java:org.fao.geonet.util.XslUtil"
                xmlns:gn-fn-index="http://geonetwork-opensource.org/xsl/functions/index"
                exclude-result-prefixes="#all"
                version="2.0">

  <xsl:import href="../../iso19139/index-fields/index-subtemplate.xsl"/>

  <!--
    Same as the iso19139 template, except for the label: INSPIRE and RNDT identify
    a responsible party by its organisation and position, never by a person, so
    gmd:individualName is not used. positionName comes first, then the contact
    channels, which the profile expects to be institutional.
  -->
  <xsl:template mode="index"
                match="gmd:CI_ResponsibleParty[count(ancestor::node()) = 1]|
                       *[@gco:isoType='gmd:CI_ResponsibleParty'][count(ancestor::node()) = 1]">
    <xsl:variable name="org"
                  select="normalize-space((
                          gmd:organisationName/gco:CharacterString[. != '']
                          |gmd:organisationName/gmd:PT_FreeText/*/gmd:LocalisedCharacterString[. != '']
                          )[1])"/>
    <xsl:variable name="position"
                  select="normalize-space((
                          gmd:positionName/gco:CharacterString[. != '']
                          |gmd:positionName/gmd:PT_FreeText/*/gmd:LocalisedCharacterString[. != '']
                          )[1])"/>
    <xsl:variable name="mail"
                  select="normalize-space(gmd:contactInfo/gmd:CI_Contact/gmd:address/gmd:CI_Address/gmd:electronicMailAddress[1]/gco:CharacterString)"/>
    <xsl:variable name="url"
                  select="normalize-space(gmd:contactInfo/gmd:CI_Contact/gmd:onlineResource/gmd:CI_OnlineResource/gmd:linkage/gmd:URL)"/>
    <xsl:variable name="phone"
                  select="normalize-space(gmd:contactInfo/gmd:CI_Contact/gmd:phone/gmd:CI_Telephone/gmd:voice/gco:CharacterString)"/>

    <xsl:variable name="contactInfo" as="xs:string?"
                  select="($position, $mail, $url, $phone)[. != ''][1]"/>
    <xsl:variable name="orgContactInfoSuffix"
                  select="if ($contactInfo != '')
                          then concat(' (', $contactInfo, ')') else ''"/>

    <resourceTitleObject type="object">{
      "default": "<xsl:value-of select="util:escapeForJson(
                                          concat($org, $orgContactInfoSuffix))"/>"
      <xsl:for-each select="gmd:organisationName/gmd:PT_FreeText/*/gmd:LocalisedCharacterString[. != '']">
        ,"lang<xsl:value-of select="$allLanguages/lang[
                                      @id = current()/@locale/substring(., 2, 2)
                                    ]/@value"/>": "<xsl:value-of select="util:escapeForJson(
                                       concat(., $orgContactInfoSuffix))"/>"
      </xsl:for-each>
      }</resourceTitleObject>

    <xsl:copy-of select="gn-fn-index:add-field('Org', $org)"/>

    <xsl:for-each
      select="gmd:contactInfo/*/gmd:address/*/gmd:electronicMailAddress/gco:CharacterString">
      <xsl:copy-of select="gn-fn-index:add-field('email', .)"/>
    </xsl:for-each>

    <xsl:call-template name="subtemplate-common-fields"/>
  </xsl:template>

</xsl:stylesheet>
