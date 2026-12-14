package oscars.file;

import java.io.IOException;

import org.jdom2.Content;
import org.jdom2.Element;
import org.jdom2.JDOMException;

/** The results file read by the website: the ballots while they're collected, then the awards */
public final class ResultsFile {
    private static final XMLFile FILE = new XMLFile(Directory.DATA, "results.xml");

    private ResultsFile() {
    }

    /** Read the awards from the results file, or an empty awards element if there aren't any */
    public static Element readAwards() throws JDOMException, IOException {
        Element awards = FILE.exists() ? FILE.read().getChild("awards") : null;
        return awards == null ? new Element("awards") : awards;
    }

    /** Write the given content as the only content of the results file */
    public static void write(Content inContent) throws IOException {
        FILE.write(new Element("results").addContent(inContent));
    }
}