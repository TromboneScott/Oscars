package oscars.ballot;

import java.io.IOException;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Map.Entry;
import java.util.stream.Collectors;
import java.util.stream.IntStream;

import org.apache.commons.lang3.StringUtils;
import org.jdom2.Element;
import org.jdom2.JDOMException;

import com.google.common.collect.ImmutableList;
import com.google.common.collect.ImmutableMap;
import com.opencsv.exceptions.CsvException;

import oscars.console.Console;
import oscars.console.Font;
import oscars.file.Directory;
import oscars.file.XMLFile;

/** Ballots from the survey with answers mapped to the website values - Immutable */
public final class MappedBallots extends Ballots {
    private static final XMLFile MAPPINGS_FILE = new XMLFile(Directory.DATA, "mappings.xml");

    private final Map<Column, Map<String, String>> columnMaps = Column.ALL.stream()
            .collect(Collectors.toMap(column -> column, column -> new LinkedHashMap<>()));

    private final Map<String, String> matches = new HashMap<>();

    /** Download ballots, read any existing mappings, update them and write the new mappings */
    public MappedBallots() throws IOException, JDOMException, CsvException {
        super();
        readMappings();
        updateMappings();
        writeMappings();
    }

    /** The players with their answers mapped to the website values */
    public ImmutableList<Player> players() {
        return latest().stream()
                .map(ballot -> new Player(new Ballot(Column.ALL.stream()
                        .map(column -> columnMaps.get(column).getOrDefault(ballot.answer(column),
                                ballot.answer(column)))
                        .toArray(String[]::new))))
                .collect(ImmutableList.toImmutableList());
    }

    /** The survey descriptions of the nominees in each category */
    public ImmutableMap<Column, ImmutableMap<String, String>> nomineeMap() {
        return Column.CATEGORIES.stream().collect(ImmutableMap.toImmutableMap(category -> category,
                category -> columnMaps.get(category).entrySet().stream().collect(
                        ImmutableMap.toImmutableMap(Entry::getValue, Entry::getKey, (a, b) -> b))));
    }

    private void readMappings() throws JDOMException, IOException {
        if (MAPPINGS_FILE.exists())
            for (Element columnDOM : MAPPINGS_FILE.read().getChildren("column"))
                for (Element nomineeDOM : columnDOM.getChildren("nominee"))
                    columnMaps.get(Column.of(columnDOM.getAttributeValue("name"))).put(
                            nomineeDOM.getAttributeValue("ballot"),
                            nomineeDOM.getAttributeValue("name"));
    }

    private void updateMappings() {
        for (Column category : Column.CATEGORIES) {
            Map<String, String> columnMap = columnMaps.get(category);
            latest().stream().map(ballot -> ballot.answer(category))
                    .filter(guess -> !columnMap.containsKey(guess))
                    .forEach(guess -> columnMap.put(guess, mapping(category,
                            StringUtils.substringBeforeLast(guess, " - ").toUpperCase())));
            for (String nominee : category.nominees())
                if (!columnMap.containsValue(nominee)) {
                    Console.outputTitle("Nominee not chosen on any Ballots");
                    System.out.println("CATEGORY: " + category.name());
                    System.out.println("NOMINEE: " + nominee);
                    columnMap.put(Console.prompt("Enter Ballot Description: "), nominee);
                }
        }
    }

    private String mapping(Column inCategory, String inGuess) {
        String match = matches.get(inGuess);
        if (inCategory.nominees().contains(match))
            return match;
        if (match != null)
            System.out.println("\n\n"
                    + Font.YELLOW.apply(Font.UNDERLINE.apply("WARNING") + " - " + inCategory.name())
                    + "\nPrevious category mapped guess to different nominee\n"
                    + Font.CYAN.apply(inGuess + " -> " + match));

        ImmutableList<String> mappings = inCategory.nominees().stream()
                .filter(nominee -> inGuess.contains(nominee.toUpperCase()))
                .collect(ImmutableList.toImmutableList());
        String mapping = mappings.size() == 1 ? mappings.get(0)
                : prompt(inCategory, inGuess,
                        mappings.isEmpty() ? inCategory.nominees() : mappings);
        matches.put(inGuess, mapping);
        return mapping;
    }

    private static String prompt(Column inCategory, String inGuess,
            ImmutableList<String> inNominees) {
        Console.outputTitle(inCategory.name());
        for (int nomineeNum = 0; nomineeNum < inNominees.size(); nomineeNum++)
            Console.outputMenuItem(nomineeNum, inNominees.get(nomineeNum));
        String input = Console.prompt(inGuess + " = ");
        try {
            return inNominees.get(Integer.parseInt(input) - 1);
        } catch (NumberFormatException | IndexOutOfBoundsException e) {
            Console.outputInvalidInput(input);
            return prompt(inCategory, inGuess, inNominees);
        }
    }

    private void writeMappings() throws IOException {
        MAPPINGS_FILE.write(IntStream.range(0, Column.ALL.size()).mapToObj(column -> columnMaps
                .get(Column.ALL.get(column)).entrySet().stream()
                .map(map -> new Element("nominee").setAttribute("name", map.getValue())
                        .setAttribute("ballot", map.getKey()))
                .reduce(new Element("column").setAttribute("name", Column.ALL.get(column).name())
                        .setAttribute("ballot", headers().get(column)), Element::addContent))
                .reduce(new Element("mappings"), Element::addContent));
    }
}