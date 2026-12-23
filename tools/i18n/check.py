#!/usr/bin/env python3
"""Checks the translations of every app: python3 tools/i18n/check.py

For each language in packages/site_core/lib/src/languages.dart it reports texts
without a translation, translations no app uses any more, numbers or {names}
that differ from the English, and singular and plural forms that do not fit.
Ends with an error if it finds anything.
"""
import json
import re
import sys

import extract

ROOT = extract.ROOT

# Texts where the translation adds a number on purpose, with the reason.
EXTRA_NUMBERS = {
    ('tr', 'cup|cups'): 'a measuring cup is 240 ml, a Turkish glass is not',
    ('id', 'Ounce'): 'an Indonesian ons is 100 g, not an ounce',
}

# How many forms, split by |, a language may use. One form is always allowed
# for languages whose nouns do not change after a number.
FORMS = {'ru': {3}}
ONE_FORM = {'tr', 'id', 'fil', 'hi', 'ur', 'bn', 'zh'}


def languages():
    src = (ROOT / 'packages/site_core/lib/src/languages.dart').read_text()
    codes = re.findall(r"^  \('(\w+)', '", src, re.M)
    return [c for c in codes if c not in ('en', 'ar')]


def digits(text):
    return sorted(re.findall(r'\d', text))


def names(text):
    return sorted(set(re.findall(r'\{\w+\}', text)))


def problems(lang, english, text):
    if not text.strip():
        yield 'empty'
        return
    if digits(english) != digits(text) and (lang, english) not in EXTRA_NUMBERS:
        yield 'different numbers'
    if names(english) != names(text):
        yield 'different {names}'
    if '|' in english:
        count = text.count('|') + 1
        if count not in FORMS.get(lang, {2}) and not (count == 1 and lang in ONE_FORM):
            yield f'{count} plural forms'


def main():
    found = 0
    for app in ['site_core', *extract.app_names()]:
        wanted = [*extract.sources(app), *extract.ranges(app)]
        for lang in languages():
            path = extract.folder(app) / 'assets/i18n' / f'{lang}.json'
            have = json.loads(path.read_text()) if path.exists() else {}
            bad = [('missing', t) for t in wanted if t not in have]
            bad += [('unused', t) for t in have if t not in wanted and not t.startswith('@')]
            bad += [(p, t) for t in wanted if t in have for p in problems(lang, t, have[t])]
            for what, text in bad:
                print(f'{app} {lang}: {what}: {text!r}')
            found += len(bad)
    print(f'{found} problems in {len(languages())} languages')
    return found > 0


if __name__ == '__main__':
    sys.exit(main())
