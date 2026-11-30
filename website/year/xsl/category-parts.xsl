<?xml version="1.0" encoding="utf-8"?>
<!-- OSCARS website created by Scott McDonald -->
<!--
  Small pieces shared by the category views (see category.xsl).

    /definitions/column/nominee    A nominee's poster and name in a gray table cell.
    /definitions/column (chart)    The bar chart image of how players picked in a category.
    tie-breaker-note               "Tie Breaker: 3" under a category name. Call it while the
                                   current node is a column from definitions.xml.
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:template match="/definitions/column/nominee">
    <xsl:param name="category" />
    <td style="background-color: silver; text-align: center">
      <xsl:apply-templates select="." mode="poster">
        <xsl:with-param name="category" select="$category" />
      </xsl:apply-templates>
      <br />
      <xsl:value-of select="@name" />
    </td>
  </xsl:template>

  <xsl:template match="/definitions/column" mode="chart">
    <xsl:param name="border" />
    <img border="{$border}" alt="{@name}" title="{@name}">
      <xsl:attribute name="src">
        <xsl:value-of select="concat(@name, '.png?_=')" />
        <xsl:for-each
          select="$results/awards/category[@name = current()/@name]/nominee">
          <xsl:value-of select="concat(@name, '|')" />
        </xsl:for-each>
      </xsl:attribute>
    </img>
  </xsl:template>

  <xsl:template name="tie-breaker-note">
    <xsl:if test="@tieBreaker">
      <br />
      <span style="font-weight: normal">
        <i>Tie Breaker: <xsl:value-of select="@tieBreaker" /></i>
      </span>
    </xsl:if>
  </xsl:template>
</xsl:stylesheet>