<?xml version="1.0" encoding="utf-8"?>
<!-- OSCARS website created by Scott McDonald -->
<!--
  /players/all.xml once the ceremony has started (or finished): the winners announced so
  far and everyone's ranking.

    all-players-rankings  The whole view. Ends with the sortable rankings table.
    winners-grid          Poster for each award, 6 per row, linking to the category page.
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:template name="all-players-rankings">
    <xsl:if test="count($results/awards/category/nominee) > 0">
      <xsl:call-template name="winners-grid" />
    </xsl:if>
    <h3 style="display: inline">Rankings</h3>
    <br />
    <br />
    <xsl:call-template name="player-table">
      <xsl:with-param name="inInfo">
        <div>
          <xsl:if test="not($ended)">
            <u>BPR / WPR</u> - Best Possible Rank / Worst Possible
          Rank: If guesses for all remaining <a
              href="{$rootDir}categories">
              categories
            </a>
          turn out to be correct / incorrect. <br />
            <br />
          </xsl:if>
          <u>
          Score</u> - One point for each correct <a
            href="{$rootDir}categories">category</a> plus .1 for tie
          breaker #1, .01 for #2, .001 for #3, etc. </div>
      </xsl:with-param>
    </xsl:call-template>
  </xsl:template>

  <xsl:template name="winners-grid">
    <a href="{$rootDir}categories">
      <h2>OSCAR WINNERS</h2>
    </a>
    <table style="table-layout: fixed; width: 600px">
      <xsl:variable name="rowSize" select="6" />
      <xsl:for-each
        select="$results/awards/category[position() mod $rowSize = 1]">
        <tr class="unannounced">
          <xsl:for-each
            select=".|following-sibling::category[position() &lt; $rowSize]">
            <td
              style="text-align: center; vertical-align: top; white-space: normal">
              <a id="{@name}"
                href="{$rootDir}categories/{@name}.xml">
                <xsl:apply-templates select="nominee"
                  mode="poster">
                  <xsl:with-param name="category" select="@name" />
                  <xsl:with-param name="width" select="'50'" />
                </xsl:apply-templates>
                <xsl:if test="not(nominee)">
                  <img
                    src="/images/trophy_poster.png"
                    alt="?"
                    title="Not Yet Announced" width="50" />
                </xsl:if>
                <br />
                <xsl:call-template name="getOrDefault">
                  <xsl:with-param name="value"
                    select="$definitions/column[@name = current()/@name]/@wrappingName" />
                  <xsl:with-param name="default" select="@name" />
                </xsl:call-template>
              </a>
            </td>
          </xsl:for-each>
        </tr>
      </xsl:for-each>
    </table>
    <br />
    <br />
    <br />
  </xsl:template>
</xsl:stylesheet>