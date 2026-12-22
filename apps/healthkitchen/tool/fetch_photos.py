"""Downloads one food photo per recipe from Wikimedia Commons, keeping only
pictures whose licence allows commercial use (public domain, CC0, CC BY,
CC BY-SA). Writes assets/photos/<recipe>.jpg (640 x 480) and
assets/photos/credits.json with the author and licence of each, which the
app shows under the photo.

Runs in GitHub Actions (see .github/workflows/photos.yml).
Usage: python3 tool/fetch_photos.py [recipe_id ...]   (no ids = missing ones)
"""
import io
import json
import os
import re
import sys
import time
import urllib.parse
import urllib.request

from PIL import Image

here = os.path.dirname(os.path.abspath(__file__))
app = os.path.dirname(here)
out_dir = os.path.join(app, 'assets', 'photos')
os.makedirs(out_dir, exist_ok=True)
queries = {k: v for k, v in json.load(open(os.path.join(here, 'photo_queries.json'))).items() if not k.startswith('_')}
credits_path = os.path.join(out_dir, 'credits.json')
credits = json.load(open(credits_path)) if os.path.exists(credits_path) else {}
skip_path = os.path.join(here, 'photo_skip.json')
skip = json.load(open(skip_path)) if os.path.exists(skip_path) else {}
UA = {'User-Agent': 'HealthKitchenPhotoFetch/1.0 (recipe app build script)'}
API = 'https://commons.wikimedia.org/w/api.php?'
OK_LICENCE = re.compile(r'^(public domain|pd|cc0|cc[- ]by(-sa)?( \d\.\d)?)', re.I)


def get(url):
    for attempt in range(4):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=60) as r:
                return r.read()
        except Exception as e:  # noqa: BLE001
            if attempt == 3:
                raise
            time.sleep(3 * (attempt + 1))


def strip(html):
    return re.sub(r'\s+', ' ', re.sub(r'<[^>]+>', '', html or '')).strip()


def candidates(q):
    params = dict(action='query', format='json', prop='imageinfo', iiprop='url|extmetadata|size|mime',
                  iiurlwidth='960', iiextmetadatafilter='LicenseShortName|Artist|UsageTerms')
    if q.startswith('File:'):
        params['titles'] = q
    else:
        params.update(generator='search', gsrnamespace='6', gsrlimit='20', gsrsearch=f'{q} filetype:bitmap')
    data = json.loads(get(API + urllib.parse.urlencode(params)))
    pages = sorted((data.get('query') or {}).get('pages', {}).values(), key=lambda p: p.get('index', 0))
    for p in pages:
        ii = (p.get('imageinfo') or [{}])[0]
        meta = ii.get('extmetadata') or {}
        lic = strip(meta.get('LicenseShortName', {}).get('value', ''))
        if not OK_LICENCE.match(lic) or 'nc' in lic.lower() or 'nd' in lic.lower().split('-'):
            continue
        if ii.get('mime') not in ('image/jpeg', 'image/png', 'image/webp'):
            continue
        if ii.get('width', 0) < 600 or ii.get('height', 0) < 400:
            continue
        yield dict(file=p['title'], thumb=ii.get('thumburl') or ii['url'], page=ii.get('descriptionurl'),
                   artist=strip(meta.get('Artist', {}).get('value', ''))[:120] or 'Unknown', licence=lic)


def save(rid, c):
    im = Image.open(io.BytesIO(get(c['thumb']))).convert('RGB')
    w, h = im.size
    tw, th = (w, int(w * 3 / 4)) if w * 3 / 4 <= h else (int(h * 4 / 3), h)
    left, top = (w - tw) // 2, (h - th) // 2
    im = im.crop((left, top, left + tw, top + th)).resize((640, 480), Image.LANCZOS)
    im.save(os.path.join(out_dir, f'{rid}.jpg'), quality=78, optimize=True, progressive=True)
    credits[rid] = {k: c[k] for k in ('file', 'artist', 'licence', 'page')}


if '--review' in sys.argv:
    # Saves up to 4 small candidates per recipe in tool/review/ to choose from.
    rev = os.path.join(here, 'review')
    os.makedirs(rev, exist_ok=True)
    found = {}
    for rid, q in queries.items():
        found[rid] = []
        try:
            for n, c in enumerate(candidates(q)):
                if n >= 4:
                    break
                im = Image.open(io.BytesIO(get(c['thumb']))).convert('RGB')
                im.thumbnail((360, 270))
                im.save(os.path.join(rev, f'{rid}-{n}.jpg'), quality=70)
                found[rid].append(c)
        except Exception as e:  # noqa: BLE001
            print(rid, 'failed', e)
        print(rid, len(found[rid]))
        time.sleep(0.5)
    json.dump(found, open(os.path.join(rev, 'review.json'), 'w'), indent=1, ensure_ascii=False)
    sys.exit(0)

ids = [a for a in sys.argv[1:] if not a.startswith('--')] or [r for r in queries if r not in credits]
for rid in ids:
    try:
        for c in candidates(queries[rid]):
            if c['file'] in skip.get(rid, []):
                continue
            save(rid, c)
            print(f'{rid}: {c["file"]} ({c["licence"]})')
            break
        else:
            print(f'{rid}: no suitable photo found')
    except Exception as e:  # noqa: BLE001
        print(f'{rid}: failed {e}')
    time.sleep(1)

json.dump(dict(sorted(credits.items())), open(credits_path, 'w'), indent=1, ensure_ascii=False)
