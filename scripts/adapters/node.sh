#!/usr/bin/env bash
# Adaptor: Node.js / TypeScript
ADAPTER_NAME="node"

_has() { node -e "process.exit(require('./package.json').scripts?.['$1']?0:1)" 2>/dev/null; }
_run() { _has "$1" && npm run --silent "$1" || echo "  (script '$1' tanimli degil, atlandi)"; }

step_setup()     { [ -f package-lock.json ] && npm ci || npm install; }
step_fmt()       { _run format; }
step_fmt_check() { _has format:check && npm run --silent format:check || _run lint; }
step_lint()      { _run lint; }
step_build()     { _has build && npm run --silent build || echo "  (build yok, atlandi)"; }
step_test()      { npm test --silent; }
step_e2e()       { _run test:e2e; }
