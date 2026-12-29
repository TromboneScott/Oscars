<!-- OSCARS website created by Scott McDonald -->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:output method="html" encoding="utf-8" indent="yes" />
  <xsl:variable name="definitions"
    select="document('../data/definitions.xml')/definitions" />
  <xsl:variable name="rootDir" select="concat('/', $definitions/@year, '/')" />
  <xsl:variable name="resultsFile" select="concat($rootDir, 'data/results.xml')" />
  <xsl:variable name="results" select="document($resultsFile)/results" />
  <xsl:variable name="mappings"
    select="document(concat($rootDir, 'data/mappings.xml'))/mappings" />
  <xsl:variable name="ballots"
    select="document(concat($rootDir, 'data/ballots.xml'))/ballots" />
  <xsl:variable name="started" select="boolean($results/awards/@START)" />
  <xsl:variable name="ended" select="boolean($results/awards/@END)" />
  <xsl:template name="header">
    <xsl:comment>OSCARS website created by Scott McDonald</xsl:comment>
    <head>
      <link rel="stylesheet" type="text/css" href="/css/oscars.css" />
      <meta http-equiv="cache-control"
        content="no-cache, no-store, must-revalidate" />
      <meta http-equiv="expires" content="0" />
      <meta http-equiv="pragma" content="no-cache" />
      <title><xsl:value-of select="$definitions/@year" /> OSCARS</title>
      <style>
        body {
          background-color: PaleGoldenrod;
        }
        .sortable u {
          text-decoration: underline;
        }
        .sortable u::before,
        .sortable u::after {
          text-decoration: none;
          display: inline-block;
        }
        .sortable[data-sort="asc"] u::before,
        .sortable[data-sort="asc"] u::after {
          content: "↑";
        }
        .sortable[data-sort="desc"] u::before,
        .sortable[data-sort="desc"] u::after {
          content: "↓";
        }
        .decision {
          display: none;
        }
        .decision.visible {
          display: block;
        }
        caption.ranking-info {
          text-align: left;
          padding-bottom: 1em;
        }
        caption.ranking-info label {
          display: block;
          margin-top: 1em;
          text-align: center;
          /* Centered under the "Rankings" heading: in the width of the table, or in the width of
             the window when the table is wider (16px is the margins on both sides of the page) */
          width: min(100%, calc(100vw - 16px));
        }
        .hidden {
          display: none;
        }
        /* The thermometer to the right of the rank box on a player page, side by side and
           centered together as one */
        .rank-with-thermometer {
          display: inline-flex;
          align-items: stretch;
        }
        #thermometer {
          position: relative;
          flex: none;
          width: 32px;
          margin-left: 32px;
        }
        #thermometer div {
          position: absolute;
        }
        /* The tube is open at the bottom, where it runs into the bulb. Its background (set by the
           script) is silver above the mercury and red for the mercury. */
        #thermo_tube {
          left: 8px;
          top: 0;
          width: 12px;
          bottom: 16px;
          border: 2px solid black;
          border-bottom: none;
          border-radius: 8px 8px 0 0;
        }
        #thermo_bulb {
          left: 0;
          bottom: 0;
          width: 28px;
          height: 28px;
          border: 2px solid black;
          border-radius: 50%;
          background: red;
        }
        /* Covers the top of the bulb's outline where the tube joins it, so the mercury runs
           from the tube into the bulb */
        #thermo_joint {
          left: 10px;
          width: 12px;
          bottom: 27px;
          height: 5px;
          background: red;
        }
        /* A dotted line across the thermometer, 60px wide and centered on it. It is made of three
           pieces. The best possible rank's line is green all the way across. The worst possible
           rank's line is red but black inside the thermometer, where it crosses the red mercury. */
        .thermo-limit {
          display: none;
          left: -14px;
          width: 60px;
        }
        .thermo-limit div {
          top: 0;
          height: 0;
          border-top: 2px dotted black;
        }
        .thermo-limit div:nth-child(1) {
          left: 0;
          width: 22px;
        }
        .thermo-limit div:nth-child(2) {
          left: 22px;
          width: 16px;
        }
        .thermo-limit div:nth-child(3) {
          left: 38px;
          width: 22px;
        }
        #thermo_best div {
          border-top-color: green;
        }
        #thermo_worst div:nth-child(odd) {
          border-top-color: red;
        }
      </style>
      <script>
        // Session storage that never throws. Safari blocks storage entirely (every call throws
        // SecurityError) when cookies are blocked, so then nothing is remembered between reloads.
        const storage = {
          get(key) {
            try { return sessionStorage.getItem(key); } catch (e) { return null; }
          },
          set(key, value) {
            try { sessionStorage.setItem(key, value); } catch (e) { }
          },
          remove(key) {
            try { sessionStorage.removeItem(key); } catch (e) { }
          }
        };

        // Sends the HTTP request, avoiding cached responses, and performs the action
        function http(method, url, onLoad, onError) {
          const http = new XMLHttpRequest();
          http.open(method, `${url}?_=${Date.now()}`);
          http.onload = () => onLoad(http);
          if (onError)
            http.onerror = http.ontimeout = () => onError(http);
          http.send();
        }

        // Converts a timestamp such as 2026-03-15T17:00:20.423-06:00[America/Denver] to epoch
        // milliseconds (the zone label is dropped because Date.parse can't read it, the offset
        // is kept so the result is the same instant in every time zone)
        function toMillis(text) {
          return Date.parse(text.replace(/\[.*\]$/, ""));
        }

        // Returns how far the server clock is ahead of this device's clock in milliseconds,
        // using the Date header plus the Age a cached copy has been held (both are whole
        // seconds, so 500 ms is added to land in the middle of the second).  Returns 0, meaning
        // use the device clock, if the response has no usable Date header.
        function serverOffset(http, sentAt) {
          const date = Date.parse(http.getResponseHeader("Date"));
          if (isNaN(date))
            return 0;
          const age = Number(http.getResponseHeader("Age")) || 0;
          return date + age * 1000 + 500 - (sentAt + Date.now()) / 2;
        }

        // Reads the start time (actual, or scheduled if not yet started) converted to this
        // device's clock and performs the action
        function readStart(action) {
          <xsl:choose>
            <xsl:when test="$ended">
              // Finished: the running time is fixed, so no clock is needed
              action(Date.now() - (toMillis("<xsl:value-of select="$results/awards/@END" />") -
                  toMillis("<xsl:call-template name="getOrDefault">
                      <xsl:with-param name="value" select="$results/awards/@START" />
                      <xsl:with-param name="default" select="$definitions/@curtain" />
                    </xsl:call-template>")));
            </xsl:when>
            <xsl:otherwise>
              const start = toMillis("<xsl:call-template name="getOrDefault">
                  <xsl:with-param name="value" select="$results/awards/@START" />
                  <xsl:with-param name="default" select="$definitions/@curtain" />
                </xsl:call-template>");
              const sentAt = Date.now();
              http("HEAD", "<xsl:value-of select="$resultsFile"/>",
                  http => action(start - serverOffset(http, sentAt)),
                  () => action(start));
            </xsl:otherwise>
          </xsl:choose>
        }

        <xsl:if test="not($ended)">
          // Reads the last-modified timestamp of the results file and performs the action
          function readModified(action) {
            http("HEAD", "<xsl:value-of select="$resultsFile"/>",
                http => action(http.getResponseHeader("Last-Modified")));
          }

          // Get the last modified timestamp
          readModified(function(updated) {
            // Get the start time (actual or scheduled) of the broadcast
            readStart(function(start) {
              <xsl:if test="not($started)">
                const units = [
                  { label: "Second", size: 60 },
                  { label: "Minute", size: 60 },
                  { label: "Hour",   size: 24 },
                  { label: "Day",    size: Infinity }
                ];
                const countdownElement = document.getElementById("countdown");
                const countdownRow = document.getElementById("countdown_row");
                const startTimezoneOffset =
                    new Date('<xsl:value-of select="$definitions/@curtain" />')
                        .getTimezoneOffset();

                // Repeatedly update the countdown timer
                function update() {
                  let remaining = Math.floor((start - Date.now()) / 1000);
                  countdownElement.style.display = remaining > 0 ? 'inline' : 'none';
                  countdownRow.innerHTML = units.map(unit => {
                    const cell = remaining &lt;= 0 ? '' : `
                      &lt;td style="width:100px; text-align:center">
                        &lt;B style="font-size:60px">${remaining % unit.size}&lt;/B>
                        &lt;br />
                        ${unit.label}${remaining % unit.size === 1 ? "" : "s"}
                      &lt;/td>
                    `;
                    remaining = Math.floor(remaining / unit.size);
                    return cell;
                  }).reverse().join("");
                  document.getElementById("dst").style.display = new Date().getTimezoneOffset() ===
                      startTimezoneOffset ? 'none' : 'inline';
                }
                update();
                setInterval(update, 500);
              </xsl:if>

              // Checks for updates and reloads the page if results changed
              function checkForUpdate() {
                if (document.visibilityState === "visible")
                  readModified(function(latest) {
                    if (latest !== updated) {
                      storage.set('scrollLeft', window.scrollX);
                      storage.set('scrollPosition', window.scrollY);
                      document.querySelectorAll('select[data-storage-key]').forEach(select =>
                          storage.set(select.dataset.storageKey, select.value));
                      document.querySelectorAll('input[type="checkbox"][data-storage-key]')
                          .forEach(box => storage.set(box.dataset.storageKey, box.checked));

                      if (typeof table !== "undefined") {
                        storage.set(table.sortColumnKey, table.sortColumn);
                        storage.set(table.sortDescendingKey, table.sortDescending);
                      }

                      window.location.reload();
                    }
                  });
              }

              // To save bandwidth, check every 30 seconds until the show starts or it is 15
              // minutes before the scheduled start (the curtain), and then every 3 seconds
              function pollDelay() {
                return <xsl:value-of select="$started" /> ||
                    start - Date.now() &lt;= 15 * 60 * 1000 ? 3 : 30;
              }
              function scheduleCheck() {
                setTimeout(function() {
                  checkForUpdate();
                  scheduleCheck();
                }, pollDelay() * 1000);
              }
              scheduleCheck();

              // Check for updates when the page becomes visible
              document.addEventListener("visibilitychange", checkForUpdate);

              // Handle Safari restoring the page from cache
              window.addEventListener("pageshow", function(event) {
                if (event.persisted)
                  checkForUpdate();
              });

              // Extra safety for iOS Safari resume edge cases
              window.addEventListener("focus", checkForUpdate);
            });
          });
        </xsl:if>

        // Restore the scroll position when new data causes the page to be reloaded. This is done
        // when the page loads and again by the rankings table once it is filled in, because
        // filling it in changes the size of the page.
        const savedScrollLeft = storage.get('scrollLeft');
        const savedScrollTop = storage.get('scrollPosition');
        storage.remove('scrollLeft');
        storage.remove('scrollPosition');
        function restoreScroll() {
          if (savedScrollTop !== null)
            window.scrollTo(parseInt(savedScrollLeft, 10) || 0, parseInt(savedScrollTop, 10));
        }
        window.addEventListener("load", restoreScroll);
      </script>
    </head>
    <header>
      <center>
        <a href="{$rootDir}" class="header-link">
          <table id="header" class="oscars-header">
            <tr>
              <td rowspan="3" />
              <td rowspan="3">
                <img src="/images/trophy.png" id="trophy" />
              </td>
              <td>
                <br />
              </td>
              <td rowspan="3">
                <img src="/images/trophy.png" id="trophy" />
              </td>
              <td rowspan="3" />
            </tr>
            <tr>
              <th><xsl:value-of select="$definitions/@year" /> OSCARS</th>
            </tr>
            <tr>
              <td>
                <i>(Unofficial Results)</i>
                <br />
                <br />
              </td>
            </tr>
            <tr>
              <td colspan="5">
                <xsl:apply-templates
                  select="$definitions/column[@name = 'Best Picture']/nominee"
                  mode="poster">
                  <xsl:with-param name="category" select="'Best Picture'" />
                  <xsl:with-param name="width" select="'50'" />
                </xsl:apply-templates>
              </td>
            </tr>
          </table>
        </a>
        <br />
        <hr
          width="500" />
        <a href="{$rootDir}players">PLAYERS</a>
        &#160;&#160;-&#160;&#160; <a href="{$rootDir}categories">CATEGORIES</a>
        &#160;&#160;-&#160;&#160; <a href="/history">HISTORY</a>
        <hr width="500" />
        <br />
        <A id="countdown" style="display: none">
          <B style="font-size: 30px">Oscars Countdown</B>
          <br />
          <i id="dst">Includes daylight saving time change<br /></i>
          <br />
          <table style="table-layout: fixed; background-color: white">
            <tr id="countdown_row" />
          </table>
          <br />
          <br />
        </A>
      </center>
    </header>
  </xsl:template>
  <xsl:template name="footer">
    <footer>
      <center>
        <br />
        <font color="gray">
          <i>Contest by Scott Takeda | Website by Scott McDonald</i>
        </font>
      </center>
    </footer>
  </xsl:template>
  <xsl:template match="/definitions/column" mode="tieBreaker">
    <xsl:variable name="tieSymbols" select="'➀➁➂➃➄➅➆➇➈➉'" />
    <xsl:choose>
      <xsl:when test="string-length(substring($tieSymbols, @tieBreaker, 1))">
        <xsl:value-of select="substring($tieSymbols, @tieBreaker, 1)" />
      </xsl:when>
      <xsl:when test="@tieBreaker">
        <xsl:value-of select="concat('(', @tieBreaker, ')')" />
      </xsl:when>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="/results/awards/category" mode="attribute">
    <xsl:param name="nominee" />
    <xsl:attribute name="class">
      <xsl:choose>
        <xsl:when test="nominee/@name = $nominee">
          correct
        </xsl:when>
        <xsl:when test="nominee">
          incorrect
        </xsl:when>
        <xsl:otherwise>
          unannounced
        </xsl:otherwise>
      </xsl:choose>
    </xsl:attribute>
  </xsl:template>
  <xsl:template match="nominee" mode="poster">
    <xsl:param name="category" />
    <xsl:param name="width" />
    <xsl:variable name="name" select="@name" />
    <img alt="{$name}" width="{$width}"
      src="{$definitions/column[@name = $category]/nominee[@name = $name]/@img}">
      <xsl:attribute name="title">
        <xsl:call-template name="getOrDefault">
          <xsl:with-param name="value"
            select="$mappings/column[@name = $category]/nominee[@name = $name][last()]/@ballot" />
          <xsl:with-param name="default" select="$name" />
        </xsl:call-template>
      </xsl:attribute>
    </img>
  </xsl:template>
  <xsl:template match="player" mode="playerName">
    <xsl:value-of
      select="concat(@lastName,
          substring(', ', 1, 2 * number(string-length(@firstName) and string-length(@lastName))),
          @firstName)" />
  </xsl:template>
  <xsl:template match="/ballots/player" mode="playerURL">
    <xsl:value-of select="concat($rootDir, 'players/', @id, '.xml')" />
  </xsl:template>
  <xsl:template name="getOrDefault">
    <xsl:param name="value" />
    <xsl:param name="default" />
    <xsl:value-of select="$value" />
    <xsl:if test="not($value)">
      <xsl:value-of select="$default" />
    </xsl:if>
  </xsl:template>
</xsl:stylesheet>