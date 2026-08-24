#!/usr/bin/env bash
# Depodaki git kancalarini .git/hooks/ altina kurar.
# Depoyu her klonladiginda bir kez calistirilmalidir.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GIT_DIR="$(git -C "$ROOT" rev-parse --git-dir)" || {
  echo "HATA: burasi bir git deposu degil." >&2; exit 1; }
case "$GIT_DIR" in /*) ;; *) GIT_DIR="$ROOT/$GIT_DIR" ;; esac

mkdir -p "$GIT_DIR/hooks"
for h in "$ROOT"/scripts/git-hooks/*; do
  [ -f "$h" ] || continue
  name=$(basename "$h")
  target="$GIT_DIR/hooks/$name"
  if [ -f "$target" ] && ! cmp -s "$h" "$target" && ! grep -q "git-native pre-push" "$target"; then
    cp "$target" "$target.yedek"
    echo "Mevcut kanca yedeklendi: $target.yedek"
  fi
  cp "$h" "$target"
  chmod +x "$target"
  echo "Kuruldu: .git/hooks/$name"
done
