"""Pokreće ga GitHub Action posle ponoći (beogradsko vreme).
Objavljuje ključeve samo za vrata čiji je dan stigao. Tajna je u GitHub Secrets (ADVENT_TAJNA)."""
import os, sys, json, hmac, hashlib, datetime
from zoneinfo import ZoneInfo

tajna = os.environ.get('ADVENT_TAJNA', '').strip()
if not tajna:
    sys.exit('Nema tajne ADVENT_TAJNA u GitHub Secrets. Dodaj je u Settings > Secrets and variables > Actions.')
try:
    S = bytes.fromhex(tajna)
except ValueError:
    sys.exit('ADVENT_TAJNA nije ispravno nalepljena (treba 64 znaka, 0-9 i a-f).')
hm = lambda msg: hmac.new(S, msg.encode(), hashlib.sha256).hexdigest()
ovde = os.path.dirname(os.path.abspath(__file__))
if hm('provera') != open(os.path.join(ovde, 'provera.txt')).read().strip():
    sys.exit('ADVENT_TAJNA se ne poklapa sa kalendarom. Proveri da je nalepljena cela, bez razmaka.')

danas = datetime.datetime.now(ZoneInfo('Europe/Belgrade')).date()
kljucevi = {}
for d in range(21, 32):
    dan = datetime.date(2026, 12, d)
    if danas >= dan:
        kljucevi[dan.isoformat()] = hm('dan:' + dan.isoformat())
put = os.path.join(ovde, 'kljucevi.json')
novo = json.dumps(kljucevi, indent=1, sort_keys=True) + '\n'
if open(put).read() != novo:
    open(put, 'w').write(novo)
    print('Otvorena vrata:', ', '.join(sorted(kljucevi)) or 'nijedna')
else:
    print('Nema novih vrata. Danas je', danas)
