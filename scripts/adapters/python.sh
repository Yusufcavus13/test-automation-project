#!/usr/bin/env bash
# Adaptor: Python
ADAPTER_NAME="python"

step_setup()     { [ -f requirements.txt ] && pip install -q -r requirements.txt || pip install -q -e .; }
step_fmt()       { command -v ruff >/dev/null && ruff format . || echo "  (ruff yok, atlandi)"; }
step_fmt_check() { command -v ruff >/dev/null && ruff format --check . || echo "  (ruff yok, atlandi)"; }
step_lint()      { command -v ruff >/dev/null && ruff check . || echo "  (ruff yok, atlandi)"; }
step_build()     { python -m compileall -q .; }
step_test()      { pytest -q -m "not e2e"; }
step_e2e()       { pytest -q -m e2e; }
