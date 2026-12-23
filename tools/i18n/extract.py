#!/usr/bin/env python3
"""Lists the English source text of every app, with its Arabic, for translation.

The apps keep English and Arabic side by side in the Dart code. Every other
language lives in JSON files keyed by the English text. This script collects
that English text, so tools/i18n/check.py can tell what is missing.
"""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
AR = re.compile(r'[\u0600-\u06FF]')
LETTER = re.compile(r'[A-Za-z]')
SEARCH_WORDS = re.compile(r'keywords:|\[\s*$')


def tokens(src):
    """Dart string literals and the code between them, as (kind, text)."""
    i, n, code = 0, len(src), ''
    while i < n:
        c = src[i]
        if src.startswith('//', i):
            j = src.find('\n', i)
            i = n if j < 0 else j
            continue
        if c in '\'"':
            raw = code.endswith('r') and not re.search(r'\wr$', code)
            q = c * 3 if src.startswith(c * 3, i) else c
            i += len(q)
            out, depth = '', 0
            while i < n:
                if depth == 0 and src.startswith(q, i):
                    break
                if src[i] == '\\' and not raw:
                    e = src[i + 1]
                    if e == 'u':
                        out += chr(int(src[i + 2:i + 6], 16)); i += 6
                    else:
                        out += {'n': '\n', 't': '\t'}.get(e, e); i += 2
                    continue
                if src.startswith('${', i) and not raw:
                    depth += 1; out += '${'; i += 2; continue
                if depth and src[i] == '{':
                    depth += 1
                elif depth and src[i] == '}':
                    depth -= 1
                out += src[i]; i += 1
            i += len(q)
            yield 'code', code
            code = ''
            yield 'str', out
            continue
        code += c
        i += 1
    yield 'code', code


def literals(path):
    """(code before, text) with adjacent literals joined."""
    return literals_of(Path(path).read_text())


def _pairs(path):
    """English texts that stand right before their Arabic."""
    found = literals(path)
    for i, (code, text) in enumerate(found[:-1]):
        after_code, after = found[i + 1]
        near = re.fullmatch(r"\s*,\s*(ar:|descAr:)?\s*", after_code) or (
            # ToolPick keeps its specs in a map from English to Arabic.
            after_code.strip() == ':' and path.name == 'content.dart')
        if SEARCH_WORDS.search(code) or re.fullmatch(r'[a-z]+', text) and path.name == 'model.dart':
            continue  # search words, not shown
        if AR.search(after) and near and not AR.search(text) and LETTER.search(text):
            yield text


def _table(path):
    """Values of the 'en' part of a string table, with their keys."""
    on = depth_en = False
    key = None
    for code, text in literals(path):
        if on and '}' in code:
            on = False
        if text == 'en':
            depth_en = True
            continue
        if depth_en and re.match(r'\s*:\s*\{', code):
            on = True
        depth_en = False
        if not on:
            continue
        if code.strip() == ':':
            yield key, text
        else:
            key = text


def _english_lists(path):
    """Lists of English texts whose Arabic is in a second list."""
    src = Path(path).read_text()
    for m in re.finditer(r'(?<!String )(?:startersEn: |statusEn = |prioEn = |pick\(|pickWith\(|pdfPair\(|rulesEn = |heads = )', src):
        end = src.find(';', m.end())
        if m.group(0).startswith('startersEn'):
            end = src.index(']', m.end())
        elif m.group(0).endswith('('):
            lit = literals_of(src[m.end():m.end() + 400])
            if lit and not lit[0][0].strip() and '$' not in lit[0][1]:
                yield lit[0][1]
            continue
        for _, t in literals_of(src[m.end():end]):
            if not AR.search(t):
                yield t


def literals_of(src):
    out, code = [], ''
    for kind, text in tokens(src):
        if kind == 'code':
            code = text
        elif out and not code.strip():
            out[-1][1] += text
        else:
            out.append([code, text])
    return out


def _json_texts(node):
    """English texts in JSON kept as en/ar, x_en/x_ar or [en, ar]."""
    if isinstance(node, dict):
        for k, v in node.items():
            if k.startswith('_'):
                continue
            pair = {'en': 'ar'}.get(k) or (k[:-3] + '_ar' if k.endswith('_en') else k + '_ar')
            if pair in node and k != 'n':
                yield from ([v] if isinstance(v, str) else v if isinstance(v, list) else [])
            else:
                yield from _json_texts(v)
    elif isinstance(node, list):
        if len(node) == 2 and all(isinstance(x, str) for x in node) and AR.search(node[1]):
            yield node[0]
        else:
            for v in node:
                yield from _json_texts(v)


# Website files whose texts are shown by an app.
CONFIG = {
    'healthkitchen': ['healthkitchen.json', 'healthkitchen_links.json'],
    'tradedocs': ['partners.json'],
    'pricewatch': ['prices.json', 'suppliers.json'],
    'siteask': ['siteask.json'],
    'toolpick': ['toolpick.json'],
}


# Codes and map keys that the patterns above pick up but no one sees.
IGNORE = {'ar', 'ur', 'starters_en', 'from', 'to'}

# Signs and unit symbols that are written the same in every language.
SAME = re.compile(r'(?:[\d\s.,±×°%²³/@#-]|PDF|CAT I[VI]+|SDS-plus|HS|kVA|kg/m|kg|mm|cm|Nm|Ah|m|V|W|A|J|@?user@?|server)+')

# "10 to 15 m" becomes "10–15 m" everywhere.
RANGE = re.compile(r'([\d.,]+) to ([\d.,]+)(%| \w+)')


def _keep(text):
    return text not in IGNORE and not SAME.fullmatch(text) and not RANGE.fullmatch(text)


def ranges(app):
    """Number ranges of an app, written with a dash."""
    return {t: RANGE.sub(r'\1–\2\3', t) for t in _all(app) if RANGE.fullmatch(t)}


def app_names():
    return sorted(p.name for p in (ROOT / 'apps').iterdir() if p.is_dir())


def folder(app):
    return ROOT / 'packages/site_core' if app == 'site_core' else ROOT / 'apps' / app


def sources(app):
    """English text -> keys it is used under, in reading order."""
    return {t: k for t, k in _all(app).items() if _keep(t) and not AR.search(t)}


def _all(app):
    out = {}
    base = folder(app)
    for f in sorted((base / 'lib').rglob('*.dart')):
        for key, text in _table(f):
            out.setdefault(text, []).append(key)
        for text in list(_pairs(f)) + list(_english_lists(f)):
            out.setdefault(text, [])
    files = [base / 'assets/content.json', base / 'assets/howto.json']
    files += [ROOT / 'site/config' / f for f in CONFIG.get(app, [])]
    for f in files:
        if f.exists():
            for text in _json_texts(json.loads(f.read_text())):
                out.setdefault(text, [])
    return out


if __name__ == '__main__':
    import sys
    for app in sys.argv[1:] or [*app_names(), 'site_core']:
        found = sources(app)
        print(app, len(found), 'texts', sum(len(t.split()) for t in found), 'words')
        if len(sys.argv) > 1:
            for i, (text, keys) in enumerate(found.items()):
                print(i, json.dumps(text, ensure_ascii=False), ' '.join(keys))
