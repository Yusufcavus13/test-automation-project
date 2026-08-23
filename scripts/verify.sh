#!/usr/bin/env bash
#
# verify.sh — Dil bagimsiz kalite kapisi.
#
#   ./scripts/verify.sh          -> hizli kapi  (fmt-check, lint, build, test, secrets)
#   ./scripts/verify.sh fix      -> once formati DUZELT, sonra hizli kapi
#   ./scripts/verify.sh deep     -> hizli kapi + yavas (e2e) testler
#   ./scripts/verify.sh setup    -> bagimliliklari kur
#   ./scripts/verify.sh <adim>   -> tek adim: fmt|fmt-check|lint|build|test|e2e|secrets
#
# Cikis kodu 0 = kapi acik, 0 disi = kapi kapali.

set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1
ROOT="$PWD"

# ---------- Renkler (terminal degilse kapali) ----------
if [ -t 1 ]; then R=$'\e[31m'; G=$'\e[32m'; Y=$'\e[33m'; B=$'\e[1m'; N=$'\e[0m'
else R=""; G=""; Y=""; B=""; N=""; fi

# ---------- Adaptor tespiti ----------
detect_adapter() {
  [ -n "${GATE_ADAPTER:-}" ] && { echo "$GATE_ADAPTER"; return; }
  [ -f gate.conf ] && . ./gate.conf
  [ -n "${GATE_ADAPTER:-}" ] && { echo "$GATE_ADAPTER"; return; }

  if   [ -f pubspec.yaml ];                             then echo flutter
  elif [ -f go.mod ];                                   then echo go
  elif [ -f pom.xml ];                                  then echo java-maven
  elif ls build.gradle* settings.gradle* >/dev/null 2>&1; then echo gradle
  elif [ -f package.json ];                             then echo node
  elif [ -f pyproject.toml ] || [ -f requirements.txt ] || [ -f setup.py ]; then echo python
  else echo ""; fi
}

ADAPTER=$(detect_adapter)
if [ -z "$ADAPTER" ]; then
  echo "${R}HATA:${N} Proje tipi taninamadi." >&2
  echo "  Beklenen dosyalardan biri yok: pom.xml, package.json, pyproject.toml," >&2
  echo "  build.gradle, pubspec.yaml, go.mod" >&2
  echo "  Elle secmek icin: gate.conf dosyasina  GATE_ADAPTER=java-maven  yaz." >&2
  exit 2
fi

ADAPTER_FILE="$ROOT/scripts/adapters/${ADAPTER}.sh"
[ -f "$ADAPTER_FILE" ] || { echo "${R}HATA:${N} Adaptor bulunamadi: $ADAPTER_FILE" >&2; exit 2; }
# shellcheck disable=SC1090
. "$ADAPTER_FILE"

# ---------- Projeye ozel kontroller (scripts/checks/*.sh) ----------
step_checks() {
  local any=0 rc=0
  for c in "$ROOT"/scripts/checks/*.sh; do
    [ -x "$c" ] || continue
    any=1
    if ! out=$("$c" 2>&1); then
      echo "[$(basename "$c")] $out"; rc=1
    fi
  done
  [ $any -eq 0 ] && echo "  (projeye ozel kontrol yok)"
  return $rc
}

# ---------- Dil bagimsiz sir taramasi ----------
step_secrets() {
  local files hits
  files=$(git ls-files --cached --others --exclude-standard 2>/dev/null | grep -vE '(^|/)(scripts/verify\.sh|\.gitignore)$' || true)
  [ -z "$files" ] && return 0
  hits=$(printf '%s\n' "$files" | xargs -I{} grep -HnE \
    '(BEGIN [A-Z ]*PRIVATE KEY|AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9]{20,}|xox[baprs]-[A-Za-z0-9-]{10,}|(api[_-]?key|secret|password|token)[[:space:]]*[=:][[:space:]]*["'"'"'][A-Za-z0-9/+_-]{16,}["'"'"'])' \
    {} 2>/dev/null || true)
  if [ -n "$hits" ]; then
    echo "Muhtemel sir/anahtar kacagi bulundu:"
    echo "$hits"
    return 1
  fi
  return 0
}

# ---------- Adim calistirici ----------
FAILED=0
run_step() {
  local label="$1" fn="$2" out rc
  if ! declare -F "$fn" >/dev/null; then
    printf "  %-11s ${Y}ATLANDI${N} (adaptorde tanimli degil)\n" "$label"; return 0
  fi
  printf "  %-11s " "$label"
  out=$("$fn" 2>&1); rc=$?
  if [ $rc -eq 0 ]; then
    echo "${G}OK${N}"
  else
    echo "${R}HATA${N}"
    echo "$out" | tail -n "${GATE_LOG_LINES:-60}" | sed 's/^/      | /'
    FAILED=1
  fi
  return $rc
}

header() { echo "${B}[kapi]${N} adaptor=${ADAPTER}  mod=${1}"; }
footer() {
  if [ $FAILED -eq 0 ]; then echo "${G}${B}KAPI ACIK${N} — tum kontroller gecti"; exit 0
  else echo "${R}${B}KAPI KAPALI${N} — yukaridaki hatalari duzelt ve tekrar calistir"; exit 1; fi
}

MODE="${1:-fast}"

case "$MODE" in
  setup) header setup; run_step "setup" step_setup; footer ;;

  fmt)       header fmt;       run_step "format"     step_fmt;       footer ;;
  fmt-check) header fmt-check; run_step "format"     step_fmt_check; footer ;;
  lint)      header lint;      run_step "lint"       step_lint;      footer ;;
  build)     header build;     run_step "build"      step_build;     footer ;;
  test)      header test;      run_step "test"       step_test;      footer ;;
  e2e)       header e2e;       run_step "e2e"        step_e2e;       footer ;;
  secrets)   header secrets;   run_step "sir-tarama" step_secrets;   footer ;;
  checks)    header checks;    run_step "kontroller" step_checks;    footer ;;

  fix)
    header fix
    run_step "format"     step_fmt
    run_step "lint"       step_lint      || footer
    run_step "build"      step_build     || footer
    run_step "test"       step_test      || footer
    run_step "kontroller" step_checks
    run_step "sir-tarama" step_secrets
    footer ;;

  fast|"")
    header fast
    run_step "format"     step_fmt_check || footer
    run_step "lint"       step_lint      || footer
    run_step "build"      step_build     || footer
    run_step "test"       step_test      || footer
    run_step "kontroller" step_checks
    run_step "sir-tarama" step_secrets
    footer ;;

  deep)
    header deep
    run_step "format"     step_fmt_check || footer
    run_step "lint"       step_lint      || footer
    run_step "build"      step_build     || footer
    run_step "test"       step_test      || footer
    run_step "e2e"        step_e2e       || footer
    run_step "kontroller" step_checks
    run_step "sir-tarama" step_secrets
    footer ;;

  *) echo "${R}Bilinmeyen mod:${N} $MODE"; sed -n '3,12p' "$0"; exit 2 ;;
esac
