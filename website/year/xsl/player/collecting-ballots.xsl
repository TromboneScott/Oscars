<?xml version="1.0" encoding="utf-8"?>
<!-- OSCARS website created by Scott McDonald -->
<!--
  /players/all.xml BEFORE the ceremony: ballots are still coming in.

    all-players-collecting  The "ballots are being collected" notice.
    ballots-received        Sortable list of who has turned in a ballot so far.
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:template name="all-players-collecting">
    <table>
      <tr>
        <td id="rank">
          <br />
          <b>BALLOTS ARE BEING COLLECTED</b>
          <br />
          <br />
          <img
            src="/images/Ballots.jpg"
            alt="&#9993; - &#9993; - &#9993; - &#9993; - &#9993;"
            title="Counting Ballots" width="200" />
          <br />
          <br />
          Ballots will be listed here a few minutes after being
          cast. <br /> Ballot contents will be loaded after all
          ballots have been collected. <br />
          <br />
          <i>Check here
          for live results during the Oscars broadcast.</i>
          <br />
          <br />
        </td>
      </tr>
    </table>
    <xsl:if test="count($results/ballots/player) > 0">
      <xsl:call-template name="ballots-received" />
    </xsl:if>
  </xsl:template>

  <xsl:template name="ballots-received">
    <br />
    <br />
    <h3> Ballots Received: <xsl:value-of
        select="count($results/ballots/player)" />
    </h3>
    <table>
      <thead>
        <tr>
          <th id="received_header" class="sortable"
            onclick="table.sort('received')"
            style="cursor:pointer">
            <u>Received</u>
          </th>
          <th id="name_header" class="sortable"
            onclick="table.sort('name')" style="cursor: pointer">
            <u>Name</u>
          </th>
        </tr>
      </thead>
      <tbody id="players">
        <xsl:for-each select="$results/ballots/player">
          <tr>
            <td style="padding-left: 10px; padding-right: 10px" />
            <td style="padding-left: 10px; padding-right: 10px" />
          </tr>
        </xsl:for-each>
      </tbody>
    </table>
    <script>
      class Player {
        constructor(timestamp, firstName, lastName, name) {
          this.timestamp = timestamp;
          this.received = new Intl.DateTimeFormat("en-US", {
            month: "2-digit",
            day: "2-digit",
            year: "numeric",
            hour: "2-digit",
            minute: "2-digit",
            second: "2-digit",
            hour12: true
          }).format(new Date(timestamp)).replace(",", "");
          this.firstName = firstName;
          this.lastName = lastName;
          this.name = name;
        }
      }

      // Load the player ballots from XML files
      <xsl:for-each select="$results/ballots/player">
        players.push(new Player(
            "<xsl:value-of select="@timestamp"/>",
            <xsl:call-template name="js-string">
              <xsl:with-param name="text" select="@firstName" />
            </xsl:call-template>,
            <xsl:call-template name="js-string">
              <xsl:with-param name="text" select="@lastName" />
            </xsl:call-template>,
            <xsl:call-template name="js-string">
              <xsl:with-param name="text">
                <xsl:apply-templates select="." mode="playerName" />
              </xsl:with-param>
            </xsl:call-template>
        ));
      </xsl:for-each>

      const table = new SortableTable(
          ["received", "name"],
          0,
          sort => sort === 'name' ? nameSort : ['timestamp'],
          (player, field) => 'silver'
      );

      table.sort();
    </script>
  </xsl:template>
</xsl:stylesheet>