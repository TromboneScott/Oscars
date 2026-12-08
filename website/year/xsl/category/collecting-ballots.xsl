<?xml version="1.0" encoding="utf-8"?>
<!-- OSCARS website created by Scott McDonald -->
<!--
  /categories/all.xml BEFORE all ballots are in: just the list of categories and their
  nominees (no player picks to show yet).
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:template name="categories-before-ballots">
    <div id="name">Categories</div>
    <br />
    <i>Players' picks in each category will be loaded after all
      ballots are received.</i>
    <br />
    <br />
    <table style="border-collapse: collapse">
      <xsl:for-each
        select="$definitions/column[count(nominee) > 0]">
        <!-- Up to 5 nominees fit in one row. More go in a second row. -->
        <tr>
          <xsl:if test="count(nominee) &lt;= 5">
            <xsl:attribute name="style">
              border-bottom: 3pt solid black
            </xsl:attribute>
          </xsl:if>
          <th style="border-right: 3pt solid black"
            rowspan="{(count(nominee) + 4) div 5}">
            <xsl:value-of select="@name" />
            <xsl:call-template name="tie-breaker-note" />
          </th>
          <xsl:apply-templates
            select="nominee[position() &lt;= 5]">
            <xsl:with-param name="category" select="@name" />
          </xsl:apply-templates>
        </tr>
        <tr style="border-bottom: 3pt solid black">
          <xsl:apply-templates select="nominee[position() > 5]">
            <xsl:with-param name="category" select="@name" />
          </xsl:apply-templates>
        </tr>
      </xsl:for-each>
    </table>
  </xsl:template>
</xsl:stylesheet>