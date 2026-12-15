package oscars.console;

import java.util.Scanner;

/** Use the console to display output to the user and read input from the user - Immutable */
public final class Console {
    private static final Scanner STDIN = new Scanner(System.in);

    private Console() {
    }

    /** Output the given prompt in BROWN and return the line the user enters */
    public static String prompt(String inPrompt) {
        System.out.print(Font.BROWN.apply(inPrompt));
        return STDIN.nextLine();
    }

    /** Output a newline and the title using BOLD and UNDERLINE */
    public static void outputTitle(String inTitle) {
        outputTitle(inTitle, "");
    }

    /** Output a newline and the title using BOLD and UNDERLINE and then the text as-is */
    public static void outputTitle(String inTitle, String inText) {
        System.out.println("\n" + Font.BOLD.apply(Font.UNDERLINE.apply(inTitle)) + inText);
    }

    /** Output a menu item with a zero-based number (add one before outputting it) */
    public static void outputMenuItem(int inItemNumber, String inDescription) {
        System.out.println(
                Font.BROWN.apply(String.format("%2d: ", inItemNumber + 1)) + inDescription);
    }

    /** Output a message that the given input is invalid */
    public static void outputInvalidInput(String inInput) {
        System.out.println(Font.YELLOW.apply("\nInvalid response: ") + Font.INVERSE.apply(inInput));
    }
}