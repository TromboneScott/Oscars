package oscars;

import java.io.IOException;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.time.format.DateTimeParseException;
import java.util.Map;
import java.util.Scanner;
import java.util.stream.Collectors;
import java.util.stream.IntStream;
import java.util.stream.Stream;

import org.apache.commons.lang3.ObjectUtils;
import org.jdom2.Attribute;
import org.jdom2.Content;
import org.jdom2.Element;
import org.jdom2.JDOMException;

import com.google.common.base.Splitter;
import com.google.common.collect.ImmutableList;
import com.google.common.collect.ImmutableMap;
import com.google.common.collect.ImmutableSet;

import oscars.ballot.Column;
import oscars.file.Directory;
import oscars.file.XMLFile;

/** The current results of the Oscars contest */
public class Results {
    /** Get user input from the system's standard input */
    public static final Scanner STDIN = new Scanner(System.in);

    private static final XMLFile RESULTS_FILE = new XMLFile(Directory.DATA, "results.xml");

    private static enum ShowTimeType {
        START,
        END;
    }

    private final ImmutableMap<Column, ImmutableMap<String, String>> nomineeMap;

    private final CategoryChart categoryChart;

    private final Map<Column, ImmutableSet<String>> winners = Column.CATEGORIES.stream()
            .collect(Collectors.toMap(column -> column, column -> ImmutableSet.of()));

    private final Map<ShowTimeType, ZonedDateTime> showTimes;

    /**
     * Read existing Results or create new Results including the given nominee descriptions, using
     * the given CategoryChart to redraw a category's chart when its winners change
     */
    Results(ImmutableMap<Column, ImmutableMap<String, String>> inNomineeMap,
            CategoryChart inCategoryChart) throws JDOMException, IOException {
        nomineeMap = inNomineeMap;
        categoryChart = inCategoryChart;
        Element awardsDOM = RESULTS_FILE.exists() ? RESULTS_FILE.read().getChild("awards")
                : new Element("EMPTY");
        awardsDOM.getChildren("category").forEach(
                categoryDOM -> winners.put(Column.of(categoryDOM.getAttributeValue("name")),
                        categoryDOM.getChildren("nominee").stream()
                                .map(nomineeDOM -> nomineeDOM.getAttributeValue("name"))
                                .collect(ImmutableSet.toImmutableSet())));
        showTimes = Stream.of(ShowTimeType.values())
                .filter(type -> awardsDOM.getAttribute(type.name()) != null)
                .collect(Collectors.toMap(type -> type,
                        type -> ZonedDateTime.parse(awardsDOM.getAttributeValue(type.name()))));
    }

    /** Write these results and prompt for updates until user enters 0 to exit */
    void updateUntilExit() throws IOException {
        for (boolean update = true; update; update = prompt())
            write(Column.CATEGORIES.stream()
                    .map(category -> winners(category).stream()
                            .map(winner -> new Element("nominee").setAttribute("name", winner))
                            .reduce(category.toElement(), Element::addContent))
                    .reduce(new Element("awards"), Element::addContent)
                    .setAttributes(Stream.of(ShowTimeType.values()).filter(showTimes::containsKey)
                            .map(type -> new Attribute(type.name(), showTimes.get(type).toString()))
                            .collect(ImmutableList.toImmutableList())));
    }

    /** Prompt for results and return whether or not the user wants to continue entering results */
    private boolean prompt() throws IOException {
        System.out.println(Font.title("RESULTS"));
        for (int line = 0; line < Column.CATEGORIES.size() + ShowTimeType.values().length; line++)
            System.out.println(Font.menuNumber(line) + (line < Column.CATEGORIES.size()
                    ? toHeader(Column.CATEGORIES.get(line), false)
                    : toHeader(ShowTimeType.values()[line - Column.CATEGORIES.size()], false)));

        System.out.print(Font.BROWN.apply("Enter number (0 to exit): "));
        String input = STDIN.nextLine();
        if ("0".equals(input))
            return false;
        try {
            int entry = Integer.parseInt(input) - 1;
            if (entry < Column.CATEGORIES.size())
                promptWinner(Column.CATEGORIES.get(entry));
            else
                promptTime(ShowTimeType.values()[entry - Column.CATEGORIES.size()]);
        } catch (NumberFormatException | IndexOutOfBoundsException e) {
            outputInvalidInput(input);
        }
        return true;
    }

    public static void outputInvalidInput(String inInput) {
        System.out.println(Font.YELLOW.apply("\nInvalid response: ") + Font.INVERSE.apply(inInput));
    }

    private String toHeader(Column inCategory, boolean inTitle) {
        return toHeader(inCategory.name(), inTitle,
                String.join(Font.WHITE.apply(" AND "), winners(inCategory)));
    }

    private String toHeader(ShowTimeType inShowTimeType, boolean inTitle) {
        return toHeader("Show Time " + inShowTimeType, inTitle,
                ObjectUtils.toString(showTimes.get(inShowTimeType), () -> ""));
    }

    private static String toHeader(String inHeader, boolean inTitle, String inAnswer) {
        return (inTitle ? Font.title(inHeader) : inHeader)
                + (inAnswer.isEmpty() ? "" : " = " + Font.GREEN.apply(inAnswer));
    }

    private void promptWinner(Column inCategory) throws IOException {
        System.out.println(toHeader(inCategory, true));

        IntStream.range(0, inCategory.nominees().size()).forEach(x -> System.out.println(
                Font.menuNumber(x) + nomineeMap.get(inCategory).get(inCategory.nominees().get(x))));
        System.out.println(Font.CYAN.apply("Put a comma between multiple winners"));
        System.out.print(Font.BROWN.apply("Enter number(s) (leave blank to remove): "));
        String input = STDIN.nextLine();
        try {
            winners.put(inCategory, Splitter.on(',').trimResults().omitEmptyStrings()
                    .splitToStream(input).mapToInt(entry -> Integer.parseInt(entry) - 1).sorted()
                    .mapToObj(inCategory.nominees()::get).collect(ImmutableSet.toImmutableSet()));
            categoryChart.write(inCategory, winners(inCategory));
        } catch (NumberFormatException | IndexOutOfBoundsException e) {
            outputInvalidInput(input);
        }
    }

    private void promptTime(ShowTimeType inShowTimeType) {
        System.out.println(toHeader(inShowTimeType, true));
        System.out.println("Format: " + Font.CYAN.apply(LocalDateTime.now() + "\n")
                + Font.BROWN.apply("Enter time (use * for system time or leave blank to remove):"));
        String input = STDIN.nextLine();
        if (input.isEmpty())
            showTimes.remove(inShowTimeType);
        else
            try {
                showTimes.put(inShowTimeType, "*".equals(input) ? ZonedDateTime.now()
                        : LocalDateTime.parse(input).atZone(ZoneId.systemDefault()));
            } catch (DateTimeParseException e) {
                outputInvalidInput(input);
            }
    }

    /** Write the given content to the results XML file */
    public static void write(Content inContent) throws IOException {
        RESULTS_FILE.write(new Element("results").addContent(inContent));
    }

    ImmutableSet<String> winners(Column category) {
        return winners.get(category);
    }
}