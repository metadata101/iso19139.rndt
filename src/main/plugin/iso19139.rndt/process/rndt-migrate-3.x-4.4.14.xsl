<?xml version="1.0" encoding="UTF-8"?>
<!--
  Migration of records created with the 3.x RNDT plugin (and of templates loaded
  before this version) to what the 4.4.14 plugin expects. Run it once on the
  catalogue after the migration; records already correct are left unchanged.

  1. Quality of service criteria. The "Qualità dei servizi" process and the
     service templates wrote the INSPIRE criteria with a URI that does not exist,
       http://inspire.ec.europa.eu/metadata-codelist/QualityOfServiceCriteriaCode/<code>
     (the templates also without the hyphen in "metadata-codelist"). The code
     list is
       http://inspire.ec.europa.eu/metadata-codelist/QualityOfServiceCriteria/<code>
     The same process also wrote two units of measure with a leading space.

  2. INSPIRE code lists. The 3.x thesauri of LimitationsOnPublicAccess,
     ConditionsApplyingToAccessAndUse and PriorityDataset carried unofficial
     Italian labels (English copies, " [ITA]" markers, own translations), and
     the editor wrote them into the records. A record keeps matching its 4.4
     thesaurus only if it uses that thesaurus' label. The Anchors of these
     concepts (matched by URI) get it, and the superseded PriorityDataset concept
     NationallyDesignatedAreasCDDA is replaced by its successor. The labels are
     those of the INSPIRE registry (Italian where it has it, English otherwise),
     except where AgID's RNDT converter writes its own Italian text, which
     converted records already carry: "Nessuna limitazione al pubblico accesso",
     "Nessuna condizione applicabile", "Condizioni sconosciute" (thesauri/ of the
     plugin).
-->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:geonet="http://www.fao.org/geonetwork"
                xmlns:gmd="http://www.isotc211.org/2005/gmd"
                xmlns:gmx="http://www.isotc211.org/2005/gmx"
                xmlns:xlink="http://www.w3.org/1999/xlink"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:gn-fn-rndt="http://geonetwork-opensource.org/xsl/functions/profiles/iso19139.rndt"
                version="2.0"
                exclude-result-prefixes="#all">

  <!-- 1. Quality of service criteria -->

  <xsl:variable name="wrongCriteria"
                select="'^https?://inspire\.ec\.europa\.eu/metadata-?codelist/QualityOfServiceCriteriaCode/'"/>

  <xsl:template match="gmd:nameOfMeasure/gmx:Anchor/@xlink:href[matches(., $wrongCriteria)]">
    <xsl:variable name="fixed"
                  select="replace(., $wrongCriteria,
                                  'http://inspire.ec.europa.eu/metadata-codelist/QualityOfServiceCriteria/')"/>
    <xsl:message select="concat('rndt-migrate: ', ., ' -> ', $fixed)"/>
    <xsl:attribute name="xlink:href" select="$fixed"/>
  </xsl:template>

  <xsl:template match="gmd:valueUnit/@xlink:href[. != normalize-space(.)]">
    <xsl:attribute name="xlink:href" select="normalize-space(.)"/>
  </xsl:template>

  <!-- 2. INSPIRE code lists -->

  <xsl:variable name="officialConcepts" as="element(concept)*">
      <!-- LimitationsOnPublicAccess -->
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/LimitationsOnPublicAccess/INSPIRE_Directive_Article13_1a" label="public access limited according to Article 13(1)(a) of the INSPIRE Directive"/>
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/LimitationsOnPublicAccess/INSPIRE_Directive_Article13_1b" label="public access limited according to Article 13(1)(b) of the INSPIRE Directive"/>
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/LimitationsOnPublicAccess/INSPIRE_Directive_Article13_1c" label="public access limited according to Article 13(1)(c) of the INSPIRE Directive"/>
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/LimitationsOnPublicAccess/INSPIRE_Directive_Article13_1d" label="public access limited according to Article 13(1)(d) of the INSPIRE Directive"/>
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/LimitationsOnPublicAccess/INSPIRE_Directive_Article13_1e" label="public access limited according to Article 13(1)(e) of the INSPIRE Directive"/>
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/LimitationsOnPublicAccess/INSPIRE_Directive_Article13_1f" label="public access limited according to Article 13(1)(f) of the INSPIRE Directive"/>
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/LimitationsOnPublicAccess/INSPIRE_Directive_Article13_1g" label="public access limited according to Article 13(1)(g) of the INSPIRE Directive"/>
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/LimitationsOnPublicAccess/INSPIRE_Directive_Article13_1h" label="public access limited according to Article 13(1)(h) of the INSPIRE Directive"/>
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/LimitationsOnPublicAccess/noLimitations" label="Nessuna limitazione al pubblico accesso"/>
      <!-- ConditionsApplyingToAccessAndUse -->
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/ConditionsApplyingToAccessAndUse/conditionsUnknown" label="Condizioni sconosciute"/>
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/ConditionsApplyingToAccessAndUse/noConditionsApply" label="Nessuna condizione applicabile"/>
      <!-- PriorityDataset: the concepts that 3.12 labelled in Italian -->
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/PriorityDataset/DrinkingWaterProtectionAreas-dir-2000-60" label="Drinking water protection areas (Water Framework Directive)"/>
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/PriorityDataset/FloodRiskZones-dir-2007-60" label="Flood risk zones (Floods Directive)"/>
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/PriorityDataset/FloodedAreas-dir-2007-60" label="Flooded areas (Floods Directive)"/>
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/PriorityDataset/Lakes-dir-2000-60" label="Lakes (Water Framework Directive)"/>
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/PriorityDataset/MajorRoads-dir-2002-49" label="Major roads (Noise Directive)"/>
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/PriorityDataset/OtherProtectedAreas-dir-2000-60" label="Other protected areas (Water Framework Directive)"/>
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/PriorityDataset/ProtectedAreas-dir-2000-60" label="Protected areas (Water Framework Directive)"/>
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/PriorityDataset/Rivers-dir-2000-60" label="Rivers (Water Framework Directive)"/>
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/PriorityDataset/dir-2000-60" label="Directive 2000/60/EC"/>
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/PriorityDataset/dir-2002-49" label="Directive 2002/49/EC"/>
      <!-- PriorityDataset: superseded in the registry -->
      <concept uri="http://inspire.ec.europa.eu/metadata-codelist/PriorityDataset/NationallyDesignatedAreasCDDA" replacedBy="http://inspire.ec.europa.eu/metadata-codelist/PriorityDataset/NationallyDesignatedAreas" label="Nationally designated areas"/>
  </xsl:variable>

  <!-- Compare URIs regardless of http/https and of the hyphen in "metadata-codelist" -->
  <xsl:function name="gn-fn-rndt:codelist-key" as="xs:string">
    <xsl:param name="uri" as="xs:string?"/>
    <xsl:sequence select="replace(normalize-space($uri),
                            '^https?://inspire\.ec\.europa\.eu/metadata-?codelist/', '')"/>
  </xsl:function>

  <xsl:function name="gn-fn-rndt:official-concept" as="element(concept)?">
    <xsl:param name="uri" as="xs:string?"/>
    <xsl:sequence select="$officialConcepts[gn-fn-rndt:codelist-key(@uri) = gn-fn-rndt:codelist-key($uri)][1]"/>
  </xsl:function>

  <xsl:template match="gmx:Anchor[gn-fn-rndt:official-concept(@xlink:href)]">
    <xsl:variable name="concept" select="gn-fn-rndt:official-concept(@xlink:href)"/>
    <xsl:variable name="href" select="($concept/@replacedBy, $concept/@uri)[1]"/>
    <xsl:if test="@xlink:href != $href or string(.) != $concept/@label">
      <xsl:message select="concat('rndt-migrate: ', @xlink:href, ' &quot;', ., '&quot; -> ',
                                  $href, ' &quot;', $concept/@label, '&quot;')"/>
    </xsl:if>
    <xsl:copy>
      <xsl:apply-templates select="@* except @xlink:href"/>
      <xsl:attribute name="xlink:href" select="$href"/>
      <xsl:value-of select="$concept/@label"/>
    </xsl:copy>
  </xsl:template>

  <!-- A record with both the superseded concept and its successor keeps one keyword -->
  <xsl:template match="gmd:keyword[gmx:Anchor[gn-fn-rndt:official-concept(@xlink:href)/@replacedBy]]
                                  [some $k in ../gmd:keyword/gmx:Anchor/@xlink:href
                                   satisfies gn-fn-rndt:codelist-key($k) =
                                             gn-fn-rndt:codelist-key(gn-fn-rndt:official-concept(current()/gmx:Anchor/@xlink:href)/@replacedBy)]"/>

  <xsl:template match="@*|node()">
    <xsl:copy>
      <xsl:apply-templates select="@*|node()"/>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="geonet:*" priority="2"/>

</xsl:stylesheet>
