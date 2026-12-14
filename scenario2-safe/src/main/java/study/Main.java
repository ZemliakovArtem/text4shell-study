package study;

import java.util.Map;
import org.apache.commons.text.StringSubstitutor;

public class Main {
    public static void main(String[] args) {
        String input = args.length > 0 ? args[0] : "";
        StringSubstitutor sub = new StringSubstitutor(Map.of("name", input));
        System.out.println(sub.replace("Hello ${name}"));
    }
}
