#!/usr/bin/env bash
# Proje kurali: pom.xml'deki playwright.version ile CI container imaj surumu AYNI olmali.
# Aksi halde CI'da "driver/browser bulunamadi" hatasi alinir.
set -uo pipefail

# Bu kontrol yalnizca Playwright kullanan Maven projeleri icindir.
# Baska bir projeye kopyalanirsa sessizce atlanir.
[ -f pom.xml ] || exit 0
grep -q "playwright" pom.xml 2>/dev/null || exit 0
[ -f .github/workflows/test.yml ] || exit 0

POM_VER=$(grep -oE '<playwright\.version>[^<]+' pom.xml | sed 's/.*>//')
CI_VER=$(grep -oE 'playwright/java:v[0-9.]+' .github/workflows/test.yml | head -1 | sed 's/.*:v//')

[ -z "$POM_VER" ] && { echo "pom.xml icinde <playwright.version> bulunamadi"; exit 1; }
[ -z "$CI_VER" ]  && { echo "workflow icinde playwright imaj surumu bulunamadi"; exit 1; }

if [ "$POM_VER" != "$CI_VER" ]; then
  echo "Playwright surum uyusmazligi!"
  echo "  pom.xml            : $POM_VER"
  echo "  CI container imaji : $CI_VER"
  echo "  Ikisini esitle (pom.xml <playwright.version> veya workflow imaj etiketi)."
  exit 1
fi
echo "playwright surumu uyumlu ($POM_VER)"
