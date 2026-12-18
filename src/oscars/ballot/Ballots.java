package oscars.ballot;

import java.io.File;
import java.io.IOException;
import java.io.InputStreamReader;
import java.net.URL;
import java.net.URLConnection;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.Comparator;
import java.util.Objects;
import java.util.concurrent.TimeUnit;
import java.util.function.BinaryOperator;
import java.util.stream.Stream;

import org.jdom2.Element;

import com.google.common.collect.ImmutableCollection;
import com.google.common.collect.ImmutableList;
import com.google.common.collect.ImmutableMap;
import com.opencsv.CSVReader;
import com.opencsv.exceptions.CsvException;

import oscars.file.XMLFile;

/** The data from the ballot survey - Immutable */
class Ballots {
    private static final URL RESPONSES_URL = responsesUrl("ResponsesURL.txt");

    private static final long SLEEP_MILLIS = TimeUnit.SECONDS.toMillis(10);

    private final ImmutableList<String> headers;

    private final ImmutableCollection<Ballot> all;

    private final ImmutableCollection<Ballot> latest;

    /** Output either the name and timestamp or the email for each Ballot */
    public static void main(String[] inArgs) throws Exception {
        if (inArgs.length == 0)
            writeNewBallots();
        else if ("emails".equalsIgnoreCase(inArgs[0]))
            new Ballots().all.stream().filter(ballot -> !ballot.answer(Column.EMAIL).isEmpty())
                    .forEach(ballot -> System.out.println(ballot.answer(Column.LAST_NAME) + ", "
                            + ballot.answer(Column.FIRST_NAME) + " = "
                            + ballot.answer(Column.EMAIL)));
        else
            throw new IllegalArgumentException("Unknown action: " + inArgs[0]);
    }

    /** Get the URL for the ballot responses */
    private static URL responsesUrl(String urlFile) {
        System.out.println("Downloading ballots with URL from file: " + urlFile);
        try (Stream<String> lines = Files.lines(Paths
                .get(Objects.requireNonNull(Ballots.class.getClassLoader().getResource(urlFile),
                        "File not found: " + urlFile).toURI()))) {
            return new URL(lines.findFirst()
                    .orElseThrow(() -> new IOException("File is empty: " + urlFile)));
        } catch (Exception e) {
            throw new RuntimeException("Unable to read URL from file: " + urlFile, e);
        }
    }

    /** Download the ballots */
    Ballots() throws IOException, CsvException {
        URLConnection connection = RESPONSES_URL.openConnection();
        connection.setUseCaches(false);
        try (CSVReader reader = new CSVReader(
                new InputStreamReader(connection.getInputStream(), StandardCharsets.UTF_8))) {
            headers = ImmutableList.copyOf(reader.readNext());
            if (headers.size() != Column.ALL.size())
                throw new CsvException("Number of columns on ballots: " + headers.size()
                        + " does not match number of defined columns: " + Column.ALL.size());
            all = reader
                    .readAll().stream().map(
                            Ballot::new)
                    .sorted(Comparator
                            .comparing((Ballot ballot) -> ballot.answer(Column.LAST_NAME),
                                    String.CASE_INSENSITIVE_ORDER)
                            .thenComparing(ballot -> ballot.answer(Column.FIRST_NAME),
                                    String.CASE_INSENSITIVE_ORDER)
                            .thenComparing(Ballot::timestamp))
                    .collect(ImmutableList.toImmutableList());
            latest = all.stream()
                    .collect(ImmutableMap.toImmutableMap(
                            ballot -> ImmutableList.of(ballot.answer(Column.FIRST_NAME),
                                    ballot.answer(Column.LAST_NAME)),
                            ballot -> ballot,
                            BinaryOperator.maxBy(Comparator.comparing(Ballot::timestamp))))
                    .values();
        }
    }

    /** The column headers of the survey */
    final ImmutableList<String> headers() {
        return headers;
    }

    /** The latest ballot for each Player */
    final ImmutableCollection<Ballot> latest() {
        return latest;
    }

    private static void deleteGuesses() throws IOException {
        for (File file : Stream.concat(Stream.<File>of(XMLFile.BALLOTS_FILE),
                Column.CATEGORIES.stream().map(Column::chartFile))
                .collect(ImmutableList.toImmutableList()))
            if (Files.deleteIfExists(file.toPath()))
                System.out.println("Deleted: " + file);
    }

    private static void writeNewBallots()
            throws CsvException, IOException, InterruptedException {
        deleteGuesses();
        for (LocalDateTime lastTimestamp = null;; Thread.sleep(SLEEP_MILLIS))
            try {
                ImmutableCollection<Ballot> ballots = new Ballots().latest;
                LocalDateTime maxTimestamp = ballots.stream().map(Ballot::timestamp)
                        .max(LocalDateTime::compareTo).orElse(LocalDateTime.MIN);
                if (lastTimestamp == null || lastTimestamp.isBefore(maxTimestamp)) {
                    XMLFile.RESULTS_FILE.write(new Element("results")
                            .addContent(ballots.stream().map(Ballot::toElement)
                                    .reduce(new Element("ballots"), Element::addContent)));
                    System.out.println(LocalDateTime.now() + " - Downloaded: " + ballots.size()
                            + " ballots - After: "
                            + Duration.between(maxTimestamp, LocalDateTime.now()).toString()
                                    .substring(2));
                    lastTimestamp = maxTimestamp;
                }
            } catch (IOException e) {
                System.err.println(LocalDateTime.now() + " - Error downloading ballots: " + e);
            }
    }
}