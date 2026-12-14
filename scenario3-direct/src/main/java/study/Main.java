package study;

import org.apache.commons.text.StringSubstitutor;

public class Main {
    public static void main(String[] args) {
        String input = args.length > 0 ? args[0] : "";
        StringSubstitutor sub = StringSubstitutor.createInterpolator();
        System.out.println(sub.replace(input));
    }
}
