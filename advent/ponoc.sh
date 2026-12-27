#!/usr/bin/env bash
# Pokreće ga GitHub Action (.github/workflows/advent.yml).
# Prvo otvori vrata koja su već na redu, pa sačeka beogradsku ponoć i odmah otvori sledeća.
# GitHub ume da kasni satima sa zakazanim pokretanjem, zato krećemo ranije i čekamo ovde.
set -euo pipefail
cd "$(dirname "$0")/.."

git config user.name "Buumerangs kalendar"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"

objavi() {
  git pull -q --rebase || true
  python3 advent/otvori.py
  if git diff --quiet -- advent/kljucevi.json; then return 0; fi
  git add advent/kljucevi.json
  git commit -q -m "Advent: nova vrata su otvorena"
  for _ in 1 2 3 4 5; do
    if git pull -q --rebase && git push -q; then echo "Objavljeno."; return 0; fi
    sleep 5
  done
  echo "Objava nije uspela."; return 1
}

objavi

sad=$(date +%s)
dan=$(TZ=Europe/Belgrade date -d "@$sad" +%F)
ponoc=$(TZ=Europe/Belgrade date -d "$dan 00:00 tomorrow" +%s)
ostalo=$((ponoc - sad))
if [[ "$dan" > "2026-12-30" ]]; then echo "Nema više vrata za čekanje."; exit 0; fi
if (( ostalo > 11 * 3600 )); then echo "Do ponoći ima više od 11 sati, čeka neko kasnije pokretanje."; exit 0; fi

# jedan posao sme da traje najviše 6 sati; ako ponoć ne stigne, nastavlja drugi krug
max=$((330 * 60))
cekaj=$((ostalo + 1)); (( cekaj > max )) && cekaj=$max
echo "Do ponoći: $((ostalo / 60)) min. Čekam $((cekaj / 60)) min."
sleep "$cekaj"
objavi
