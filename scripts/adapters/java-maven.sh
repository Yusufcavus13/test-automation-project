#!/usr/bin/env bash
# Adaptor: Java + Maven
ADAPTER_NAME="java-maven"

MVN="mvn -B -q"

step_setup()     { $MVN dependency:go-offline; }
step_fmt()       { $MVN spotless:apply; }
step_fmt_check() { $MVN spotless:check; }
step_lint()      { $MVN -DskipTests compile; }   # derleyici uyarilari = lint
step_build()     { $MVN -DskipTests package; }
step_test()      { $MVN verify; }                # hizli testler + kapsam kontrolu
step_e2e()       { $MVN verify -Pe2e; }          # yavas testler dahil
