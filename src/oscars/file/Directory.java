package oscars.file;

import java.io.File;
import java.util.Locale;

/** Define the directories to be used - Immutable (though the file system itself can change) */
public enum Directory {
    CATEGORIES,
    DATA,
    PLAYERS;

    private final String path = name().toLowerCase(Locale.ROOT);

    /** Get the File with the given name in this directory */
    public File file(String inFilename) {
        return new File(path, inFilename);
    }
}