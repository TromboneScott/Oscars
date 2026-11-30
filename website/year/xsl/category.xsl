<?xml version="1.0" encoding="utf-8"?>
<!-- OSCARS website created by Scott McDonald -->
<!--
  Page for /categories/<name>.xml. This file only decides WHICH view to show:

    name="all", before ballots are in   category-collecting-ballots.xsl  Categories and nominees
    name="all", after ballots are in    category-all.xsl                 Results and pick charts
    name="<a category>"                 category-detail.xsl              Every player's pick

  category-parts.xsl has small pieces shared by those views.

  Everything is included here, not inside each other, so every file can use the variables
  from include.xsl ($definitions, $results, $ballots, ...). XSLT 1.0 does not allow the same
  file to be included twice.
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:include href="include.xsl" />
  <xsl:include href="category-parts.xsl" />
  <xsl:include href="category-collecting-ballots.xsl" />
  <xsl:include href="category-all.xsl" />
  <xsl:include href="category-detail.xsl" />

  <xsl:template match="/category">
    <html>
      <xsl:call-template name="header" />
      <body>
        <center>
          <xsl:choose>
            <xsl:when test="@name = 'all'">
              <xsl:choose>
                <xsl:when test="count($ballots/player) = 0">
                  <xsl:call-template name="categories-before-ballots" />
                </xsl:when>
                <xsl:otherwise>
                  <xsl:call-template name="categories-results" />
                </xsl:otherwise>
              </xsl:choose>
            </xsl:when>
            <xsl:otherwise>
              <xsl:call-template name="category-detail" />
            </xsl:otherwise>
          </xsl:choose>
        </center>
      </body>
      <xsl:call-template name="footer" />
    </html>
  </xsl:template>
</xsl:stylesheet>