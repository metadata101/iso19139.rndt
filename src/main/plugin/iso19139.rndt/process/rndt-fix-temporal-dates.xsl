<?xml version="1.0" encoding="UTF-8"?>
<!--
  Begin and end of the temporal extent: RNDT wants a date, yyyy-mm-dd or yyyymmdd (rule M203 of the RNDT
  schematron). Turn the other values that hold a date into yyyy-mm-dd:
  - date-time or date with a time zone: the date as written, without time and time zone;
  - year-month or year: the first day of the period for the begin, the last day for the end.
  Values with no date to be found (e.g. 31/12/2009) are left alone: the schematron keeps reporting them.
-->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:geonet="http://www.fao.org/geonetwork"
                xmlns:gmd="http://www.isotc211.org/2005/gmd"
                xmlns:gml="http://www.opengis.net/gml/3.2"
                xmlns:gn-fn-rndt="http://geonetwork-opensource.org/xsl/functions/profiles/iso19139.rndt"
                version="2.0"
                exclude-result-prefixes="#all">

  <xsl:import href="process-utility.xsl"/>

  <xsl:variable name="rndt-fix-temporal-dates-loc">
    <msg id="a" xml:lang="eng">The dates of the temporal extent are not in the RNDT format. Run this task to fix them: </msg>
    <msg id="a" xml:lang="ita">Le date dell'estensione temporale non sono nel formato RNDT. Lancia questo processo per correggerle: </msg>
  </xsl:variable>

  <!-- The date for a begin or end position, or nothing if it needs no fix or has none. -->
  <xsl:function name="gn-fn-rndt:fixed-temporal-date" as="xs:string?">
    <xsl:param name="position" as="element()"/>

    <xsl:variable name="value" select="normalize-space($position)"/>
    <xsl:variable name="isEnd" select="local-name($position) = 'endPosition'"/>
    <!-- First day of the year-month or year -->
    <xsl:variable name="firstDay"
                  select="if (matches($value, '^\d{4}-\d{2}$')) then concat($value, '-01')
                          else if (matches($value, '^\d{4}$')) then concat($value, '-01-01')
                          else ''"/>
    <xsl:variable name="length"
                  select="xs:yearMonthDuration(if (string-length($value) = 4) then 'P1Y' else 'P1M')"/>

    <xsl:variable name="date"
                  select="if (matches($value, '^\d{4}-\d{2}-\d{2}([T ]\d{2}:\d{2}.*|Z|[+\-]\d{2}:\d{2})$'))
                            then substring($value, 1, 10)
                          else if (not($firstDay castable as xs:date)) then ''
                          else if ($isEnd)
                            then string(xs:date($firstDay) + $length - xs:dayTimeDuration('P1D'))
                          else $firstDay"/>
    <xsl:sequence select="$date[. castable as xs:date]"/>
  </xsl:function>

  <xsl:template name="list-rndt-fix-temporal-dates">
    <suggestion process="rndt-fix-temporal-dates"/>
  </xsl:template>

  <xsl:template name="analyze-rndt-fix-temporal-dates">
    <xsl:param name="root"/>

    <xsl:variable name="fixes"
                  select="for $p in $root//gmd:identificationInfo/*/*:extent/gmd:EX_Extent/gmd:temporalElement/*/gmd:extent
                                      /gml:TimePeriod//(gml:beginPosition|gml:endPosition)[gn-fn-rndt:fixed-temporal-date(.)]
                          return concat(normalize-space($p), ' → ', gn-fn-rndt:fixed-temporal-date($p))"/>
    <xsl:if test="exists($fixes)">
      <suggestion process="rndt-fix-temporal-dates" id="{generate-id()}" category="extent" target="extent">
        <name>
          <xsl:value-of select="concat(geonet:i18n($rndt-fix-temporal-dates-loc, 'a', $guiLang),
                                       string-join($fixes, ', '))"/>
        </name>
        <operational>true</operational>
        <form/>
      </suggestion>
    </xsl:if>
  </xsl:template>

  <xsl:template match="gmd:identificationInfo/*/*:extent/gmd:EX_Extent/gmd:temporalElement/*/gmd:extent
                         /gml:TimePeriod//gml:beginPosition[gn-fn-rndt:fixed-temporal-date(.)]|
                       gmd:identificationInfo/*/*:extent/gmd:EX_Extent/gmd:temporalElement/*/gmd:extent
                         /gml:TimePeriod//gml:endPosition[gn-fn-rndt:fixed-temporal-date(.)]"
                priority="3">
    <xsl:copy>
      <xsl:apply-templates select="@*"/>
      <xsl:value-of select="gn-fn-rndt:fixed-temporal-date(.)"/>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="@*|node()">
    <xsl:copy>
      <xsl:apply-templates select="@*|node()"/>
    </xsl:copy>
  </xsl:template>

  <!-- Always remove geonet:* elements. -->
  <xsl:template match="geonet:*" priority="2"/>
</xsl:stylesheet>
