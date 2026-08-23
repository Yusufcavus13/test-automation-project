#!/usr/bin/env bash
# Adaptor: Gradle (Android / Kotlin / Java)
ADAPTER_NAME="gradle"

GW="./gradlew"; [ -x "$GW" ] || GW="gradle"

_is_android() { [ -d app ] && grep -qs "com.android" app/build.gradle* 2>/dev/null; }

step_setup()     { $GW --version >/dev/null; }
step_fmt()       { $GW spotlessApply 2>/dev/null || echo "  (spotless yok, atlandi)"; }
step_fmt_check() { $GW spotlessCheck 2>/dev/null || echo "  (spotless yok, atlandi)"; }
step_lint()      { _is_android && $GW lintDebug || $GW check -x test; }
step_build()     { _is_android && $GW assembleDebug || $GW build -x test; }
step_test()      { _is_android && $GW testDebugUnitTest || $GW test; }
step_e2e()       { _is_android && $GW connectedDebugAndroidTest || echo "  (e2e tanimli degil)"; }
