<?xml version="1.0" encoding="utf-8"?>
<!-- OSCARS website created by Scott McDonald -->
<!--
  Page for /players/<id>.xml. This file only decides WHICH view to show:

    id="all", before the ceremony   player-collecting-ballots.xsl  Ballots are being collected
    id="all", after it starts       player-all.xsl                 Winners so far + all rankings
    id="<number>"                   player-detail.xsl              One player's guesses and rank

  Pieces used by more than one view:
    player-ranking-table.xsl   The sortable rankings table (HTML)
    player-ranking-script.xsl  The JavaScript that ranks the players and fills the table
    player-script.xsl          JavaScript for scoring and for sorting any table
    player-detail-script.xsl   JavaScript for the guesses table on a player's page

  Everything is included here, not inside each other, so every file can use the variables
  from include.xsl ($definitions, $results, $ballots, $ended, ...). XSLT 1.0 does not allow
  the same file to be included twice.
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:include href="include.xsl" />
  <xsl:include href="player-script.xsl" />
  <xsl:include href="player-collecting-ballots.xsl" />
  <xsl:include href="player-all.xsl" />
  <xsl:include href="player-detail.xsl" />
  <xsl:include href="player-detail-script.xsl" />
  <xsl:include href="player-ranking-table.xsl" />
  <xsl:include href="player-ranking-script.xsl" />

  <xsl:template match="/player">
    <html>
      <xsl:call-template name="header" />
      <body>
        <script>
          <xsl:call-template name="scoring-script" />
          <xsl:call-template name="sortable-table-script" />
        </script>
        <center>
          <xsl:choose>
            <xsl:when test="@id = 'all'">
              <xsl:choose>
                <xsl:when test="count($results/awards) = 0">
                  <xsl:call-template name="all-players-collecting" />
                </xsl:when>
                <xsl:otherwise>
                  <xsl:call-template name="all-players-rankings" />
                </xsl:otherwise>
              </xsl:choose>
            </xsl:when>
            <!-- Easter egg -->
            <xsl:when
              test="$ballots/player[@id = current()/@id]/@firstName = 'Rick' and $ballots/player[@id = current()/@id]/@lastName = 'Astley'">
              <iframe width="560" height="315"
                src="https://www.youtube.com/embed/dQw4w9WgXcQ?autoplay=1&amp;mute=1"
                frameborder="0" allow="autoplay; encrypted-media" />
            </xsl:when>
            <xsl:otherwise>
              <xsl:call-template name="player-detail" />
            </xsl:otherwise>
          </xsl:choose>
        </center>
      </body>
      <xsl:call-template name="footer" />
    </html>
  </xsl:template>
</xsl:stylesheet>