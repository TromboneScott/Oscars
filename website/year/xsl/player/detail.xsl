<?xml version="1.0" encoding="utf-8"?>
<!-- OSCARS website created by Scott McDonald -->
<!--
  /players/<id>.xml: one player's rank, their guesses (optionally compared to an opponent),
  and the rankings table with this player highlighted.

    player-detail            The whole page, top to bottom.
    player-rank-summary      "Rank 3 out of 84" box and the possible-rank text.
    player-guesses-controls  The "Compare to Opponent" and "Using Results" drop downs.
    player-guesses-table     Category / Guess / Opponent / Actual table.
    player-rankings-legend   Explains the red / green / brown names in the rankings.

  The JavaScript that fills in the guesses table is in detail-script.xsl.
  The rankings table at the bottom is player-table (ranking-table.xsl).
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:template name="player-detail">
    <xsl:variable name="playerName"
      select="concat($ballots/player[@id = current()/@id]/@firstName, ' ', $ballots/player[@id = current()/@id]/@lastName)" />
    <div
      id="name">
      <xsl:value-of select="$playerName" />
    </div>
    <br />
    <xsl:call-template name="player-rank-summary" />
    <br />
    <h3>Guesses</h3>
    <xsl:call-template name="player-guesses-controls" />
    <br />
    <br />
    <xsl:call-template name="player-guesses-table" />
    <script>
      <xsl:call-template name="player-guesses-script" />
    </script>
    <br />
    <br />
    <br />
    <h3 style="display: inline">Rankings</h3>
    <xsl:call-template name="player-table">
      <xsl:with-param name="inPlayer" select="." />
      <xsl:with-param name="inInfo">
        <xsl:call-template name="player-rankings-legend">
          <xsl:with-param name="playerName" select="$playerName" />
        </xsl:call-template>
      </xsl:with-param>
    </xsl:call-template>
  </xsl:template>

  <xsl:template name="player-rank-summary">
    <!-- The rank box with a thermometer to the right of it. The mercury is at the player's rank
         (rank 1 at the top, last place at the bottom). The two dotted lines are the best and
         worst possible ranks. The script in ranking-script.xsl positions them. -->
    <div class="rank-with-thermometer">
      <table>
        <tr>
          <td id="rank">Rank <div id="rank">
              <a id="player_rank" />
            </div> Out of <xsl:value-of
              select="count($ballots/player)" />
          </td>
        </tr>
      </table>
      <div id="thermometer">
        <div id="thermo_tube" />
        <div id="thermo_bulb" />
        <div id="thermo_joint" />
        <div id="thermo_best" class="thermo-limit">
          <div />
          <div />
          <div />
        </div>
        <div id="thermo_worst" class="thermo-limit">
          <div />
          <div />
          <div />
        </div>
      </div>
    </div>
    <br />
    <br />
    <xsl:if test="not($ended)">
      <a id="possible_rank" />
      <br />
    </xsl:if>
  </xsl:template>

  <xsl:template name="player-guesses-controls">
    <xsl:variable name="player" select="." />
    Compare to Opponent:
    <select data-storage-key="selectedOpponent">
      <option value="-1">-- Select Opponent --</option>
      <xsl:for-each select="$ballots/player[@id != $player/@id]">
        <option value="{@id}">
          <xsl:apply-templates select='.' mode='playerName' />
        </option>
      </xsl:for-each>
    </select>
    <xsl:if test="$results/awards/category[not(nominee)]">
      <br />
      Using Results:
      <select data-storage-key="selectedResults">
        <option value="current">Current</option>
        <option value="best">Best Possible</option>
        <option value="worst">Worst Possible</option>
      </select>
    </xsl:if>
  </xsl:template>

  <xsl:template name="player-guesses-table">
    <xsl:variable name="player" select="." />
    <table>
      <thead>
        <tr>
          <th class="header">
            <a href="{$rootDir}categories">
              Category
            </a>
          </th>
          <th>Guess</th>
          <th id="opponentHeader" class="hidden" />
          <th>Actual</th>
        </tr>
      </thead>
      <tbody>
        <xsl:for-each select="$results/awards/category">
          <xsl:variable name="categoryName" select="@name" />
          <xsl:variable name="categoryDefinition"
            select="$definitions/column[@name = $categoryName]" />
          <xsl:variable name="playerGuess"
            select="$ballots/player[@id = $player/@id]/category[@name = $categoryName]/@nominee" />
          <tr>
            <xsl:apply-templates select="." mode="attribute">
              <xsl:with-param name="nominee" select="$playerGuess" />
            </xsl:apply-templates>
            <td class="header">
              <a href="{$rootDir}categories/{@name}.xml">
                <xsl:value-of select="@name" />
              </a>
              <xsl:apply-templates select="$categoryDefinition"
                mode="tieBreaker" />
            </td>
            <td class="guessColumn">
              <xsl:value-of select="$playerGuess" />
            </td>
            <td class="opponentColumn hidden" />
            <td class="actualColumn">
              <xsl:for-each select="nominee">
                <xsl:if test="position() > 1">, </xsl:if>
                <xsl:value-of select="@name" />
              </xsl:for-each>
            </td>
          </tr>
        </xsl:for-each>
      </tbody>
      <tfoot>
        <tr>
          <th class="header">Total</th>
          <th id="playerScore" />
          <th id="opponentScore" class="hidden" />
          <th id="actualScore" />
        </tr>
        <tr class="time">
          <td class="header">
            <xsl:value-of select="'Show Running Time'" />
            <xsl:apply-templates
              select="$definitions/column[@name = 'Time']"
              mode="tieBreaker" />
          </td>
          <td id="totalTime_guess" style="text-align: center" />
          <td id="opponentTime" style="text-align: center" class="hidden" />
          <td id="totalTime_actual" style="text-align: center" />
        </tr>
      </tfoot>
    </table>
  </xsl:template>

  <xsl:template name="player-rankings-legend">
    <xsl:param name="playerName" />
    <a class="decision" data-decision="L">
      Players in <font color="red">red</font> will finish above <xsl:value-of
        select="$playerName" />
    </a>
    <a class="decision" data-decision="W">
      Players in <font color="green">green</font> will finish
      below <xsl:value-of
        select="$playerName" />
    </a>
    <a class="decision" data-decision="T">
      Players in <font color="SaddleBrown">brown</font> will
      finish tied with <xsl:value-of
        select="$playerName" />
    </a>
  </xsl:template>
</xsl:stylesheet>