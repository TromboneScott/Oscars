package oscars;

import java.io.IOException;

import org.jdom2.Element;

import com.google.common.collect.ImmutableList;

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
    /** Prompt for Oscars results, store them and create output files */
    public static void main(String[] inArgs) throws Exception {
        System.out.println("Downloading ballots...");
        MappedBallots ballots = new MappedBallots();
        ImmutableList<Player> players = ballots.players();
        CategoryChart categoryChart = new CategoryChart(players);
        Results results = new Results(ballots.nomineeMap(), categoryChart);
        writeStaticFiles(players, results, categoryChart);

        do {
            Results.write(results.toElement());
            System.out.println();
        } while (results.prompt());
    }

    private static void writeStaticFiles(ImmutableList<Player> inPlayers, Results inResults,
            CategoryChart inCategoryChart) throws IOException {
        new XMLFile(Directory.DATA, "ballots.xml").write(inPlayers.stream()
                .map(Player::toBallotElement).reduce(new Element("ballots"), Element::addContent));

        for (Player player : inPlayers)
            new XMLFile(Directory.PLAYERS, player.id() + ".xml").write(player.toElement(),
                    "../xsl/player/page.xsl");

        for (Column category : Column.CATEGORIES) {
            inCategoryChart.write(category, inResults.winners(category));
            new XMLFile(Directory.CATEGORIES, category.name() + ".xml").write(category.toElement(),
                    "../xsl/category/page.xsl");
        }
    }
}