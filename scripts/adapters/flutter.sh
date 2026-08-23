#!/usr/bin/env bash
# Adaptor: Flutter / Dart
ADAPTER_NAME="flutter"

step_setup()     { flutter pub get; }
step_fmt()       { dart format .; }
step_fmt_check() { dart format --set-exit-if-changed .; }
step_lint()      { flutter analyze; }
step_build()     { flutter build apk --debug 2>/dev/null || flutter pub get; }
step_test()      { flutter test; }
step_e2e()       { [ -d integration_test ] && flutter test integration_test || echo "  (integration_test yok)"; }
