package oscars.file;

import java.io.File;
import java.io.IOException;
import java.io.Writer;
import java.nio.charset.StandardCharsets;
import java.util.Objects;

import org.jdom2.Comment;
import org.jdom2.Document;
import org.jdom2.Element;
import org.jdom2.JDOMException;
import org.jdom2.ProcessingInstruction;
import org.jdom2.input.SAXBuilder;
import org.jdom2.output.Format;
import org.jdom2.output.XMLOutputter;

import com.google.common.collect.ImmutableMap;
import com.google.common.io.Files;

/** An XML file - Immutable (though the file system itself can change) */
@SuppressWarnings("serial")
public final class XMLFile extends File {
    private static final XMLFile DEFINITIONS_FILE = new XMLFile(Directory.DATA, "definitions.xml");

    /** Create an XMLFile in the (required) directory for the given filename */
    public XMLFile(Directory inDirectory, String inFilename) {
        super(Objects.requireNonNull(inDirectory), inFilename);
    }

    /** Get the root element of this XML file */
    public Element read() throws JDOMException, IOException {
        return new SAXBuilder().build(this).getRootElement();
    }

    /** Write the given root element to this XML file linking to the optional XSL file */
    public void write(Element inRootElement, String inXslHref) throws IOException {
        Document document = new Document(inRootElement.clone());
        document.addContent(0, new Comment("OSCARS website created by Scott McDonald"));
        if (inXslHref != null) {
            document.addContent(0, new ProcessingInstruction("xml-stylesheet",
                    ImmutableMap.of("type", "text/xsl", "href", inXslHref)));
            document.getRootElement().addContent(0,
                    new Element("script", "http://www.w3.org/1999/xhtml").setAttribute("src",
                            "/js/xslt-polyfill.min.js"));
        }
        try (Writer writer = Files.newWriter(this, StandardCharsets.UTF_8)) {
            new XMLOutputter(Format.getPrettyFormat()).output(document, writer);
        }
    }

    /** Write the given root element to this XML file without linking to an XSL file */
    public void write(Element inRootElement) throws IOException {
        write(inRootElement, null);
    }

    /** Read the root element of the definitions file without any checked exceptions */
    public static Element readDefinitionsFile() {
        try {
            return DEFINITIONS_FILE.read();
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }
}