<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" version="2.0">
  <xsl:import href="../../iso19139/process/related-metadata-checker.xsl"/>

  <!-- The iso19139 messages, plus Italian. -->
  <xsl:variable name="related-metadata-checker-loc">
    <msg id="a" xml:lang="eng">not found (</msg>
    <msg id="b" xml:lang="eng">). Run this task to remove it.</msg>
    <msg id="a" xml:lang="fre">non trouvé (</msg>
    <msg id="b" xml:lang="fre">). Si l'erreur persiste, corriger le lien manuellement ou exécuter
      cette action pour le supprimer.
    </msg>
    <msg id="a" xml:lang="dut"> is niet gevonden (</msg>
    <msg id="b" xml:lang="dut">). Functie verwijdert de link.</msg>
    <msg id="a" xml:lang="ita">non trovato (</msg>
    <msg id="b" xml:lang="ita">). Lancia questo processo per eliminarlo.</msg>
  </xsl:variable>
</xsl:stylesheet>
