package oscars;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.util.Locale;
import java.util.stream.Stream;

import org.jdom2.Element;
import org.jdom2.JDOMException;

import com.google.common.collect.ImmutableList;
import com.opencsv.exceptions.CsvException;

import oscars.ballot.Ballots;
import oscars.ballot.Column;
import oscars.ballot.MappedBallots;
import oscars.ballot.Player;
import oscars.file.Directory;
import oscars.file.XMLFile;

/**
 * Create and update the Oscars website with the winners that are entered by the user. The players'
 * guesses are downloaded from the survey in comma-delimited format. The columns are defined in an
 * XML file that defines each category and its nominees. The order of the categories on the website
 * will be the same as the order on the ballot.
 * 
 * @author Scott McDonald
 * @version 7.1
 */
public class Oscars {
    /** The ballots submitted by the players */
    private static final XMLFile BALLOTS_FILE = new XMLFile(Directory.DATA, "ballots.xml");

    /**
     * Run the action given by the optional argument:
     * <ul>
     * <li>(none) - Prompt for the Oscars results, store them and create the output files</li>
     * <li>ballots - Continuously download the ballots, writing only the names and timestamps</li>
     * <li>emails - Output the emails</li>
     * </ul>
     */
    public static void main(String[] inArgs) throws Exception {
        if (inArgs.length == 0)
            updateResults();
        else if ("ballots".equalsIgnoreCase(inArgs[0]))
            writeNewBallots();
        else if ("emails".equalsIgnoreCase(inArgs[0]))
            Ballots.outputEmails();
        else
            throw new IllegalArgumentException("Unknown action: " + inArgs[0]);
    }

    /** Prompt for Oscars results, store them and create output files */
    private static void updateResults() throws CsvException, IOException, JDOMException {
        MappedBallots ballots = new MappedBallots();
        ImmutableList<Player> players = ballots.players();
        CategoryChart categoryChart = new CategoryChart(players);
        Results results = new Results(ballots.nomineeMap(), categoryChart);
        writeStaticFiles(players, results, categoryChart);
        results.updateUntilExit();
    }

    private static void writeStaticFiles(ImmutableList<Player> inPlayers, Results inResults,
            CategoryChart inCategoryChart) throws IOException {
        BALLOTS_FILE.write(inPlayers.stream().map(Player::toBallotElement)
                .reduce(new Element("ballots"), Element::addContent));

        for (Player player : inPlayers)
            new XMLFile(Directory.PLAYERS, player.id() + ".xml").write(player.toElement(),
                    "../xsl/player/page.xsl");

        for (Column category : Column.CATEGORIES) {
            inCategoryChart.write(category, inResults.winners(category));
            new XMLFile(Directory.CATEGORIES, category.name() + ".xml").write(category.toElement(),
                    "../xsl/category/page.xsl");
        }
    }

    private static void writeNewBallots() throws IOException, CsvException, InterruptedException {
        for (File file : Stream.concat(
                Directory.CATEGORIES.files().stream()
                        .filter(file -> file.getName().toLowerCase(Locale.ROOT).endsWith(".png")),
                Stream.of(BALLOTS_FILE)).collect(ImmutableList.toImmutableList()))
            if (Files.deleteIfExists(file.toPath()))
                System.out.println("Deleted: " + file);
        Ballots.writeNewBallots();
    }
}