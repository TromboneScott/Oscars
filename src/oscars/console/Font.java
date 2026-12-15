package oscars.console;

import java.util.regex.Pattern;

/** Apply ANSI escape codes for text colors and graphics modes - Immutable */
public enum Font {
    BOLD("1"),
    UNDERLINE("4"),
    INVERSE("7"),
    GREEN("32"),
    BROWN("33"),
    CYAN("36"),
    WHITE("37"),
    YELLOW("38;5;226");

    private static final String RESET = "\033[m";

    private final String tag;

    private Font(String inCode) {
        tag = new StringBuilder(RESET).insert(RESET.length() - 1, inCode).toString();
    }

    /** Apply this Font to the given text */
    public String apply(String inText) {
        return tag + inText.replaceAll(Pattern.quote(RESET), RESET + tag) + RESET;
    }
}