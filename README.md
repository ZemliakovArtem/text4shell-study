# Text4Shell Usage Analysis Case Study

This student research case study compares four small Java programs that all
depend on Apache Commons Text 1.9 but use it in different ways. It examines the
question: **Can vulnerability analysis distinguish between vulnerable and
non-vulnerable uses of the same Java dependency?**

The examples use the `${java:version}` interpolation string to distinguish
literal or map-backed substitution from the interpolator-enabled calls.

## Project Layout

```text
scenario1-unused/       Java example that does not use Commons Text
scenario2-safe/         Java example using map-backed substitution
scenario3-direct/       Direct interpolator use
scenario4-reflection/   Reflective interpolator use
queries/                Custom CodeQL query and query-pack metadata
scripts/                Ground-truth runner and SARIF summary script
results/                Ground-truth output and saved scanner reports
```

Each scenario is an independent Maven project with its own `pom.xml` and
`src/main/java/study/Main.java`. The four POMs declare Java release 17 and
`org.apache.commons:commons-text:1.9`.

## Requirements and Checked Versions

Java 17 is required by the Maven compiler settings and the ground-truth script.
The following versions were present when this README was prepared:

| Tool | Checked version |
| --- | --- |
| Java (`java -version`) | 17.0.21.0.3 |
| Maven (`mvn -v`) | 3.10.0; Maven reported running on Java 27.0.1.0.3 |
| OWASP Dependency-Check | 13.0.0 |
| CodeQL CLI | 2.27.4 |

The ground-truth script selects Java 17 with macOS `java_home`. For consistent
Maven and CodeQL builds, make sure `JAVA_HOME` also points to a JDK 17
installation.

## Reproduce the Ground Truth

From the repository root on macOS, run:

```sh
bash scripts/dynamic_test.sh
```

The script compiles each scenario, copies dependencies to its `target/lib/`,
and runs `study.Main` with `${java:version}`. Expected output from the saved
ground truth is:

| Scenario | Expected output |
| --- | --- |
| `scenario1-unused` | `Hello ${java:version}` |
| `scenario2-safe` | `Hello ${java:version}` |
| `scenario3-direct` | `Java version` followed by the installed Java version |
| `scenario4-reflection` | `Java version` followed by the installed Java version |

## Run OWASP Dependency-Check

Run the ground-truth script first to compile the projects and populate each
`target/lib/`. The saved reports show Dependency-Check scanning those library
directories. The following loop writes HTML and JSON reports to the matching
`results/depcheck-*` directories:

```sh
for scenario in scenario1-unused scenario2-safe scenario3-direct scenario4-reflection; do
  dependency-check \
    --project "$scenario" \
    --scan "$scenario/target/lib" \
    --format HTML \
    --format JSON \
    --out "results/depcheck-$scenario"
done
```

An NVD API key is optional. If you use one, set it in your shell as
`NVD_API_KEY` and pass it to Dependency-Check with
`--nvdApiKey "$NVD_API_KEY"`. Never put the key in this repository or commit it.

The saved reports flag `commons-text-1.9.jar` with CVE-2022-42889 in every
scenario. They also flag the transitive `commons-lang3-3.11.jar` with
CVE-2025-48924. Vulnerability data can change as Dependency-Check's data sources
are updated.

## Run CodeQL

Install the query-pack dependencies, then create and analyze one database for
each scenario. The default analysis uses the Java security extended suite; the
second analysis runs the custom query in `queries/Text4Shell.ql`.

```sh
codeql pack install queries

for scenario in scenario1-unused scenario2-safe scenario3-direct scenario4-reflection; do
  codeql database create "results/db-$scenario" \
    --language=java \
    --overwrite \
    --source-root="$scenario" \
    --command="mvn -q clean compile -f $scenario/pom.xml"

  codeql database analyze "results/db-$scenario" \
    codeql/java-queries:codeql-suites/java-security-extended.qls \
    --format=sarif-latest \
    --output="results/codeql-$scenario.sarif"

  codeql database analyze "results/db-$scenario" \
    queries/Text4Shell.ql \
    --format=sarif-latest \
    --output="results/codeql-custom-$scenario.sarif"
done
```

The saved SARIF files contain the following results:

| Scenario | Ground truth | Dependency-Check: CVE-2022-42889 | Default CodeQL suite | Custom query |
| --- | --- | --- | --- | --- |
| `scenario1-unused` | Payload remains literal | Reported | 0 findings | 0 findings |
| `scenario2-safe` | Payload remains literal | Reported | 0 findings | 0 findings |
| `scenario3-direct` | Payload resolves | Reported | 0 findings | 1 finding |
| `scenario4-reflection` | Payload resolves | Reported | 0 findings | 0 findings |

These are the results in the included reports. Dependency-Check identifies the
vulnerable dependency regardless of how the application uses it. The custom
query detects the direct interpolator call in scenario 3 but does not detect
the reflective call in scenario 4.

## Safety

Scenarios 3 and 4 contain deliberately vulnerable calls for this isolated
study. Do not deploy them or expose them to untrusted input in a production
environment.