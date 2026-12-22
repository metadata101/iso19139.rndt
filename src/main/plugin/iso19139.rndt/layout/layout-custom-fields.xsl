<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:gmd="http://www.isotc211.org/2005/gmd"
                xmlns:srv="http://www.isotc211.org/2005/srv"
                xmlns:gts="http://www.isotc211.org/2005/gts"
                xmlns:gco="http://www.isotc211.org/2005/gco"
                xmlns:gmx="http://www.isotc211.org/2005/gmx"
                xmlns:gml="http://www.opengis.net/gml/3.2"
                xmlns:gml320="http://www.opengis.net/gml"
                xmlns:geonet="http://www.fao.org/geonetwork"
                xmlns:java="java:org.fao.geonet.util.XslUtil"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:gn="http://www.fao.org/geonetwork"
                xmlns:gn-fn-metadata="http://geonetwork-opensource.org/xsl/functions/metadata"
                xmlns:gn-fn-rndt="http://geonetwork-opensource.org/xsl/functions/profiles/iso19139.rndt"
                xmlns:java-xsl-util="java:org.fao.geonet.util.XslUtil"
                xmlns:saxon="http://saxon.sf.net/"
                xmlns:xlink="http://www.w3.org/1999/xlink"
                version="2.0"
                xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#"
                xmlns:skos="http://www.w3.org/2004/02/skos/core#"
                extension-element-prefixes="saxon"
                exclude-result-prefixes="#all">

  <xsl:variable name="thesaurusDir" select="java:getThesaurusDir()"/>

  <!-- INSPIRE codelist URIs are found with and without the hyphen in
       "metadata-codelist": same value. -->
  <xsl:function name="gn-fn-rndt:codelist-uri" as="xs:string">
    <xsl:param name="uri"/>
    <xsl:sequence select="replace(normalize-space($uri), '/metadatacodelist/', '/metadata-codelist/')"/>
  </xsl:function>

  <!-- Label of a concept in the given language, otherwise the English one, otherwise any. -->
  <xsl:function name="gn-fn-rndt:concept-label" as="xs:string">
    <xsl:param name="concept" as="element()?"/>
    <xsl:param name="lang"/>
    <xsl:sequence select="normalize-space(($concept/skos:prefLabel[@xml:lang = $lang],
                                           $concept/skos:prefLabel[@xml:lang = 'en'],
                                           $concept/skos:prefLabel)[1])"/>
  </xsl:function>

  <!-- The editor stylesheet holds the layouts of every schema, and the RNDT
       templates below are in the iso19139 mode, so each match checks the
       global $schema: they must not apply to plain iso19139 records. -->

  <!-- Readonly element. Priority 2001: above the codelist template of
       layout.xsl (2000), which would otherwise tie for hierarchyLevel.
       The hierarchy level decides the RNDT rules of a record and comes from its template:
       for datasets and series only the templates can change it. -->
  <xsl:template mode="mode-iso19139" priority="2001" match="
  gmd:metadataStandardName[$schema = 'iso19139.rndt']|
  gmd:metadataStandardVersion[$schema = 'iso19139.rndt']|
  gmd:hierarchyLevelName[$schema = 'iso19139.rndt']|
  gmd:hierarchyLevel[$schema = 'iso19139.rndt' and
                     ($isTemplate = 'n' or boolean(../gmd:identificationInfo/srv:SV_ServiceIdentification))]">
    <xsl:param name="schema" select="$schema" required="no"/>
    <xsl:param name="labels" select="$labels" required="no"/>
    <xsl:param name="overrideLabel" select="''" required="no"/>

    <xsl:variable name="xpath" select="gn-fn-metadata:getXPath(.)"/>
    <xsl:variable name="isoType" select="if (../@gco:isoType) then ../@gco:isoType else ''"/>
    <xsl:variable name="fieldLabelConfig"
                  select="gn-fn-metadata:getLabel($schema, name(), $labels, name(..), $isoType, $xpath)"/>

    <xsl:variable name="labelConfig">
      <xsl:choose>
        <xsl:when test="$overrideLabel != ''">
          <element>
            <label><xsl:value-of select="$overrideLabel"/></label>
          </element>
        </xsl:when>
        <xsl:otherwise>
          <xsl:copy-of select="$fieldLabelConfig"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>

    <xsl:variable name="code" select="*/@codeListValue"/>
    <xsl:variable name="codeLabel"
                  select="$iso19139RNDTcodelists/codelist[@name = 'gmd:MD_ScopeCode']/entry[code = $code]/label/text()"/>

    <xsl:call-template name="render-element">
      <xsl:with-param name="label"
                      select="$labelConfig/*"/>
      <!-- Skip the gn:element nodes added by the editor (GeoNetwork 4 passes
           a single value); for hierarchyLevel use the label of the code. -->
      <xsl:with-param name="value"
                      select="if ($code) then ($codeLabel, $code)[1]
                              else *[namespace-uri(.) != 'http://www.fao.org/geonetwork']"/>
      <xsl:with-param name="cls" select="local-name()"/>
      <xsl:with-param name="xpath" select="$xpath"/>
      <xsl:with-param name="type" select="gn-fn-metadata:getFieldType($editorConfig, name(), '', $xpath)"/>
      <xsl:with-param name="name" select="''"/>
      <xsl:with-param name="editInfo" select="*/gn:element"/>
      <xsl:with-param name="parentEditInfo" select="gn:element"/>
      <xsl:with-param name="isDisabled" select="true()"/>
    </xsl:call-template>

  </xsl:template>

  <!-- RNDT encodes quantitative results as gmd:value/gco:Record/gco:Real
       (rule M35). The iso19139 layout of GeoNetwork 4 renders gmd:value
       using the text of gco:Record, which here is only whitespace, and the
       editor fails ("more than one item ... normalize-space()"). Render the
       typed value inside gco:Record instead, with the label of gmd:value.
       Not limited to RNDT records: plain iso19139 records have the same problem. -->
  <xsl:template mode="mode-iso19139" priority="2000"
                match="gmd:value[gco:Record/(gco:Real|gco:Integer|gco:Decimal)]">
    <xsl:param name="schema" select="$schema" required="no"/>
    <xsl:param name="labels" select="$labels" required="no"/>

    <xsl:variable name="labelConfig"
                  select="gn-fn-metadata:getLabel($schema, name(), $labels, name(..), '', '')"/>

    <xsl:apply-templates mode="mode-iso19139" select="gco:Record">
      <xsl:with-param name="schema" select="$schema"/>
      <xsl:with-param name="labels" select="$labels"/>
      <xsl:with-param name="overrideLabel" select="string($labelConfig/label)"/>
    </xsl:apply-templates>
  </xsl:template>

  <xsl:template mode="mode-iso19139" match="gmd:resourceConstraints[$schema = 'iso19139.rndt' and not(gmd:MD_Constraints) and boolean(gmd:MD_LegalConstraints/*/gmx:Anchor)]">
    <xsl:param name="schema" select="$schema" required="no"/>
    <xsl:param name="labels" select="$labels" required="no"/>
    <xsl:param name="refToDelete" required="no"/>
    <xsl:param name="overrideLabel" required="no"/>
    <xsl:for-each select="gmd:MD_LegalConstraints/*">
        <xsl:if test="./name()='gmd:otherConstraints' and boolean(./gmx:Anchor) and boolean(../gmd:accessConstraints)">
          <xsl:variable name="thesaurusId" select="'httpinspireeceuropaeumetadatacodelistLimitationsOnPublicAccess-LimitationsOnPublicAccess.rdf'"/>
          <xsl:call-template name="iso19139.rndt-select">
            <xsl:with-param name="thesaurusId" select="$thesaurusId"/>
            <xsl:with-param name="currElement" select="."/>
            <xsl:with-param name="refToDelete" select="$refToDelete"/>
            <xsl:with-param name="schema" select="$schema"/>
            <xsl:with-param name="labels" select="$labels"/>
            <xsl:with-param name="lang" select="'it'"/>
            <xsl:with-param name="isRequired" select="true()"/>
          </xsl:call-template>
        </xsl:if>
      <xsl:if test="./name()='gmd:otherConstraints' and boolean(./gmx:Anchor) and boolean(../gmd:useConstraints)">
        <xsl:variable name="thesaurusId" select="'httpinspireeceuropaeumetadatacodelistConditionsApplyingToAccessAndUse-ConditionsApplyingToAccessAndUse.rdf'"/>
        <xsl:call-template name="iso19139.rndt-select">
          <xsl:with-param name="thesaurusId" select="$thesaurusId"/>
          <xsl:with-param name="currElement" select="."/>
          <xsl:with-param name="refToDelete" select="$refToDelete"/>
          <xsl:with-param name="schema" select="$schema"/>
          <xsl:with-param name="labels" select="$labels"/>
          <xsl:with-param name="lang" select="'it'"/>
          <xsl:with-param name="isRequired" select="true()"/>
        </xsl:call-template>
      </xsl:if>
    </xsl:for-each>
  </xsl:template>

  <xsl:template mode="mode-iso19139" match="gmd:transferOptions/gmd:MD_DigitalTransferOptions/gmd:onLine/gmd:CI_OnlineResource[$schema = 'iso19139.rndt']">
    <xsl:param name="schema" select="$schema" required="no"/>
    <xsl:param name="labels" select="$labels" required="no"/>
    <xsl:param name="refToDelete" required="no"/>
    <xsl:param name="overrideLabel" required="no"/>
    <xsl:variable name="isService" select="boolean(../../../../../../gmd:identificationInfo/srv:SV_ServiceIdentification)"/>
    <xsl:for-each select="*">
      <xsl:choose>
        <xsl:when test="./name()='gmd:protocol' and boolean(./gmx:Anchor)">
          <xsl:call-template name="iso19139.rndt-select">
            <xsl:with-param name="thesaurusId" select="'httpinspireeceuropaeumetadatacodelistProtocolValue-ProtocolValue.rdf'"/>
            <xsl:with-param name="currElement" select="."/>
            <xsl:with-param name="refToDelete" select="$refToDelete"/>
            <xsl:with-param name="schema" select="$schema"/>
            <xsl:with-param name="labels" select="$labels"/>
            <xsl:with-param name="lang" select="'it'"/>
            <xsl:with-param name="isRequired" select="true()"/>
          </xsl:call-template>
        </xsl:when>
        <xsl:when test="./name()='gmd:applicationProfile' and not($isService) and boolean(./gmx:Anchor)">
          <xsl:call-template name="iso19139.rndt-select">
            <xsl:with-param name="thesaurusId" select="'httpinspireeceuropaeumetadatacodelistSpatialDataServiceType-SpatialDataServiceType.rdf'"/>
            <xsl:with-param name="currElement" select="."/>
            <xsl:with-param name="refToDelete" select="$refToDelete"/>
            <xsl:with-param name="schema" select="$schema"/>
            <xsl:with-param name="labels" select="$labels"/>
            <xsl:with-param name="lang" select="'it'"/>
            <xsl:with-param name="isRequired" select="true()"/>
          </xsl:call-template>
        </xsl:when>
        <xsl:when test="./name()='gmd:description' and boolean(./gmx:Anchor)">
          <xsl:call-template name="iso19139.rndt-select">
            <xsl:with-param name="thesaurusId" select="'httpinspireeceuropaeumetadatacodelistOnLineDescriptionCode-OnLineDescriptionCode.rdf'"/>
            <xsl:with-param name="currElement" select="."/>
            <xsl:with-param name="refToDelete" select="$refToDelete"/>
            <xsl:with-param name="schema" select="$schema"/>
            <xsl:with-param name="labels" select="$labels"/>
            <xsl:with-param name="lang" select="'it'"/>
            <xsl:with-param name="isRequired" select="true()"/>
          </xsl:call-template>
        </xsl:when>
        <xsl:otherwise>
          <xsl:if test="not($isService and ./name()='gmd:applicationProfile')">
            <xsl:apply-templates mode="mode-iso19139" select=".">
              <xsl:with-param name="schema" select="$schema"/>
              <xsl:with-param name="labels" select="$labels"/>
              <xsl:with-param name="refToDelete" select="$refToDelete"/>
              <xsl:with-param name="overrideLabel" select="$overrideLabel"/>
            </xsl:apply-templates>
          </xsl:if>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:for-each>
  </xsl:template>


  <!--
      Produces a select for the field using the provided thesaurus id. Add also some javascript to handle element
      population since the select store the concept label and uri inside the option value as {uri}|{label}
   -->
  <xsl:template name="iso19139.rndt-select">
    <xsl:param name="thesaurusId" />
    <xsl:param name="currElement"/>
    <xsl:param name="refToDelete"/>
    <xsl:param name="labels"/>
    <xsl:param name="schema"/>
    <xsl:param name="lang"/>
    <xsl:param name="isRequired" required="no" select="false()"/>
    <xsl:variable name="xpath" select="gn-fn-metadata:getXPath($currElement)"/>
    <xsl:variable name="isoType" select="if (@gco:isoType) then @gco:isoType else ''"/>
    <xsl:variable name="fieldLabelConfig"
                  select="gn-fn-metadata:getLabel($schema, name(), $labels, name(), $isoType, $xpath)"/>
    <xsl:variable name="thesaurusFile" select="concat($thesaurusDir, '/external/thesauri/theme/',$thesaurusId)"/>
    <xsl:variable name="thesaurus" select="document($thesaurusFile)"/>
    <xsl:variable name="concepts" select="$thesaurus/rdf:RDF/skos:Concept"/>

    <xsl:variable name="ref" select="$currElement/gmx:Anchor/geonet:element/@ref"/>
    <xsl:variable name="currentLabel" select="normalize-space(string-join($currElement/gmx:Anchor/text(), ''))"/>
    <xsl:variable name="currentUri" select="normalize-space($currElement/gmx:Anchor/@xlink:href)"/>
    <xsl:variable name="listed"
                  select="$concepts[gn-fn-rndt:codelist-uri(@rdf:about) = gn-fn-rndt:codelist-uri($currentUri)][1]"/>
    <!-- Still to be filled in: no label, and no URI or the one of the codelist itself (templates and add buttons).
         The first concept is proposed. -->
    <xsl:variable name="isEmpty"
                  select="empty($listed) and $currentLabel = ''
                          and ($currentUri = '' or
                               (some $c in $concepts satisfies
                                starts-with(gn-fn-rndt:codelist-uri($c/@rdf:about),
                                            gn-fn-rndt:codelist-uri(concat($currentUri, '/')))))"/>
    <!-- Any other value, e.g. a licence, is not in the list: it must be shown and saved as it is. -->
    <xsl:variable name="isUnlisted" select="empty($listed) and not($isEmpty)"/>
    <xsl:variable name="selected" select="if ($isEmpty) then $concepts[1] else $listed"/>
    <div class="form-group gn-field {if ($isRequired) then 'gn-required' else ''}" id="gn-el-{if ($refToDelete) then $refToDelete/@ref else $ref}">
    <label class="col-sm-2 control-label">
          <xsl:value-of select="$fieldLabelConfig/label"/>
    </label>
      <div class="col-sm-9 col-xs-11 gn-value nopadding-in-table">
       <select name="select-{$ref}"  size="1">
          <xsl:if test="$isUnlisted">
            <option value="{$currentUri}|{$currentLabel}" selected="selected">
              <xsl:value-of select="concat(if ($currentLabel != '') then $currentLabel else $currentUri, ' (valore non in elenco)')"/>
            </option>
          </xsl:if>
          <xsl:for-each select="$concepts">
            <xsl:variable name="label" select="gn-fn-rndt:concept-label(., $lang)"/>
            <option value="{@rdf:about}|{$label}">
              <xsl:if test=". is $selected">
                <xsl:attribute name="selected">selected</xsl:attribute>
              </xsl:if>
              <!-- The INSPIRE registry has no Italian for some concepts: say so in the list only,
                   the record gets the official label without the note. -->
              <xsl:value-of select="if (skos:prefLabel[@xml:lang = $lang]) then $label
                                    else concat($label, ' (traduzione non disponibile)')"/>
            </option>
          </xsl:for-each>
       </select>
      </div>
      <input type="hidden" name="_{$ref}" id="_{$ref}"
             value="{if ($isUnlisted) then $currentLabel else gn-fn-rndt:concept-label($selected, $lang)}"/>
      <input type="hidden" name="_{$ref}_xlinkCOLONhref" id="_{$ref}_xlinkCOLONhref"
             value="{if ($isUnlisted) then $currentUri else $selected/@rdf:about}"/>
      <script type="text/javascript">
        $(document).ready(function(){
          $("select[name=select-<xsl:value-of select="$ref"/>]").on('change', function() {
            var separator = this.value.indexOf('|');
            $('#_<xsl:value-of select="$ref"/>').val(this.value.substring(separator + 1));
            $('#_<xsl:value-of select="$ref"/>_xlinkCOLONhref').val(this.value.substring(0, separator));
          });
        });
      </script>
      <xsl:if test="$refToDelete">
        <div class="col-sm-1 gn-control">
          <xsl:call-template name="render-form-field-control-remove">
            <xsl:with-param name="editInfo" select="$refToDelete"/>
          </xsl:call-template>
        </div>
      </xsl:if>
    </div>
  </xsl:template>

  <!-- ===================================================================== -->
  <!-- use a date + display indeterminatePosition attributes -->
  <!-- ===================================================================== -->

  <xsl:template mode="mode-iso19139"
                match="gml:beginPosition[$schema = 'iso19139.rndt']|gml:endPosition[$schema = 'iso19139.rndt']"
                priority="2000">


    <xsl:variable name="xpath" select="gn-fn-metadata:getXPath(.)"/>
    <xsl:variable name="value" select="normalize-space(text())"/>
    <xsl:variable name="isoType" select="if (../@gco:isoType) then ../@gco:isoType else ''"/>
    <xsl:variable name="labelConfig" select="gn-fn-metadata:getLabel($schema, name(), $labels, name(..), $isoType, $xpath)"/>
    <xsl:variable name="attributes">
      <xsl:if test="$isEditing">
        <!-- Create form for all existing attribute (not in gn namespace)
        and all non existing attributes not already present. -->
        <xsl:apply-templates mode="render-for-field-for-attribute"
                             select="@indeterminatePosition">
          <xsl:with-param name="ref" select="gn:element/@ref"/>
          <xsl:with-param name="insertRef" select="gn:element/@ref"/>
        </xsl:apply-templates>
      </xsl:if>
    </xsl:variable>


    <xsl:call-template name="render-element">
      <xsl:with-param name="label"
                      select="$labelConfig"/>
      <xsl:with-param name="name" select="gn:element/@ref"/>
      <xsl:with-param name="value" select="text()"/>
      <xsl:with-param name="cls" select="local-name()"/>
      <xsl:with-param name="xpath" select="$xpath"/>
      <xsl:with-param name="forceDisplayAttributes" select="true()"/>
      <!-- RNDT wants a date (yyyy-mm-dd or yyyymmdd). The browser empties a date input whose value is not
           yyyy-mm-dd, and the value would be lost on save: show any other value as text. The RNDT schematron
           reports the wrong ones, and the suggestion rndt-fix-temporal-dates fixes them. -->
      <xsl:with-param name="type"
                      select="if ($value = '' or (matches($value, '^\d{4}-\d{2}-\d{2}$') and $value castable as xs:date))
                              then 'date' else 'text'"/>
      <xsl:with-param name="editInfo" select="gn:element"/>
      <xsl:with-param name="attributesSnippet" select="$attributes"/>
    </xsl:call-template>
  </xsl:template>

  <xsl:template mode="mode-iso19139"
                match="gmd:LanguageCode[$schema = 'iso19139.rndt']"
                priority="2000">

    <xsl:param name="schema" select="$schema" required="no"/>
    <xsl:param name="labels" select="$labels" required="no"/>
    <xsl:param name="overrideLabel" required="no"/>
    <xsl:param name="refToDelete" required="no"/>

    <xsl:variable name="xpath" select="gn-fn-metadata:getXPath(.)"/>
    <xsl:variable name="isoType" select="if (../@gco:isoType) then ../@gco:isoType else ''"/>
    <xsl:variable name="labelConfig" select="gn-fn-metadata:getLabel($schema, name(), $labels, name(..), $isoType, $xpath)"/>

    <xsl:variable name="languageRef" select="./gn:element/@ref"/>
    <div class="form-group gn-field gn-date gn-required"
         id="gn-el-{$languageRef}"
         data-gn-field-highlight="">
    <label class="col-sm-2 control-label">
      <xsl:choose>
        <xsl:when test="$overrideLabel != ''">
          <xsl:value-of select="$overrideLabel"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="$labelConfig/label"/>
        </xsl:otherwise>
      </xsl:choose>
    </label>
    <div class="col-sm-3 gn-value">
      <xsl:variable name="codelist"
                    select="gn-fn-metadata:getCodeListValues($schema,
                                'gmd:LanguageCode',
                                $iso19139RNDTcodelists,
                                .)"/>
      <xsl:call-template name="render-codelist-as-select">
        <xsl:with-param name="listOfValues" select="$codelist"/>
        <xsl:with-param name="lang" select="$lang"/>
        <xsl:with-param name="isDisabled" select="false()"/>
        <xsl:with-param name="elementRef"
                        select="$languageRef"/>
        <xsl:with-param name="isRequired" select="true()"/>
        <xsl:with-param name="hidden" select="false()"/>
        <xsl:with-param name="valueToEdit"
                        select="./@codeListValue"/>
        <xsl:with-param name="name"
                        select="concat(./gn:element/@ref, '_codeListValue')"/>
      </xsl:call-template>
    </div>
      <xsl:if test="$refToDelete">
        <div class="col-sm-1 gn-control">
          <xsl:call-template name="render-form-field-control-remove">
            <xsl:with-param name="editInfo" select="$refToDelete"/>
          </xsl:call-template>
        </div>
      </xsl:if>
    </div>
  </xsl:template>

  <xsl:template mode="mode-iso19139" priority="2002"
                match="gmd:DQ_Scope[$schema = 'iso19139.rndt' and boolean(../../../../gmd:identificationInfo/srv:SV_ServiceIdentification)]/gmd:level|
                       gmd:DQ_Scope[$schema = 'iso19139.rndt']/gmd:levelDescription">
    <xsl:param name="schema" select="$schema" required="no"/>
    <xsl:param name="labels" select="$labels" required="no"/>
    <xsl:param name="overrideLabel" select="''" required="no"/>
     <xsl:if test="name()='gmd:levelDescription'">
          <xsl:variable name="xpath" select="gn-fn-metadata:getXPath(gmd:MD_ScopeDescription/gmd:other/gco:CharacterString)"/>
          <xsl:variable name="isoType" select="if (../@gco:isoType) then ../@gco:isoType else ''"/>
          <xsl:variable name="fieldLabelConfig"
                        select="gn-fn-metadata:getLabel($schema, name(gmd:MD_ScopeDescription/gmd:other), $labels, name(gmd:MD_ScopeDescription/gmd:other), $isoType, $xpath)"/>

          <xsl:variable name="labelConfig">
            <xsl:choose>
              <xsl:when test="$overrideLabel != ''">
                <element>
                  <label><xsl:value-of select="$overrideLabel"/></label>
                </element>
              </xsl:when>
              <xsl:otherwise>
                <xsl:copy-of select="$fieldLabelConfig"/>
              </xsl:otherwise>
            </xsl:choose>
          </xsl:variable>

          <xsl:call-template name="render-element">
            <xsl:with-param name="label"
                            select="$labelConfig/*"/>
            <xsl:with-param name="value" select="gmd:MD_ScopeDescription/gmd:other/gco:CharacterString"/>
            <xsl:with-param name="cls" select="local-name()"/>
            <xsl:with-param name="xpath" select="$xpath"/>
            <xsl:with-param name="type" select="gn-fn-metadata:getFieldType($editorConfig, name(), '', $xpath)"/>
            <xsl:with-param name="name" select="''"/>
            <xsl:with-param name="editInfo" select="*/gn:element"/>
            <xsl:with-param name="parentEditInfo" select="gn:element"/>
            <xsl:with-param name="isDisabled" select="true()"/>
          </xsl:call-template>
        </xsl:if>
        <xsl:if test="name()='gmd:level'">
          <xsl:variable name="xpath" select="gn-fn-metadata:getXPath(./gmd:MD_ScopeCode)"/>
          <xsl:variable name="isoType" select="if (../@gco:isoType) then ../@gco:isoType else ''"/>
          <xsl:variable name="labelConfig" select="gn-fn-metadata:getLabel($schema, name(./gmd:MD_ScopeCode), $labels, name(.), $isoType, $xpath)"/>

          <xsl:variable name="elementRef" select="./gmd:MD_ScopeCode/gn:element/@ref"/>
          <xsl:variable name="valueToEdit" select="./gmd:MD_ScopeCode/@codeListValue"/>
          <div class="form-group gn-field gn-date gn-required"
               id="gn-el-{$elementRef}"
               data-gn-field-highlight="">
          <label class="col-sm-2 control-label">
            <xsl:choose>
              <xsl:when test="$overrideLabel != ''">
                <xsl:value-of select="$overrideLabel"/>
              </xsl:when>
              <xsl:otherwise>
                <xsl:value-of select="$labelConfig/label"/>
              </xsl:otherwise>
            </xsl:choose>
          </label>
          <div class="col-sm-3 gn-value">
          <xsl:variable name="codelist"
                        select="gn-fn-metadata:getCodeListValues($schema,
                                'gmd:MD_ScopeCode',
                                $iso19139RNDTcodelists,
                                .)"/>
          <xsl:call-template name="render-codelist-as-select">
            <xsl:with-param name="listOfValues" select="$codelist"/>
            <xsl:with-param name="lang" select="$lang"/>
            <xsl:with-param name="isDisabled" select="true()"/>
            <xsl:with-param name="elementRef"
                            select="$elementRef"/>
            <xsl:with-param name="isRequired" select="true()"/>
            <xsl:with-param name="hidden" select="false()"/>
            <xsl:with-param name="valueToEdit"
                            select="$valueToEdit"/>
            <xsl:with-param name="name"
                            select="concat(./gn:element/@ref, '_codeListValue')"/>
          </xsl:call-template>
          </div>
          </div>
        </xsl:if>
  </xsl:template>

</xsl:stylesheet>
