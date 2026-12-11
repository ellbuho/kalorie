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

## Kroky a aktivní kalorie ze Zdraví (zkratka)

Webová aplikace nemá přístup k Apple Zdraví. Zkratka „Kalorie“ v aplikaci Zkratky přečte dnešní kroky a aktivní energii a zkopíruje do schránky text:

    KALORIE;kroky=8432;kcal=612

V aplikaci pak stačí klepnout na „Vložit ze schránky“ (sekce Výdej). Aktivní energie ze Zdraví nahradí odhad z kroků a aktivit, aby se nic nepočítalo dvakrát. Nepovinně lze přidat `;datum=RRRR-MM-DD`, aplikace pak odmítne hodnoty z jiného dne. Funguje i adresa `?kroky=8432&kcal=612`.

### Automaticky přes Supabase

Zkratka může místo schránky poslat hodnoty do vlastního projektu Supabase (funkce `put_health`) a Kalorie si je při otevření stáhnou (`get_health`). Nastavení databáze je v `supabase/setup.sql`: tabulky mají zapnuté RLS bez pravidel, číst a zapisovat jde jen přes obě funkce a jen s tajným kódem, který se vygeneruje při spuštění skriptu a v repozitáři není. Adresa, veřejný klíč a tajný kód se zadávají v Profilu a zůstávají jen v telefonu.
