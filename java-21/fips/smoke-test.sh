#!/bin/sh
# Starts Java in the built image with the FIPS options and fails unless the
# fips-checker agent reports that Bouncy Castle FIPS is ready.
# Usage: smoke-test.sh <image>
set -eu

IMAGE=${1:?usage: smoke-test.sh <image>}
SEC=/usr/lib/jvm/zulu-21-slim/conf/security

out=$(docker run --rm --entrypoint java "$IMAGE" \
  -Xbootclasspath/a:/usr/share/java/bc-fips/bc-fips.jar \
  -javaagent:/usr/share/java/fips-checker/fips-checker-agent.jar \
  --add-exports=java.base/sun.security.internal.spec=ALL-UNNAMED \
  --add-exports=java.base/sun.security.provider=ALL-UNNAMED \
  -Djava.security.properties==$SEC/java.security.fips \
  -Djavax.net.ssl.trustStore=/usr/share/java/cacerts/cacerts-bcfks \
  -Djavax.net.ssl.trustStoreType=BCFKS \
  -Djavax.net.ssl.trustStoreProvider=BCFIPS \
  -Djavax.net.ssl.trustStorePassword=changeit \
  -version 2>&1) || { echo "$out"; echo "FAIL: java did not start with the FIPS options"; exit 1; }

echo "$out"
echo "$out" | grep -q "FIPS ready: true" || { echo "FAIL: FIPS is not ready"; exit 1; }
echo "PASS: FIPS ready"
