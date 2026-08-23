#!/usr/bin/env bash
# PostToolUse hook: Claude bir dosyayi her duzenlediginde calisir.
# Formati otomatik duzeltir. Duzeltemezse Claude'a hata dondurur.
set -uo pipefail
cd "${CLAUDE_PROJECT_DIR:-$PWD}" || exit 0

INPUT=$(cat)
FILE=$(printf '%s' "$INPUT" | jq -r '.tool_input.file_path // empty' 2>/dev/null)

# Sadece kaynak kod dosyalarinda calis
case "$FILE" in
  *.java|*.kt|*.kts|*.js|*.jsx|*.ts|*.tsx|*.py|*.go|*.dart|*.swift|*.rb|*.rs) ;;
  *) exit 0 ;;
esac

OUT=$(./scripts/verify.sh fmt 2>&1)
if [ $? -ne 0 ]; then
  echo "Format adimi basarisiz (dosya: $FILE):" >&2
  echo "$OUT" >&2
  exit 2   # 2 = Claude'a geri bildir, duzeltmesini iste
fi
exit 0
