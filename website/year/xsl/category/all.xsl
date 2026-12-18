<?xml version="1.0" encoding="utf-8"?>
<!-- OSCARS website created by Scott McDonald -->
<!--
  /categories/all.xml once ballots are in: how many players got each category right, and
  a chart of the guesses for every category.

    categories-results       The whole view.
    category-results-table   Category / Correct / Wrong / Graph, one row per award.
    category-charts          A poster strip and guess chart for each category.
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:template name="categories-results">
    <div id="name">Category Results</div>
    <br />
    <xsl:call-template name="category-results-table" />
    <br />
    <xsl:call-template name="category-charts" />
  </xsl:template>

  <xsl:template name="category-results-table">
    <xsl:variable name="playerCount"
      select="count($ballots/player)" />
    <xsl:variable name="graphWidth" select="250" />
    <table>
      <thead>
        <tr>
          <th class="header">Category</th>
          <th>Correct</th>
          <th>Wrong</th>
          <th>Graph</th>
        </tr>
      </thead>
      <tbody>
        <xsl:for-each select="$results/awards/category">
          <xsl:variable name="name" select="@name" />
          <tr>
            <td class="header">
              <a href="#{@name}">
                <xsl:value-of select="@name" />
              </a>
              <xsl:apply-templates
                select="$definitions/column[@name = $name]"
                mode="tieBreaker" />
            </td>
            <!-- "|Winner 1||Winner 2|" so we can test if a guess is one of the winners -->
            <xsl:variable name="winners">
              <xsl:for-each select="nominee">
                <xsl:value-of select="concat('|', @name, '|')" />
              </xsl:for-each>
            </xsl:variable>
            <xsl:choose>
              <xsl:when test="string($winners)">
                <xsl:variable name="correct"
                  select="count($ballots/player/category[@name = $name and contains($winners, concat('|', @nominee, '|'))])" />
                <td class="correct">
                  <center>
                    <xsl:value-of select="$correct" />
                  </center>
                </td>
                <td class="incorrect">
                  <center>
                    <xsl:value-of select="$playerCount - $correct" />
                  </center>
                </td>
                <td>
                  <xsl:variable name="greenWidth"
                    select="$graphWidth * $correct div $playerCount" />
                  <img src="/images/bar_green.bmp" height="15"
                    width="{$greenWidth}" />
                  <img src="/images/bar_red.bmp" height="15"
                    width="{$graphWidth - $greenWidth}" />
                </td>
              </xsl:when>
              <xsl:otherwise>
                <!-- Not announced yet -->
                <td class="unannounced" />
                <td class="unannounced" />
                <td>
                  <img src="/images/bar_grey.bmp" height="15"
                    width="{$graphWidth}" />
                </td>
              </xsl:otherwise>
            </xsl:choose>
          </tr>
        </xsl:for-each>
      </tbody>
    </table>
  </xsl:template>

  <xsl:template name="category-charts">
    <xsl:for-each select="$definitions/column[nominee]">
      <br />
      <br />
      <br />
      <table>
        <tr>
          <th>
            <br />
            <a id="{@name}" href="{@name}.xml">
              <xsl:value-of select="@name" />
            </a>
            <xsl:call-template name="tie-breaker-note" />
            <br />
            <br />
          </th>
        </tr>
        <tr>
          <td id="rank">
            <a id="{@name}" href="{@name}.xml">
              <xsl:apply-templates select="nominee" mode="poster">
                <xsl:with-param name="category"
                  select="current()/@name" />
                <xsl:with-param name="width"
                  select="500 div count(current()/nominee)" />
              </xsl:apply-templates>
              <br />
              <xsl:apply-templates select="." mode="chart">
                <xsl:with-param name="border" select="0" />
              </xsl:apply-templates>
            </a>
          </td>
        </tr>
      </table>
    </xsl:for-each>
  </xsl:template>
</xsl:stylesheet>