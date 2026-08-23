#!/usr/bin/env bash
# PreToolUse hook (Bash): riskli git komutlarini yakalar.
set -uo pipefail
cd "${CLAUDE_PROJECT_DIR:-$PWD}" || exit 0

INPUT=$(cat)
CMD=$(printf '%s' "$INPUT" | jq -r '.tool_input.command // empty' 2>/dev/null)

case "$CMD" in *"git push"*) ;; *) exit 0 ;; esac

# 1) Zorlamali push yasak
if printf '%s' "$CMD" | grep -qE -- '--force(-with-lease)?|[[:space:]]-f([[:space:]]|$)'; then
  echo "ENGELLENDI: zorlamali push (--force) bu projede yasak." >&2
  echo "Gecmisi silmek yerine yeni bir commit at." >&2
  exit 2
fi

# 2) main dalina dogrudan push yasak
BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
if [ "$BRANCH" = "main" ] || printf '%s' "$CMD" | grep -qE 'push[^|]*[[:space:]]main([[:space:]]|$)'; then
  echo "ENGELLENDI: 'main' dalina dogrudan push yapilamaz." >&2
  echo "Yapman gereken: yeni bir dal ac (git checkout -b ...), oraya push et," >&2
  echo "sonra PR ac. Birlestirme kararini kullanici verecek." >&2
  exit 2
fi

# 3) Push oncesi tam kapi
OUT=$(./scripts/verify.sh fast 2>&1)
if [ $? -ne 0 ]; then
  echo "ENGELLENDI: kalite kapisi kapali, push yapilamaz." >&2
  echo "$OUT" >&2
  exit 2
fi
exit 0
