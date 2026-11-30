<?xml version="1.0" encoding="utf-8"?>
<!-- OSCARS website created by Scott McDonald -->
<!--
  JavaScript for the guesses table on the player page (see player-detail.xsl).

  updateGuesses() fills in the opponent column, colors the cells and adds up the scores
  whenever the "Compare to Opponent" / "Using Results" drop downs change. It is first called
  from the rankings script (player-ranking-script.xsl) once all of the players are loaded.
  Note: inside JavaScript, write && as &amp;&amp; and < as &lt; because this is XML.
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:template name="player-guesses-script">
    const opponentSelect =
        document.querySelector('[data-storage-key="selectedOpponent"]');
    const resultsSelect =
        document.querySelector('[data-storage-key="selectedResults"]');
    const guessCells = document.querySelectorAll(".guessColumn");
    const playerScore = document.getElementById('playerScore');
    const opponentHeader = document.getElementById('opponentHeader');
    const opponentCells = document.querySelectorAll(".opponentColumn");
    const opponentScore = document.getElementById('opponentScore');
    const opponentTime = document.getElementById('opponentTime');
    const actualCells = document.querySelectorAll(".actualColumn");
    function updateGuesses() {
      const opponentId = parseInt(opponentSelect.value);
      const opponent = players.find(player => player.id === opponentId);
      let playerPossibleScore = inPlayer.score;
      let opponentPossibleScore = opponent ? opponent.score : 0;

      [opponentHeader, ...opponentCells, opponentScore, opponentTime].forEach(cell =>
          cell.classList.toggle("hidden", !opponent));
      if (opponent) {
        opponentHeader.innerHTML = opponent.link;
        opponent.guesses.forEach((guess, category) => {
            opponentCells[category].textContent = guess;
            opponentCells[category].style.backgroundColor =
                categories[category].isAnnounced ?
                categories[category].correct(guess) ? 'limegreen' : 'red' : 'silver';
        });
        opponentTime.textContent = opponent.timeText;
        opponentTime.style.backgroundColor = opponent.timeColor();
      }

      if (resultsSelect)
        categories.forEach((category, index) => {
          if (!category.isAnnounced) {
            guessCells[index].style.backgroundColor =
                resultsSelect.value === "current" ? 'silver' :
                resultsSelect.value === "best" || opponent &amp;&amp;
                    opponent.guesses[index] === inPlayer.guesses[index] ?
                        'limegreen' : 'red';
            opponentCells[index].style.backgroundColor =
                resultsSelect.value === "current" ? 'silver' :
                resultsSelect.value === "worst" || opponent &amp;&amp;
                    opponent.guesses[index] === inPlayer.guesses[index] ?
                        'limegreen' : 'red';
            actualCells[index].innerHTML = "&lt;i>" + (
                resultsSelect.value === "best" ? inPlayer.guesses[index] :
                resultsSelect.value === "worst" &amp;&amp; opponent ?
                    opponent.guesses[index] : ""
              ) + "&lt;/i>";

            if (resultsSelect.value === "best" || opponent &amp;&amp;
                resultsSelect.value === "worst" &amp;&amp;
                opponent.guesses[index] === inPlayer.guesses[index])
              playerPossibleScore += category.value;
            if (resultsSelect.value === "worst" || opponent &amp;&amp;
                resultsSelect.value === "best" &amp;&amp;
                opponent.guesses[index] === inPlayer.guesses[index])
              opponentPossibleScore += category.value;
          }
        });

      playerScore.textContent = formatScore(playerPossibleScore);
      opponentScore.textContent = formatScore(opponentPossibleScore);
    }

    document.getElementById('actualScore').textContent = formatScore(categories
        .filter(category => category.isAnnounced)
        .reduce((total, category) => total + category.value, 0));
    document.querySelectorAll('select[data-storage-key]').forEach(select => {
      select.value = sessionStorage.getItem(select.dataset.storageKey) ??
          select.options[0].value;
      sessionStorage.removeItem(select.dataset.storageKey);
      select.addEventListener("change", updateGuesses);
    });
  </xsl:template>
</xsl:stylesheet>