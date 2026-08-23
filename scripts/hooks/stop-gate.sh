#!/usr/bin/env bash
# Stop hook: Claude "isim bitti" demeye kalktiginda calisir.
# Kapi kirmizi ise BITIRTMEZ, hatayi Claude'a geri verir.
set -uo pipefail
cd "${CLAUDE_PROJECT_DIR:-$PWD}" || exit 0

MAX_ATTEMPTS=${GATE_MAX_ATTEMPTS:-5}
COUNTER=".git/gate-stop-attempts"

# Degisiklik yoksa kapiyi calistirma (soru-cevap turlarini yavaslatmayalim)
if [ -z "$(git status --porcelain 2>/dev/null)" ]; then
  rm -f "$COUNTER"; exit 0
fi

OUT=$(./scripts/verify.sh fast 2>&1); RC=$?

if [ $RC -eq 0 ]; then
  rm -f "$COUNTER"
  exit 0
fi

ATTEMPTS=$(( $(cat "$COUNTER" 2>/dev/null || echo 0) + 1 ))
echo "$ATTEMPTS" > "$COUNTER"

if [ "$ATTEMPTS" -ge "$MAX_ATTEMPTS" ]; then
  rm -f "$COUNTER"
  echo "UYARI: Kapi $MAX_ATTEMPTS denemedir acilmadi. Otomatik duzeltme durduruldu," >&2
  echo "kullaniciya durumu bildir ve ne yapilmasi gerektigini sor." >&2
  exit 0   # dongu kirilir, kontrol kullaniciya gecer
fi

echo "KALITE KAPISI KAPALI (deneme $ATTEMPTS/$MAX_ATTEMPTS) — is bitmedi." >&2
echo "$OUT" >&2
echo "" >&2
echo "Yukaridaki hatalari duzelt. Testleri hatayi gizlemek icin DEGISTIRME;" >&2
echo "test yanlissa once bunu kullaniciya soyle." >&2
exit 2
