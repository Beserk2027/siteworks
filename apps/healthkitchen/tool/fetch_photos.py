"""Downloads one food photo per recipe from Wikimedia Commons, keeping only
pictures whose licence allows commercial use (public domain, CC0, CC BY,
CC BY-SA). Writes assets/photos/<recipe>.jpg (1440 x 810, 16:9) and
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
import urllib.error
import urllib.request

from PIL import Image

here = os.path.dirname(os.path.abspath(__file__))
app = os.path.dirname(here)
out_dir = os.path.join(app, 'assets', 'photos')
os.makedirs(out_dir, exist_ok=True)
qfile = sys.argv[sys.argv.index('--queries') + 1] if '--queries' in sys.argv else os.path.join(here, 'photo_queries.json')
_qall = json.load(open(qfile))
queries = {k: v for k, v in _qall.items() if not k.startswith('_')}
focus = json.load(open(os.path.join(here, 'photo_queries.json'))).get('_focus', {})
credits_path = os.path.join(out_dir, 'credits.json')
credits = json.load(open(credits_path)) if os.path.exists(credits_path) else {}
skip_path = os.path.join(here, 'photo_skip.json')
skip = json.load(open(skip_path)) if os.path.exists(skip_path) else {}
UA = {'User-Agent': 'HealthKitchenPhotoFetch/1.0 (recipe app build script)'}
API = 'https://commons.wikimedia.org/w/api.php?'
OK_LICENCE = re.compile(r'^(public domain|pd|cc0|cc[- ]by(-sa)?( \d\.\d)?)', re.I)


def get(url):
    for attempt in range(6):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=30) as r:
                data = r.read()
            time.sleep(1.5)  # stay well under Wikimedia's rate limits
            return data
        except urllib.error.HTTPError as e:
            if attempt == 5 or (e.code != 429 and e.code < 500):
                raise
            wait = int(e.headers.get('Retry-After') or 0) if e.code == 429 else 0
            time.sleep(max(wait, 10 * (attempt + 1)))
        except Exception:  # noqa: BLE001
            if attempt == 5:
                raise
            time.sleep(5 * (attempt + 1))


def strip(html):
    return re.sub(r'\s+', ' ', re.sub(r'<[^>]+>', '', html or '')).strip()


def candidates(spec):
    for part in spec.split('|'):
        part = part.strip()
        if part.startswith('pexels:'):
            for pid in part[7:].split(','):
                pid = pid.strip()
                yield dict(file=f'pexels:{pid}', thumb=f'https://images.pexels.com/photos/{pid}/pexels-photo-{pid}.jpeg?auto=compress&cs=tinysrgb&w=1920',
                           page=f'https://www.pexels.com/photo/{pid}/', artist='Pexels', licence='Pexels License')
        elif part:
            yield from commons(part)


def commons(q):
    params = dict(action='query', format='json', prop='imageinfo', iiprop='url|extmetadata|size|mime',
                  iiurlwidth='1920', iiextmetadatafilter='LicenseShortName|Artist|UsageTerms')
    if q.startswith('File:'):
        params['titles'] = q
    else:
        params.update(generator='search', gsrnamespace='6', gsrlimit='20', gsrsearch=f'{q} filetype:bitmap')
    for attempt in range(5):
        data = json.loads(get(API + urllib.parse.urlencode(params)))
        if 'error' not in data:
            break
        print('  api error:', data['error'].get('code'), data['error'].get('info', '')[:100])
        time.sleep(30 * (attempt + 1))
    pages = sorted((data.get('query') or {}).get('pages', {}).values(), key=lambda p: p.get('index', 0))
    reasons = []
    for p in pages:
        ii = (p.get('imageinfo') or [{}])[0]
        meta = ii.get('extmetadata') or {}
        lic = strip(meta.get('LicenseShortName', {}).get('value', ''))
        if not OK_LICENCE.match(lic) or 'nc' in lic.lower() or 'nd' in lic.lower().split('-'):
            reasons.append(f'licence {lic!r}')
            continue
        if ii.get('mime') not in ('image/jpeg', 'image/png', 'image/webp'):
            reasons.append(f'mime {ii.get("mime")}')
            continue
        if ii.get('width', 0) < 600 or ii.get('height', 0) < 400:
            reasons.append('small')
            continue
        reasons.append('ok')
        yield dict(file=p['title'], thumb=ii.get('thumburl') or ii['url'], page=ii.get('descriptionurl'),
                   artist=strip(meta.get('Artist', {}).get('value', ''))[:120] or 'Unknown', licence=lic)
    print(f'  {q!r}: {len(pages)} results; {reasons[:12]}')


def save(rid, c):
    im = Image.open(io.BytesIO(get(c['thumb']))).convert('RGB')
    w, h = im.size
    tw, th = (w, int(w * 9 / 16)) if w * 9 / 16 <= h else (int(h * 16 / 9), h)
    # _focus in the query file moves the crop up (0) or down (1) for a recipe.
    fy = focus.get(rid, 0.5)
    left, top = (w - tw) // 2, int((h - th) * fy)
    im = im.crop((left, top, left + tw, top + th)).resize((1440, 810), Image.LANCZOS)
    im.save(os.path.join(out_dir, f'{rid}.jpg'), quality=78, optimize=True, progressive=True)
    credits[rid] = {k: c[k] for k in ('file', 'artist', 'licence', 'page')}


if '--review' in sys.argv:
    # Saves up to 4 small candidates per recipe in tool/review/ to choose from.
    rev = os.path.join(here, 'review')
    os.makedirs(rev, exist_ok=True)
    rj = os.path.join(rev, 'review.json')
    found = json.load(open(rj)) if os.path.exists(rj) else {}
    for rid, q in queries.items():
        if len(found.get(rid, [])) >= 2 and '--all' not in sys.argv:
            continue
        found[rid] = []
        try:
            for n, c in enumerate(candidates(q)):
                if n >= 6:
                    break
                try:
                    im = Image.open(io.BytesIO(get(c['thumb']))).convert('RGB')
                except Exception as e:  # noqa: BLE001
                    print('  bad image', c['file'], e)
                    continue
                im.thumbnail((360, 270))
                im.save(os.path.join(rev, f'{rid}-{n}.jpg'), quality=70)
                found[rid].append(c)
        except Exception as e:  # noqa: BLE001
            print(rid, 'failed', e)
        print(rid, len(found[rid]))
        json.dump(found, open(rj, 'w'), indent=1, ensure_ascii=False)
        time.sleep(0.5)
    json.dump(found, open(os.path.join(rev, 'review.json'), 'w'), indent=1, ensure_ascii=False)
    sys.exit(0)

ids = [a for a in sys.argv[1:] if not a.startswith('--') and a != qfile] or [r for r in queries if r not in credits or '--refetch' in sys.argv]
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
