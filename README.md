# Kalorie

Osobní aplikace na sledování příjmu a výdeje kalorií. Jeden soubor HTML bez externích závislostí, funguje jako aplikace na ploše iPhonu (PWA) a i bez internetu.

- `index.html` – celá aplikace
- `manifest.webmanifest` – název, ikona a režim celé obrazovky
- `sw.js` – offline režim (při změně aplikace zvyšte `VERSION`)
- `icons/` – ikony

Data se ukládají jen v telefonu (localStorage).

## Potraviny

- Vestavěný seznam asi 400 běžných českých potravin a jídel (funguje offline, hodnoty jsou orientační).
- Balené výrobky se hledají v [Open Food Facts](https://world.openfoodfacts.org) (zdarma, licence ODbL), i podle čárového kódu. Vybraný výrobek se uloží do telefonu.
