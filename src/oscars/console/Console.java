package oscars.console;

import java.util.Scanner;

/** Read the user's input from the console */
public final class Console {
    private static final Scanner STDIN = new Scanner(System.in);

    private Console() {
    }

    /** Output the given prompt in BROWN and return the line the user enters */
    public static String prompt(String inPrompt) {
        System.out.print(Font.BROWN.apply(inPrompt));
        return STDIN.nextLine();
    }

    /** Output a message that the given input is invalid */
    public static void outputInvalidInput(String inInput) {
        System.out.println(Font.YELLOW.apply("\nInvalid response: ") + Font.INVERSE.apply(inInput));
    }
}