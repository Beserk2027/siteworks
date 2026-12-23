#!/usr/bin/env python3
"""Makes the list of currencies: pip install babel && python3 tools/i18n/currencies.py

Writes packages/site_core/lib/src/currency_data.dart (codes, decimals and
the currency of each country) and packages/site_core/assets/currencies.json
(names in every language of the apps). Both come from the Unicode CLDR data in
Babel, so run it again after a country changes its currency.
"""
import json
import re
from datetime import date
from pathlib import Path

from babel import Locale
from babel.core import get_global
from babel.numbers import get_currency_precision, get_territory_currencies

ROOT = Path(__file__).resolve().parents[2]
CORE = ROOT / 'packages/site_core'

# CLDR rounds these to whole units, but invoices there still show cents.
TWO_DECIMALS = {'ALL', 'RSD', 'PKR', 'COP', 'IDR', 'HUF'}
# Where CLDR lists a neighbour's money first, or there is a choice.
COUNTRY = {'BT': 'BTN', 'LS': 'LSL', 'NA': 'NAD', 'PA': 'USD', 'PS': 'ILS'}
# In daily trade beside the money of a country.
EXTRA = ['CNH']


def main():
    today = date.today()
    countries = {}
    codes = set(EXTRA)
    for t in sorted(get_global('territory_currencies')):
        if not re.fullmatch('[A-Z]{2}', t):
            continue
        now = get_territory_currencies(t, today, tender=True)
        codes.update(now)
        if now:
            countries[t] = COUNTRY.get(t, now[0])
    codes = sorted(codes)
    en = Locale('en')
    rows = []
    for c in codes:
        decimals = 2 if c in TWO_DECIMALS else get_currency_precision(c)
        rows.append(f"  '{c}': {decimals},")
    dart = ["// Made by tools/i18n/currencies.py from Unicode CLDR data. Do not edit.", '',
            '/// Every currency in use, with the decimals its amounts are written with.',
            'const currencyDecimals = <String, int>{', *rows, '};', '',
            '/// The currency of each country, by its two-letter code.',
            'const countryCurrency = <String, String>{',
            *[f"  '{t}': '{c}'," for t, c in countries.items()], '};', '']
    (CORE / 'lib/src/currency_data.dart').write_text('\n'.join(dart))

    langs = re.findall(r"^  \('(\w+)', '", (CORE / 'lib/src/languages.dart').read_text(), re.M)
    names = {}
    for lang in langs:
        have = Locale.parse(lang).currencies
        names[lang] = {c: have.get(c, en.currencies[c]) for c in codes}
        same = [c for c in codes if c not in have]
        print(lang, len(codes) - len(same), 'names', 'English used for: ' + ' '.join(same) if same else '')
    (CORE / 'assets/currencies.json').write_text(json.dumps(names, ensure_ascii=False, indent=0) + '\n')


if __name__ == '__main__':
    main()
