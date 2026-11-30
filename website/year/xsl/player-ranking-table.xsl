<?xml version="1.0" encoding="utf-8"?>
<!-- OSCARS website created by Scott McDonald -->
<!--
  The sortable rankings table (Name / Rank / BPR / WPR / Score / Time), used on the all
  players page and at the bottom of each player page.

  player-table  Writes the empty HTML table, then a <script> that fills it in. The script is
                assembled from the templates in player-ranking-script.xsl, in this order:
                  1. ranking-player-script  the Player class
                  2. ranking-data-script    one Player per ballot
                  3. ranking-table-script   connects the SortableTable to the HTML table
                  4. ranking-update-script  works out ranks and keeps them up to date

  Parameter inPlayer: the player being viewed. Leave it out on the all players page.
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:template name="player-table">
    <xsl:param name="inPlayer" />
    <table>
      <thead>
        <tr>
          <th id="link_header" class="sortable header"
            onclick="table.sort('link')"
            style="cursor: pointer">
            <u>Name</u>
          </th>
          <th id="rank_header" class="sortable" onclick="table.sort('rank')"
            style="cursor: pointer">
            <u>Rank</u>
          </th>
          <xsl:if test="not($ended)">
            <th id="bpr_header" class="sortable" onclick="table.sort('bpr')"
              style="cursor: pointer">
              <u>BPR</u>
            </th>
            <th id="wpr_header" class="sortable" onclick="table.sort('wpr')"
              style="cursor: pointer">
              <u>WPR</u>
            </th>
          </xsl:if>
          <th id="scoreText_header" class="sortable"
            onclick="table.sort('scoreText')"
            style="cursor: pointer">
            <u>Score</u>
          </th>
          <th id="timeText_header" class="sortable"
            onclick="table.sort('timeText')"
            style="cursor: pointer">
            <u>Time</u>
          </th>
        </tr>
      </thead>
      <tbody id="players">
        <xsl:for-each select="$ballots/player">
          <tr>
            <td class="header" />
            <td class="rank" />
            <xsl:if test="not($ended)">
              <td class="rank" />
              <td class="rank" />
            </xsl:if>
            <td class="rank" />
            <td class="rank" />
          </tr>
        </xsl:for-each>
      </tbody>
    </table>
    <script>
      <xsl:call-template name="ranking-player-script" />
      <xsl:call-template name="ranking-data-script">
        <xsl:with-param name="inPlayer" select="$inPlayer" />
      </xsl:call-template>
      <xsl:call-template name="ranking-table-script" />
      <xsl:call-template name="ranking-update-script">
        <xsl:with-param name="inPlayer" select="$inPlayer" />
      </xsl:call-template>
    </script>
  </xsl:template>
</xsl:stylesheet>