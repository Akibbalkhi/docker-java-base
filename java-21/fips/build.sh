#!/bin/sh
# Builds the FIPS files into $1 (default /fips): runs in the Dockerfile's fips stage,
# which has the full JDK (javac, jar) and curl.
#   <out>/bc-fips/<artifact>.jar            jars from jars.txt (no version in the name)
#   <out>/fips-checker/fips-checker-agent.jar
#   <out>/cacerts/cacerts-bcfks             the JDK CA bundle converted to a BCFKS trust store
set -eu

SRC=$(cd "$(dirname "$0")" && pwd)
OUT=${1:-/fips}
MAVEN_CENTRAL=https://repo1.maven.org/maven2/org/bouncycastle

# Download each jar and check its SHA-256.
grep -v -e '^#' -e '^[[:space:]]*$' "$SRC/jars.txt" | while read -r dir artifact version sha256; do
  mkdir -p "$OUT/$dir"
  jar_file="$OUT/$dir/$artifact.jar"
  curl -fsSL --retry 3 --retry-connrefused --proto =https --proto-redir =https -o "$jar_file" "$MAVEN_CENTRAL/$artifact/$version/$artifact-$version.jar"
  echo "$sha256  $jar_file" | sha256sum -c -
done

# Build the fips-checker agent against bc-fips.
classes=$(mktemp -d)
mkdir -p "$OUT/fips-checker"
javac --release 21 -cp "$OUT/bc-fips/bc-fips.jar" -d "$classes" \
  $(find "$SRC/fips-checker-agent" -name '*.java')
jar --create --file "$OUT/fips-checker/fips-checker-agent.jar" \
  --manifest "$SRC/fips-checker-agent/MANIFEST.MF" -C "$classes" .

# Trust store: convert the JDK CA bundle (JKS) to BCFKS so a FIPS JVM can use it.
# The CA bundle is public, so the password is a fixed, non-secret value; it only has to
# match -Djavax.net.ssl.trustStorePassword in the JVM options.
TRUSTSTORE_PWD=changeit
mkdir -p "$OUT/cacerts"
rm -f "$OUT/cacerts/cacerts-bcfks"
keytool -importkeystore -noprompt \
  -srckeystore "$JAVA_HOME/lib/security/cacerts" -srcstoretype JKS -srcstorepass changeit \
  -destkeystore "$OUT/cacerts/cacerts-bcfks" -deststoretype BCFKS -deststorepass "$TRUSTSTORE_PWD" \
  -providerclass org.bouncycastle.jcajce.provider.BouncyCastleFipsProvider \
  -providerpath "$OUT/bc-fips/bc-fips.jar" -providername BCFIPS
