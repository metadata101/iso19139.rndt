<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" version="2.0">
  <xsl:import href="../../iso19139/process/keywords-comma-exploder.xsl"/>

  <!-- The iso19139 messages, plus Italian. -->
  <xsl:variable name="keyword-comma-loc">
    <msg id="a" xml:lang="eng">Keyword field contains "," (ie.</msg>
    <msg id="b" xml:lang="eng">). Run this task to explode those keywords.</msg>
    <msg id="c" xml:lang="eng">and</msg>
    <msg id="a" xml:lang="fre">Un mot clé contient le caractère "," (ie.</msg>
    <msg id="b" xml:lang="fre">). Exécuter cette action pour le corriger.</msg>
    <msg id="c" xml:lang="fre">et</msg>
    <msg id="a" xml:lang="dut">Keyword veld bevat "," (ie.</msg>
    <msg id="b" xml:lang="dut">). Voer deze taak uit om die zoekwoorden op te splitsen.</msg>
    <msg id="c" xml:lang="dut">en</msg>
    <msg id="a" xml:lang="ita">Un campo parola chiave contiene "," (es.</msg>
    <msg id="b" xml:lang="ita">). Lancia questo processo per dividere queste parole chiave.</msg>
    <msg id="c" xml:lang="ita">e</msg>
  </xsl:variable>
</xsl:stylesheet>
