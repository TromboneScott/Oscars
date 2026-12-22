<?xml version="1.0" encoding="utf-8"?>
<!-- OSCARS website created by Scott McDonald -->
<!--
  /categories/<name>.xml: one category, with every player's guess.

    category-detail        A box with the name, tie breaker and point value on a white row and
                           the guess chart on a gray row, which is red (top) and green
                           (bottom) in the ratio of wrong to correct guesses once the award is
                           announced. Then the table below.
    category-ballots-table One row per player, one column per nominee, with a check mark
                           on the nominee that player guessed. Green / red once announced.

  Parameters of category-ballots-table:
    categoryName        The category's name, e.g. "Best Picture"
    categoryDefinition  That category's column in definitions.xml (its nominees)
    awards              That category's entry in results.xml (empty until announced)
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:template name="category-detail">
    <xsl:variable name="categoryName" select="@name" />
    <xsl:variable
      name="categoryDefinition"
      select="$definitions/column[@name = $categoryName]" />
    <xsl:variable
      name="awards"
      select="$results/awards/category[@name = $categoryName]" />
    <xsl:variable name="playerCount" select="count($ballots/player)" />
    <!-- "|Winner 1||Winner 2|" so we can test if a guess is one of the winners -->
    <xsl:variable name="winners">
      <xsl:for-each select="$awards/nominee">
        <xsl:value-of select="concat('|', @name, '|')" />
      </xsl:for-each>
    </xsl:variable>
    <table>
      <tr>
        <th>
          <div id="name">
            <xsl:value-of select="$categoryName" />
          </div>
          Tie Breaker: <xsl:value-of select="$categoryDefinition/@tieBreaker" />
          <xsl:if test="not(normalize-space($categoryDefinition/@tieBreaker))"> NO </xsl:if>
          <br />
          Point Value: <xsl:if test="$categoryDefinition/@tieBreaker">
            <xsl:value-of
              select="substring('1.00000000000000000000', 1,
                  $categoryDefinition/@tieBreaker + 1)" />
          </xsl:if>
          <xsl:text>1</xsl:text>
          <xsl:if test="count($awards/nominee) > 1">
            <br />
            <br />
            <b>TIE</b> - Everyone who selected one of the winners in this category gets the
            points. </xsl:if>
          <br />
        </th>
      </tr>
      <tr>
        <td id="rank">
          <!-- Gray until announced, then red on top for the players that were wrong and green
               below for the players that were right, in proportion to how many of each -->
          <xsl:if test="string($winners) and $playerCount > 0">
            <xsl:variable name="correct"
              select="count($ballots/player/category[@name = $categoryName and contains($winners, concat('|', @nominee, '|'))])" />
            <xsl:variable name="wrongPercent"
              select="100 * ($playerCount - $correct) div $playerCount" />
            <xsl:attribute name="style">
              <xsl:value-of
                select="concat('background: linear-gradient(to bottom, red ', $wrongPercent, '%, limegreen ', $wrongPercent, '%)')" />
            </xsl:attribute>
            <!-- A tip for the cell's background. Any tip on an image in it shows instead. -->
            <xsl:attribute name="title">
              <xsl:value-of
                select="concat('Correct Guesses: ', round(100 - $wrongPercent), '%')" />
            </xsl:attribute>
          </xsl:if>
          <xsl:apply-templates
            select="$categoryDefinition" mode="chart">
            <xsl:with-param name="border" select="0" />
          </xsl:apply-templates>
        </td>
      </tr>
    </table>
    <br />
    <br />
    <br />
    <xsl:call-template name="category-ballots-table">
      <xsl:with-param name="categoryName" select="$categoryName" />
      <xsl:with-param name="categoryDefinition" select="$categoryDefinition" />
      <xsl:with-param name="awards" select="$awards" />
    </xsl:call-template>
  </xsl:template>

  <xsl:template name="category-ballots-table">
    <xsl:param name="categoryName" />
    <xsl:param name="categoryDefinition" />
    <xsl:param name="awards" />
    <table>
      <thead>
        <tr>
          <th class="header">
            <xsl:value-of select="$categoryName" />
          </th>
          <xsl:for-each select="$categoryDefinition/nominee">
            <th>
              <xsl:apply-templates select="$awards" mode="attribute">
                <xsl:with-param name="nominee" select="@name" />
              </xsl:apply-templates>
              <xsl:apply-templates select="." mode="poster">
                <xsl:with-param name="category" select="$categoryName" />
                <xsl:with-param name="width" select="50" />
              </xsl:apply-templates>
              <br />
              <xsl:value-of select="." />
            </th>
          </xsl:for-each>
        </tr>
      </thead>
      <tbody>
        <xsl:for-each select="$ballots/player">
          <xsl:variable name="guess"
            select="category[@name = $categoryName]/@nominee" />
          <tr>
            <xsl:apply-templates select="$awards" mode="attribute">
              <xsl:with-param name="nominee" select="$guess" />
            </xsl:apply-templates>
            <td class="header">
              <a>
                <xsl:attribute name="href">
                  <xsl:apply-templates select="." mode="playerURL" />
                </xsl:attribute>
                <xsl:apply-templates select="." mode="playerName" />
              </a>
            </td>
            <xsl:for-each select="$categoryDefinition/nominee">
              <td id="selection">
                <xsl:if test="@name = $guess">
                  ✔
                </xsl:if>
              </td>
            </xsl:for-each>
          </tr>
        </xsl:for-each>
      </tbody>
      <tfoot>
        <tr>
          <th class="header">Total</th>
          <xsl:for-each select="$categoryDefinition/nominee">
            <th>
              <xsl:apply-templates select="$awards" mode="attribute">
                <xsl:with-param name="nominee" select="@name" />
              </xsl:apply-templates>
              <xsl:value-of
                select="count($ballots/player/category[@name = $categoryName and @nominee = current()/@name])" />
            </th>
          </xsl:for-each>
        </tr>
      </tfoot>
    </table>
  </xsl:template>
</xsl:stylesheet>