<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" version="2.0">
  <xsl:import href="../../iso19139/process/linked-data-checker.xsl"/>

  <!-- The iso19139 messages, plus Italian. -->
  <xsl:variable name="linked-data-checker-loc">
    <msg id="a" xml:lang="eng"> returns an error (</msg>
    <msg id="b" xml:lang="eng">). Run this task to remove it.</msg>
    <msg id="a" xml:lang="fre"> a retourné une erreur (</msg>
    <msg id="b" xml:lang="fre">). Si l'erreur persiste, corriger le lien manuellement ou exécuter
      cette action pour le supprimer.
    </msg>
    <msg id="a" xml:lang="dut"> is niet bereikbaar of geeft een fout (</msg>
    <msg id="b" xml:lang="dut">). Functie verwijdert de link.</msg>
    <msg id="a" xml:lang="ita"> ritorna un errore (</msg>
    <msg id="b" xml:lang="ita">). Lancia questo processo per eliminarlo.</msg>
  </xsl:variable>
</xsl:stylesheet>
