#!/bin/bash
# Ground truth: раскрывается ли ${java:version}?
export JAVA_HOME=$(/usr/libexec/java_home -v 17)
cd "$(dirname "$0")/.."
PAYLOAD='${java:version}'
for d in scenario*/; do
  d=${d%/}
  (cd "$d" && mvn -q clean compile dependency:copy-dependencies -DoutputDirectory=target/lib >/dev/null)
  out=$(cd "$d" && java -cp "target/classes:target/lib/*" study.Main "$PAYLOAD")
  echo "$d -> $out"
done
