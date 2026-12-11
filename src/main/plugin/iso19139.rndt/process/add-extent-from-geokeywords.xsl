<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" version="2.0">
  <xsl:import href="../../iso19139/process/add-extent-from-geokeywords.xsl"/>

  <!-- The iso19139 messages, plus Italian. -->
  <xsl:variable name="add-extent-loc">
    <msg id="a" xml:lang="eng">Keyword field contains place keywords (ie.</msg>
    <msg id="b" xml:lang="eng">). Try to compute metadata extent using thesaurus.</msg>
    <msg id="a" xml:lang="fre">Certains mots clés sont de type géographique (ie.</msg>
    <msg id="b" xml:lang="fre">). Exécuter cette action pour essayer de calculer l'emprise à partir
      des thésaurus.
    </msg>
    <msg id="a" xml:lang="dut">Er zijn trefwoorden opgenomen die een locatie beschrijven (ie.</msg>
    <msg id="b" xml:lang="dut">). Probeer metadata dekking te berekenen met behulp van de opgenomen trefwoorden.</msg>
    <msg id="a" xml:lang="ita">Il campo parola chiave contiene termini geografici (es.</msg>
    <msg id="b" xml:lang="ita">). Prova a calcolare l'estensione geografica usando i dati del thesaurus.</msg>
  </xsl:variable>
</xsl:stylesheet>
