## Docker JRE Base

Base images for Hypertrace java-based docker images

- `java-11`, `java-21`: slim Zulu JRE on distroless Debian.
- `java-21` also includes FIPS support: Bouncy Castle FIPS (bc-fips 2.1.x, cert #4943) in
  `/usr/share/java/bc-fips/`, the fips-checker agent in `/usr/share/java/fips-checker/`,
  and `java.security.fips` / `java.policy.fips` in `$JAVA_HOME/conf/security/`. All FIPS
  files live in `java-21/fips/`; jars come from Maven Central, pinned by SHA-256 in
  `fips/jars.txt` (update a version and its hash together).
