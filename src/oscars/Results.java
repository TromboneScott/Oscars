package oscars;

import java.io.IOException;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.time.format.DateTimeParseException;
import java.util.Map;
import java.util.Objects;
import java.util.Optional;
import java.util.stream.Collectors;
import java.util.stream.IntStream;
import java.util.stream.Stream;

import org.apache.commons.lang3.ObjectUtils;
import org.jdom2.Attribute;
import org.jdom2.Element;
import org.jdom2.JDOMException;

import com.google.common.base.Splitter;
import com.google.common.collect.ImmutableList;
import com.google.common.collect.ImmutableMap;
import com.google.common.collect.ImmutableSet;

import oscars.ballot.Column;
import oscars.console.Console;
import oscars.console.Font;
import oscars.file.XMLFile;

/** The current results of the Oscars contest */
public class Results {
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
        nomineeMap = Objects.requireNonNull(inNomineeMap);
        categoryChart = Objects.requireNonNull(inCategoryChart);
        Element awardsDOM = Optional.ofNullable(
                XMLFile.RESULTS_FILE.exists() ? XMLFile.RESULTS_FILE.read().getChild("awards")
                        : null)
                .orElseGet(() -> new Element("EMPTY"));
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
            XMLFile.RESULTS_FILE.write(new Element("results").addContent(Column.CATEGORIES.stream()
                    .map(category -> winners(category).stream()
                            .map(winner -> new Element("nominee").setAttribute("name", winner))
                            .reduce(category.toElement(), Element::addContent))
                    .reduce(new Element("awards"), Element::addContent)
                    .setAttributes(Stream.of(ShowTimeType.values()).filter(showTimes::containsKey)
                            .map(type -> new Attribute(type.name(), showTimes.get(type).toString()))
                            .collect(ImmutableList.toImmutableList()))));
    }

    /** Prompt for results and return whether or not the user wants to continue entering results */
    private boolean prompt() throws IOException {
        Console.outputTitle("RESULTS");
        for (int line = 0; line < Column.CATEGORIES.size() + ShowTimeType.values().length; line++)
            Console.outputMenuItem(line, line < Column.CATEGORIES.size()
                    ? Column.CATEGORIES.get(line).name() + toAnswer(Column.CATEGORIES.get(line))
                    : toName(ShowTimeType.values()[line - Column.CATEGORIES.size()])
                            + toAnswer(ShowTimeType.values()[line - Column.CATEGORIES.size()]));

        String input = Console.prompt("Enter number (0 to exit): ");
        if ("0".equals(input))
            return false;
        if (!input.trim().isEmpty())
            try {
                int entry = Integer.parseInt(input) - 1;
                if (entry < Column.CATEGORIES.size())
                    promptWinner(Column.CATEGORIES.get(entry));
                else
                    promptTime(ShowTimeType.values()[entry - Column.CATEGORIES.size()]);
            } catch (NumberFormatException | IndexOutOfBoundsException e) {
                Console.outputInvalidInput(input);
            }
        return true;
    }

    private static String toName(ShowTimeType inShowTimeType) {
        return "Show Time " + inShowTimeType;
    }

    private String toAnswer(Column inCategory) {
        return toAnswer(String.join(Font.WHITE.apply(" AND "), winners(inCategory)));
    }

    private String toAnswer(ShowTimeType inShowTimeType) {
        return toAnswer(ObjectUtils.toString(showTimes.get(inShowTimeType), () -> ""));
    }

    private static String toAnswer(String inAnswer) {
        return inAnswer.isEmpty() ? "" : " = " + Font.GREEN.apply(inAnswer);
    }

    private void promptWinner(Column inCategory) throws IOException {
        Console.outputTitle(inCategory.name(), toAnswer(inCategory));

        IntStream.range(0, inCategory.nominees().size()).forEach(x -> Console.outputMenuItem(x,
                nomineeMap.get(inCategory).get(inCategory.nominees().get(x))));
        System.out.println(Font.CYAN.apply("Put a comma between multiple winners"));
        String input = Console.prompt("Enter number(s) (leave blank to remove): ");
        try {
            winners.put(inCategory, Splitter.on(',').trimResults().omitEmptyStrings()
                    .splitToStream(input).mapToInt(entry -> Integer.parseInt(entry) - 1).sorted()
                    .mapToObj(inCategory.nominees()::get).collect(ImmutableSet.toImmutableSet()));
            categoryChart.write(inCategory, winners(inCategory));
        } catch (NumberFormatException | IndexOutOfBoundsException e) {
            Console.outputInvalidInput(input);
        }
    }

    private void promptTime(ShowTimeType inShowTimeType) {
        Console.outputTitle(toName(inShowTimeType), toAnswer(inShowTimeType));
        System.out.println("Format: " + Font.CYAN.apply(LocalDateTime.now().toString()));
        String input = Console
                .prompt("Enter time (use * for system time or leave blank to remove):\n");
        if (input.isEmpty())
            showTimes.remove(inShowTimeType);
        else
            try {
                showTimes.put(inShowTimeType, "*".equals(input) ? ZonedDateTime.now()
                        : LocalDateTime.parse(input).atZone(ZoneId.systemDefault()));
            } catch (DateTimeParseException e) {
                Console.outputInvalidInput(input);
            }
    }

    ImmutableSet<String> winners(Column category) {
        return winners.get(category);
    }
}