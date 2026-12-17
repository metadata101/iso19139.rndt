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
  RNDT full view.

  Reuses the iso19139 xsl-view of the GeoNetwork core (same version as this
  plugin). It only adds the templates named after this schema that the shared
  render-layout.xsl calls (evaluate-iso19139.rndt and
  get-iso19139.rndt-other-languages), loads the editor configuration of
  this plugin instead of the iso19139 one and builds the tabs from its view
  "rndt-view", evaluating the "if" conditions of its fields as the editor does.
-->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:gmd="http://www.isotc211.org/2005/gmd"
                xmlns:saxon="http://saxon.sf.net/"
                xmlns:gn-fn-metadata="http://geonetwork-opensource.org/xsl/functions/metadata"
                xmlns:gn-fn-render="http://geonetwork-opensource.org/xsl/functions/render"
                xmlns:gn-fn-rndt="http://geonetwork-opensource.org/xsl/functions/profiles/iso19139.rndt"
                extension-element-prefixes="saxon"
                version="2.0"
                exclude-result-prefixes="#all">

  <xsl:import href="../../../iso19139/formatter/xsl-view/view.xsl"/>

  <xsl:include href="../../layout/evaluate.xsl"/>
  <xsl:include href="../../layout/utility-tpl-multilingual.xsl"/>
  <!-- The view embeds the JSON-LD of the record: same RNDT fixes as the
       jsonld formatter -->
  <xsl:include href="../rndt-to-iso19115-3.xsl"/>

  <xsl:param name="view" select="'rndt-view'"/>

  <!-- Same variables as the iso19139 view, read from this plugin -->
  <xsl:variable name="configuration"
                select="document('../../layout/config-editor.xml')"/>
  <xsl:variable name="editorConfig"
                select="document('../../layout/config-editor.xml')"/>

  <!-- The RNDT view has pairs of fields on the same element with opposite
       "if" conditions (one to add the element, one to edit it). The editor
       evaluates them, the shared render-layout.xsl does not: without this
       the element is displayed twice. The condition is wrapped in brackets
       because the evaluation puts a path before it, which would otherwise
       apply only to the first operand of "and" / "or". -->
  <xsl:template mode="render-view" match="field[@if]" priority="10">
    <xsl:if test="gn-fn-metadata:check-condition($schema, $metadata,
                    concat('(', normalize-space(@if), ')'))">
      <xsl:next-match/>
    </xsl:if>
  </xsl:template>

  <!-- The shared render-layout.xsl ignores displayIfRecord on tabs: without
       this, datasets get the "services" tab and services the
       "datasetAndSeries" one. -->
  <xsl:template mode="render-view" match="tab" priority="10">
    <xsl:if test="gn-fn-metadata:check-elementandsession-visibility(
                    $schema, $metadata, $serviceInfo,
                    @displayIfRecord, @displayIfServiceInfo)">
      <xsl:next-match/>
    </xsl:if>
  </xsl:template>

  <!-- Most RNDT fields carry an editor <template>. The shared
       render-layout.xsl prints those key by key: every part of a contact
       becomes its own labelled block, keys on attributes (role, codelists)
       print nothing, and an empty block is left when the record has no such
       element, so the section heading stays. Render the element itself, as
       for a plain field: the iso19139 templates lay contacts, dates and
       keywords out compactly. -->
  <xsl:template mode="render-view" match="field[template]" priority="5">
    <xsl:param name="base" select="$metadata"/>

    <xsl:variable name="nodes">
      <saxon:call-template name="{concat('evaluate-', $schema)}">
        <xsl:with-param name="base" select="$base"/>
        <xsl:with-param name="in" select="concat('/../', @xpath)"/>
      </saxon:call-template>
    </xsl:variable>

    <xsl:variable name="fieldName">
      <xsl:if test="@name">
        <xsl:value-of select="gn-fn-render:get-schema-strings($schemaStrings, @name)"/>
      </xsl:if>
    </xsl:variable>

    <xsl:for-each select="$nodes">
      <xsl:apply-templates mode="render-field">
        <xsl:with-param name="fieldName" select="$fieldName"/>
      </xsl:apply-templates>
    </xsl:for-each>
  </xsl:template>

  <!-- The pointInPixel field selects the code element (the editor needs it
       that way), which the view has no template for, so the value was not
       shown. Render gmd:pointInPixel instead, as the core view does. -->
  <xsl:template mode="render-view" match="field[@name = 'pointInPixel']" priority="6">
    <xsl:apply-templates mode="render-field"
                         select="$metadata/gmd:spatialRepresentationInfo/
                                   gmd:MD_Georectified/gmd:pointInPixel"/>
  </xsl:template>

  <!-- Many RNDT sections hold one element with the same label as the
       section, so the view printed it twice ("Vincoli di accesso" over
       "Vincoli di accesso", "Estensione verticale" over "Estensione
       verticale"). Render the section as the core does, then remove the
       repeated label. The editor is not affected. -->
  <xsl:template mode="render-view" match="section[not(@xpath)][@name]" priority="5">
    <xsl:variable name="rendered">
      <xsl:next-match/>
    </xsl:variable>
    <xsl:apply-templates mode="rndt-repeated-label" select="$rendered/node()"/>
  </xsl:template>

  <xsl:function name="gn-fn-rndt:label-key" as="xs:string">
    <xsl:param name="node" as="node()?"/>
    <xsl:sequence select="lower-case(replace(normalize-space(string($node)), '\s*:$', ''))"/>
  </xsl:function>

  <xsl:template mode="rndt-repeated-label" match="@*|node()">
    <xsl:copy>
      <xsl:apply-templates mode="rndt-repeated-label" select="@*|node()"/>
    </xsl:copy>
  </xsl:template>

  <!-- First field label right below a section heading with the same text:
       keep the heading, leave the label empty -->
  <xsl:template mode="rndt-repeated-label"
                match="*[local-name() = 'dt']
                        [parent::*[local-name() = 'dl']/preceding-sibling::*[1]
                                  [matches(local-name(), '^h[1-7]$')]
                                  [gn-fn-rndt:label-key(.) =
                                   gn-fn-rndt:label-key(current())]]
                        [not(preceding-sibling::*[local-name() = 'dt'])]">
    <xsl:copy>
      <xsl:apply-templates mode="rndt-repeated-label" select="@*"/>
    </xsl:copy>
  </xsl:template>

  <!-- Heading of a block right below a section heading that says the same,
       or more ("Conformità: specifiche" over "Conformità"): drop it -->
  <xsl:template mode="rndt-repeated-label"
                match="*[matches(local-name(), '^h[1-7]$')]
                        [not(preceding-sibling::*)]
                        [parent::*[local-name() = 'div' and contains(@class, 'entry')]
                                  /preceding-sibling::*[1][matches(local-name(), '^h[1-7]$')]
                                  [starts-with(gn-fn-rndt:label-key(.),
                                               gn-fn-rndt:label-key(current()))]]"/>

  <!-- Same filter for the list of tabs (copy of the core template) -->
  <xsl:template mode="render-toc" match="view" priority="10">
    <xsl:variable name="visibleTabs"
                  select="tab[gn-fn-metadata:check-elementandsession-visibility(
                            $schema, $metadata, $serviceInfo,
                            @displayIfRecord, @displayIfServiceInfo)]"/>
    <xsl:if test="$tabs = 'true' and count($visibleTabs) > 1">
      <ul class="view-outline nav nav-tabs nav-tabs-advanced">
        <xsl:for-each select="$visibleTabs">
          <li>
            <a href="#gn-tab-{@id}">
              <xsl:value-of select="gn-fn-render:get-schema-strings($schemaStrings, @id)"/>
            </a>
          </li>
        </xsl:for-each>
      </ul>
    </xsl:if>
  </xsl:template>

</xsl:stylesheet>
