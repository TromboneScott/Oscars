<?xml version="1.0" encoding="utf-8"?>
<!-- OSCARS website created by Scott McDonald -->
<!--
  JavaScript for the rankings table (see ranking-table.xsl, which calls these
  templates in the order listed here).

    ranking-player-script   Constants and the Player class (score, time, who beats whom).
    ranking-data-script     Creates one Player for every ballot. On a player page it also
                            finds the player being viewed (inPlayer).
    ranking-table-script    Connects a SortableTable to the HTML table, including the guess
                            columns and the check box that shows them.
    ranking-update-script   Works out each player's rank, BPR (best possible rank) and WPR
                            (worst possible rank), then re-sorts the table. While the show
                            is on it repeats every half second as the clock advances.
      running-time-script       (part of ranking-update-script) the running time heading
      player-page-update-script (part of ranking-update-script) the player page's rank text

  Parameter inPlayer: the player being viewed, if any. See ranking-table.xsl.
  Note: inside JavaScript, write && as &amp;&amp; and < as &lt; because this is XML.
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:template name="ranking-player-script">
    const sortColumns = {
      link: nameSort,
      bpr: ['bpr', 'rank'],
      wpr: ['wpr', 'rank'],
      timeText: ['time']
    };

    const decidedColors = {
        "-": "white",
        "W": "limegreen",
        "L": "red",
        "T": "tan"
    };

    const ended = <xsl:value-of select="$ended"/>;
    let elapsed = -1;

    // The text with any special HTML characters changed so it can be shown as it is
    function escapeHtml(text) {
      const element = document.createElement("div");
      element.textContent = text;
      return element.innerHTML;
    }

    class Player {
      constructor(id, firstName, lastName, link, guesses, timeText) {
        this.id = id;
        this.firstName = firstName;
        this.lastName = lastName;
        this.link = link;
        this.guesses = guesses;
        // The guess in each category, for the columns of the table: guess0, guess1, ...
        guesses.forEach((guess, index) => this["guess" + index] = escapeHtml(guess));
        this.score = categories.filter((category, index) => category.correct(guesses[index]))
            .reduce((total, category) => total + category.value, 0);
        this.scoreText = formatScore(this.score);
        this.time = timeText.split(':').reduce((total, value) => total * 60 + +value, 0);
        this.timeText = timeText;
      }

      timeColor() {
        return this.time > elapsed ? ended ? "red" : "silver" : "limegreen";
      }

      // Silver until the winner is announced, then green if this player guessed right, else red
      guessColor(categoryIndex) {
        const category = categories[categoryIndex];
        return !category.isAnnounced ? "silver" :
            category.correct(this.guesses[categoryIndex]) ? "limegreen" : "red";
      }

      lostTo(opponent) {
        const possibleScore = this.score + this.possiblePoints(opponent);
        return possibleScore &lt; opponent.score || possibleScore === opponent.score &amp;&amp;
            opponent.time &lt;= elapsed &amp;&amp;
                (this.time &lt; opponent.time || ended &amp;&amp; this.time > elapsed);
      }

      possiblePoints(opponent) {
        return this.disagreementCategories(opponent).reduce((total, category) =>
            total + category.value, 0);
      }

      disagreementCategories(opponent) {
        return categories.filter((category, index) => !category.isAnnounced &amp;&amp;
            this.guesses[index] !== opponent.guesses[index]);
      }
    }
  </xsl:template>

  <xsl:template name="ranking-data-script">
    <xsl:param name="inPlayer" />
    // Load the players from XML files
    let guesses;
    <xsl:for-each select="$ballots/player">
      <xsl:variable name="player" select="." />
      guesses = [];
      <xsl:for-each select="$results/awards/category">
        guesses.push(<xsl:call-template name="js-string">
          <xsl:with-param name="text"
              select="$player/category[@name = current()/@name]/@nominee" />
        </xsl:call-template>);
      </xsl:for-each>
      players.push(new Player(
        <xsl:value-of select="@id" />,
        <xsl:call-template name="js-string">
          <xsl:with-param name="text" select="@firstName" />
        </xsl:call-template>,
        <xsl:call-template name="js-string">
          <xsl:with-param name="text" select="@lastName" />
        </xsl:call-template>,
        "&lt;a href='" + "<xsl:apply-templates select="." mode="playerURL"/>" + "'>" +
            <xsl:call-template name="js-string">
              <xsl:with-param name="text">
                <xsl:apply-templates select="." mode="playerName" />
              </xsl:with-param>
            </xsl:call-template>
            + "&lt;/a>",
        guesses,
        "<xsl:value-of select="@time" />"
      ));
    </xsl:for-each>

    <xsl:if test="$inPlayer">
      // Find the instance for this player
      const inPlayer =
          players.find(player => player.id === <xsl:value-of select="$inPlayer/@id" />);
      document.getElementById("totalTime_guess").textContent = inPlayer.timeText;
      updateGuesses();
    </xsl:if>
  </xsl:template>

  <xsl:template name="ranking-table-script">
    // The columns with each player's guess in each category
    const guessFields = categories.map((category, index) => "guess" + index);

    const table = new SortableTable(
        ["link", "rank", ...(ended ? [] : ["bpr", "wpr"]), "scoreText", ...guessFields,
            "timeText"],
        1,
        sort => sortColumns[sort] || ['rank'],
        (player, field) =>
            field === "link" ? typeof inPlayer === 'undefined' ? "white" :
                decidedColors[inPlayer.decided[player.id]] || "silver" :
            field === "timeText" ? player.timeColor() :
            guessFields.includes(field) ? player.guessColor(guessFields.indexOf(field)) :
            (field === "bpr" || field === "wpr") &amp;&amp; player.bpr === player.wpr ?
                "silver" : "transparent"
    );

    // Show or hide the guess columns when the check box changes (it is unchecked by default,
    // but keeps its setting when the page reloads because the results changed)
    const showGuesses = document.getElementById("showGuesses");
    function updateGuessColumns() {
      document.querySelectorAll(".guess").forEach(element =>
          element.classList.toggle("hidden", !showGuesses.checked));
    }
    showGuesses.checked = storage.get(showGuesses.dataset.storageKey) === "true";
    storage.remove(showGuesses.dataset.storageKey);
    showGuesses.addEventListener("change", updateGuessColumns);
    updateGuessColumns();
  </xsl:template>

  <xsl:template name="ranking-update-script">
    <xsl:param name="inPlayer" />
    // Calculate and popluate values for player grid
    readStart(function(start) {
      // Calculated the decided matrix
      elapsed = Math.max(Math.floor((Date.now() - start) / 1000), 0);
      for (const player of players)
        player.decided = players.map(opponent =>
            player === opponent ? "-" :
            opponent.lostTo(player) ? "W" :
            player.lostTo(opponent) ? "L" :
            player.disagreementCategories(opponent).length === 0 &amp;&amp;
                (ended || opponent.time === player.time) ? "T" :
            Math.abs(player.score - opponent.score) === player.possiblePoints(opponent) ? "X" :
            "?");
      elapsed = -1;

      let next = 0;
      function update() {
        const tempElapsed = Math.max(Math.floor((Date.now() - start) / 1000), 0);
        if (tempElapsed > elapsed) {
          elapsed = tempElapsed;

          <xsl:if test="$results/awards/@START">
            <xsl:call-template name="running-time-script">
              <xsl:with-param name="inPlayer" select="$inPlayer" />
            </xsl:call-template>
          </xsl:if>

          // Process when next player's time is reached
          if (elapsed >= next) {
            next = Math.min(...players.map(player => player.time).filter(time => time > elapsed));

            // Recalculate rank, bpr and wpr
            for (const player of players) {
              for (const opponent of players.filter(opponent =>
                  player.decided[opponent.id] === 'X' &amp;&amp;
                  elapsed >= player.time &amp;&amp;
                  elapsed >= opponent.time &amp;&amp;
                  player.time !== opponent.time))
                player.decided[opponent.id] =
                    player.time > opponent.time &amp;&amp; player.score >= opponent.score ? 'W' :
                    opponent.time > player.time &amp;&amp; opponent.score >= player.score ? 'L' :
                    '?';
              const undecided = players.filter(opponent => player.decided[opponent.id] === 'X');
              const timeWillTell = undecided.filter(opponent => player.score >= opponent.score);

              player.rank = players.filter(opponent => opponent.score > player.score ||
                  opponent.score === player.score &amp;&amp;
                  elapsed >= opponent.time  &amp;&amp;
                  (player.time > elapsed || opponent.time > player.time)).length + 1;
              player.bpr = player.decided.filter(decision => decision === 'L').length + 1;
              player.wpr = player.bpr +
                  players.filter(opponent => player.decided[opponent.id] === '?').length +
                  undecided.filter(opponent => opponent.score > player.score).length +
                  Math.max(timeWillTell.filter(opponent => player.time > opponent.time).length,
                           timeWillTell.filter(opponent => opponent.time > player.time).length);
            }

            // Sort and update the table
            table.sort();

            // Update the player page
            <xsl:if test="$inPlayer">
              <xsl:call-template name="player-page-update-script" />
            </xsl:if>
          }
        }
      }
      update();
      // The table is filled in now, which changes the size of the page
      restoreScroll();
      <xsl:if test="$results/awards/@START and not($ended)">
        setInterval(update, 500);
      </xsl:if>
    });
  </xsl:template>

  <!-- Updates the running time in the "Time" heading (and on a player page, the Actual column) -->
  <xsl:template name="running-time-script">
    <xsl:param name="inPlayer" />
    // Update the running time
    const timeString = [elapsed / 60 / 60, elapsed / 60 % 60, elapsed % 60].map(
        (value, index) => String(Math.trunc(value)).padStart(index > 0 ? 2 : 1, '0'))
        .join(':');
    const timeTextHeader = document.getElementById("timeText_header");
    timeTextHeader.querySelector("u").textContent = timeString;
    timeTextHeader.style.backgroundColor =
        elapsed >= next &amp;&amp; next > 0 ? "limegreen" : "white";
    <xsl:if test="$inPlayer">
      document.getElementById("totalTime_actual").textContent = timeString;
    </xsl:if>
  </xsl:template>

  <!-- Player page only: the rank text and colors for thermometer , the legend and the time -->
  <xsl:template name="player-page-update-script">
    document.getElementById('player_rank').textContent = inPlayer.rank;

    // Thermometer: red mercury up to the player's rank (rank 1 is the top of the tube and last
    // place is the bottom of the tube, where the red bulb is), silver above it, and dotted lines
    // at the best (green) and worst (red) possible ranks unless they are the same.
    // The positions are given as a fraction of the thermometer's height in CSS (not in pixels),
    // so they are right even if this runs before the page's style sheet has loaded.
    // The bulb takes the bottom 32px and rank 1 is at the top of the tube, 2px down.
    const fraction = rank => players.length > 1 ? (rank - 1) / (players.length - 1) : 0;
    // The thermometer's tip. The dotted lines have their own tips, which show over this one.
    document.getElementById('thermometer').title = `Rank: ${inPlayer.rank}`;
    const mercury = `calc(${fraction(inPlayer.rank)} * (100% - 14px))`;
    document.getElementById('thermo_tube').style.background =
        `linear-gradient(to bottom, silver ${mercury}, red ${mercury})`;
    for (const [id, label, rank] of [['thermo_best', 'Best', inPlayer.bpr],
                                     ['thermo_worst', 'Worst', inPlayer.wpr]]) {
      const line = document.getElementById(id);
      line.style.display = inPlayer.bpr === inPlayer.wpr ? 'none' : 'block';
      line.style.top = `calc(${fraction(rank)} * (100% - 32px) + 1px)`;
      line.title = `${label} Possible Rank: ${rank}`;
    }

    // The best possible rank is green and the worst possible rank is red, like the thermometer's
    // dotted lines
    if (!ended)
      document.getElementById('possible_rank').innerHTML =
          inPlayer.wpr === inPlayer.bpr ? 'Rank is Final' :
              `Possible Final Rank: &lt;span style="color: green">${inPlayer.bpr}&lt;/span> to ` +
              `&lt;span style="color: red">${inPlayer.wpr}&lt;/span>`;
    document.querySelectorAll('.decision').forEach(element => element.classList
        .toggle('visible', inPlayer.decided.includes(element.dataset.decision)));
    document.querySelectorAll('[id^="totalTime_"]')
        .forEach(element => element.style.backgroundColor = inPlayer.timeColor());

    const opponent = players.find(player => player.id === parseInt(
        document.querySelector('[data-storage-key="selectedOpponent"]').value));
    if (opponent)
      document.getElementById('opponentTime').style.backgroundColor =
          opponent.timeColor();
  </xsl:template>
</xsl:stylesheet>