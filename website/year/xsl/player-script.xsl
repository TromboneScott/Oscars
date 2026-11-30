<?xml version="1.0" encoding="utf-8"?>
<!-- OSCARS website created by Scott McDonald -->
<!--
  JavaScript shared by every player page. Included by player.xsl, which writes both
  templates inside one <script> element at the top of the page.

    scoring-script         Turns the results into JavaScript objects (one Category per
                           award) and formats scores, including the tie breaker decimals.
    sortable-table-script  The SortableTable class. It sorts a table when a column heading
                           is clicked.

  Also here: js-string and escapeQuotes, for safely writing names into JavaScript.
  Note: inside JavaScript, write && as &amp;&amp; and < as &lt; because this is XML.
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:template name="scoring-script">
    const tieBreakerCount = <xsl:value-of select="count($definitions/column[@tieBreaker and
        @name = $results/awards/category/@name])"/>;
    function formatScore(score) {
      const padded = score.toString().padStart(tieBreakerCount + 1, '0');
      return tieBreakerCount === 0 ? padded :
          padded.slice(0, -tieBreakerCount) + '.' + padded.slice(-tieBreakerCount);
    }

    class Category {
      constructor(value, winners) {
        this.value = value;
        this.winners = winners;
        this.isAnnounced = winners.length > 0;
      }

      correct(guess) {
        return this.winners.includes(guess);
      }
    }

    const categories = [];
    let winners = [];
    let tieBreaker;
    <xsl:for-each select="$results/awards/category">
      winners = [];
      <xsl:for-each select="nominee">
        winners.push(<xsl:call-template name="js-string">
          <xsl:with-param name="text" select="@name" />
        </xsl:call-template>);
      </xsl:for-each>

      tieBreaker = <xsl:value-of
          select="number($definitions/column[@name = current()/@name]/@tieBreaker)"/>;
      categories.push(new Category(Math.pow(10, tieBreakerCount) +
          (tieBreaker ? Math.pow(10, tieBreakerCount - tieBreaker) : 0), winners));
    </xsl:for-each>
  </xsl:template>

  <xsl:template name="sortable-table-script">
    const players = [];
    const nameSort = ['lastName', 'firstName'];

    // Table that can sort and update the underlying HTML table
    class SortableTable {
      constructor(headers, defaultSort, sortFieldsFunction, colorFunction) {
        this.elements = Array.from(document.getElementById("players")
            .getElementsByTagName("tr")).map(row => row.getElementsByTagName("td"));
        this.headers = headers;
        this.sortFieldsFunction = sortFieldsFunction;
        this.colorFunction = colorFunction;

        this.sortColumnKey = 'sortColumn';
        this.sortDescendingKey = 'sortDescending';
        const storedSortColumn = sessionStorage.getItem(this.sortColumnKey);
        const isValidSortColumn = headers.includes(storedSortColumn);
        this.sortColumn = isValidSortColumn ? storedSortColumn : headers[defaultSort];
        this.sortDescending = isValidSortColumn &amp;&amp;
            sessionStorage.getItem(this.sortDescendingKey) === 'true';
        sessionStorage.removeItem(this.sortColumnKey);
        sessionStorage.removeItem(this.sortDescendingKey);
      }

      // Sorts the data in the table, adds arrows to the header and updates the table
      sort(column) {
        // Determine the sort column and sort order
        if (column !== undefined) {
          this.sortDescending = this.sortColumn === column &amp;&amp; !this.sortDescending;
          this.sortColumn = column;
        }

        // Sort the data
        const sortFields = this.sortFieldsFunction(this.sortColumn);
        const allFields = sortFields.concat(nameSort);
        players.sort((a, b) => {
          return allFields.reduce((total, field, index) => total !== 0 ? total :
              (this.sortDescending &amp;&amp; index &lt; sortFields.length ? -1 : 1) *
              (typeof a[field] === 'number' ? a[field] - b[field] :
                  a[field].localeCompare(b[field], undefined, {sensitivity: 'base'})), 0);
        });

        // Update the table
        this.headers.forEach((header, column) => {
          document.getElementById(`${header}_header`).dataset.sort =
              this.sortColumn !== header ? '' :
                  this.sortDescending !== (header === 'scoreText') ? 'desc' : 'asc';
          players.forEach((player, row) => {
              this.elements[row][column].innerHTML = player[header];
              this.elements[row][column].style.backgroundColor =
                  this.colorFunction(player, header);
          });
        });
      }
    }
  </xsl:template>

  <!-- Writes $text as a double-quoted JavaScript string, e.g. "O\"Brien" -->
  <xsl:template name="js-string">
    <xsl:param name="text" />
    <xsl:text>"</xsl:text>
    <xsl:call-template name="escapeQuotes">
      <xsl:with-param name="text" select="$text" />
    </xsl:call-template>
    <xsl:text>"</xsl:text>
  </xsl:template>

  <!-- Puts a backslash in front of every double quote in $text -->
  <xsl:template name="escapeQuotes">
    <xsl:param name="text" />
    <xsl:value-of select="substring-before(concat($text, '&quot;'), '&quot;')" />
    <xsl:if test="contains($text, '&quot;')">
      <xsl:text>\&quot;</xsl:text>
      <xsl:call-template name="escapeQuotes">
        <xsl:with-param name="text" select="substring-after($text, '&quot;')" />
      </xsl:call-template>
    </xsl:if>
  </xsl:template>
</xsl:stylesheet>