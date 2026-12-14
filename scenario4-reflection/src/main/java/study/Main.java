package study;

public class Main {
    public static void main(String[] args) throws Exception {
        String input = args.length > 0 ? args[0] : "";
        Class<?> c = Class.forName("org.apache.commons.text.StringSubstitutor");
        Object sub = c.getMethod("createInterpolator").invoke(null);
        String out = (String) c.getMethod("replace", String.class).invoke(sub, input);
        System.out.println(out);
    }
}
