<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" version="2.0">
  <xsl:import href="../../iso19139/process/scale-denominator-formatter.xsl"/>

  <!-- The iso19139 messages, plus Italian. -->
  <xsl:variable name="scale-denominator-loc">
    <msg id="a" xml:lang="eng">The following values are not recommended for scale denominator: </msg>
    <msg id="b" xml:lang="eng">. Run this task to try to fix it (them).</msg>
    <msg id="a" xml:lang="fre">Les valeurs suivantes ne sont pas recommandées pour le dénominateur
      de l'échelle :
    </msg>
    <msg id="b" xml:lang="fre">. Exécuter cette action pour le corriger.</msg>
    <msg id="a" xml:lang="dut">De volgende waardes worden zijn niet aanbevolen in het element schaal: </msg>
    <msg id="b" xml:lang="dut">. Voer deze functie uit om het bij te werken.</msg>
    <msg id="a" xml:lang="ita">Questi valori non sono raccomandati per il denominatore di scala: </msg>
    <msg id="b" xml:lang="ita">. Lancia questo processo per correggerli.</msg>
  </xsl:variable>
</xsl:stylesheet>
