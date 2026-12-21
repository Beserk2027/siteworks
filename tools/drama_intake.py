"""Keeps Hikaya's catalog (site/config/dramas.json) in step with GitHub issues.

- A "drama-submission" issue opened or edited: checks the form and adds or
  updates the series. Closing the issue, or the owner's "remove" label, takes
  it down.
- A "drama-report" issue: rights and safety reasons hide the series at once;
  the owner's "restore" label on the report brings it back.

Usage: python drama_intake.py <github_event.json> <dramas.json> <comment_out.md>
Writes the bot's reply to <comment_out.md>. Set DRAMA_OFFLINE=1 to skip the
YouTube checks (tests).
"""
import datetime
import json
import os
import re
import sys
import urllib.error
import urllib.parse
import urllib.request

GENRES = {'romance': 'romance', 'revenge': 'revenge', 'fantasy': 'fantasy', 'thriller': 'thriller',
          'mystery': 'mystery', 'comedy': 'comedy', 'family': 'family', 'sci-fi': 'scifi', 'horror': 'horror',
          'historical': 'history', 'action': 'action', 'kids': 'kids'}
FIELDS = {
    'Series title': 'title', 'Arabic title (optional)': 'title_ar', 'Creator or studio name': 'creator',
    'Your channel or website (optional)': 'creator_url', 'Synopsis in English (up to 600 characters)': 'synopsis',
    'Arabic synopsis (optional)': 'synopsis_ar', 'Genres (up to 3)': 'genres', 'Spoken language': 'language',
    'Is it for adults only (18+)?': 'mature', 'Trailer YouTube link': 'trailer',
    'Free episodes on YouTube (one per line, "Title | link")': 'free',
    'Total number of episodes (free and paid)': 'episodes', 'Price of the full series (optional)': 'price',
    'Affiliate product link on Gumroad or Payhip (optional)': 'store_url', 'AI tools used (optional)': 'tools',
    'Series id (filled in by the app)': 'series', 'Reason': 'reason', 'Details (for copyright, link to your original work)': 'details',
}
HIDE_REASONS = ('Copyright', 'A real person', 'Sexual content', 'Illegal')
YT = re.compile(r'^[A-Za-z0-9_-]{11}$')


def parse_form(body):
    out = {}
    for block in re.split(r'^### ', body or '', flags=re.M)[1:]:
        label, _, value = block.partition('\n')
        value = value.strip()
        if value == '_No response_':
            value = ''
        out[FIELDS.get(label.strip(), label.strip())] = value
    return out


def youtube_id(s):
    s = s.strip()
    if YT.match(s):
        return s
    u = urllib.parse.urlparse(s)
    host = u.netloc.lower().removeprefix('www.').removeprefix('m.')
    vid = None
    if host == 'youtu.be':
        vid = u.path.strip('/').split('/')[0]
    elif host in ('youtube.com', 'music.youtube.com'):
        vid = urllib.parse.parse_qs(u.query).get('v', [None])[0]
        parts = u.path.strip('/').split('/')
        if not vid and len(parts) >= 2 and parts[0] in ('shorts', 'embed', 'live'):
            vid = parts[1]
    return vid if vid and YT.match(vid) else None


def youtube_ok(vid):
    """True when the video exists and allows embedding (public or unlisted)."""
    if os.environ.get('DRAMA_OFFLINE'):
        return True
    url = 'https://www.youtube.com/oembed?format=json&url=' + urllib.parse.quote(f'https://www.youtube.com/watch?v={vid}')
    try:
        with urllib.request.urlopen(url, timeout=15) as r:
            return r.status == 200
    except urllib.error.URLError:
        return False


def store_link_problem(url):
    """None when the link is a Gumroad or Payhip product link that carries an
    affiliate code, otherwise the reason it can't be used."""
    u = urllib.parse.urlparse(url)
    host = u.netloc.lower()
    if u.scheme != 'https':
        return 'The store link must start with https://.'
    if host == 'gumroad.com' or host.endswith('.gumroad.com'):
        q = urllib.parse.parse_qs(u.query)
        if q.get('a') or q.get('affiliate_id') or u.path.startswith('/a/'):
            return None
        return 'The Gumroad link has no affiliate code (`?a=` or `/a/`). Add Hikaya as your affiliate and paste that affiliate link.'
    if host == 'payhip.com':
        if re.match(r'^/b/[A-Za-z0-9]+/[A-Za-z0-9]+/?$', u.path):
            return None
        return 'The Payhip link has no affiliate code (it should look like payhip.com/b/CODE/NUMBER).'
    return 'Only Gumroad and Payhip store links are accepted, so the sale is tracked and paid to you directly.'


def build_series(form, number):
    errors = []
    title = form.get('title', '').strip()
    if not title or len(title) > 80:
        errors.append('Add a series title of up to 80 characters.')
    synopsis = form.get('synopsis', '').strip()
    if not synopsis or len(synopsis) > 600:
        errors.append('Add an English synopsis of up to 600 characters.')
    genres = [GENRES[g.strip().lower()] for g in form.get('genres', '').split(',') if g.strip().lower() in GENRES][:3]
    if not genres:
        errors.append('Pick at least one genre.')
    trailer = youtube_id(form.get('trailer', ''))
    if not trailer:
        errors.append('The trailer must be a YouTube link.')
    elif not youtube_ok(trailer):
        errors.append('The trailer video is private, deleted or does not allow embedding.')
    free = []
    for line in form.get('free', '').splitlines():
        if not line.strip():
            continue
        t, _, link = line.rpartition('|') if '|' in line else ('', '', line)
        vid = youtube_id(link)
        if not vid:
            errors.append(f'Not a YouTube link: `{line.strip()[:80]}`')
        elif not youtube_ok(vid):
            errors.append(f'This episode is private, deleted or does not allow embedding: `{link.strip()}`')
        else:
            free.append({'title': t.strip()[:80], 'youtube': vid})
    if not free:
        errors.append('Add at least one free episode.')
    try:
        episodes = int(re.sub(r'\D', '', form.get('episodes', '')) or 0)
    except ValueError:
        episodes = 0
    episodes = max(episodes, len(free))
    store = form.get('store_url', '').strip()
    if store:
        p = store_link_problem(store)
        if p:
            errors.append(p)
    creator_url = form.get('creator_url', '').strip()
    if creator_url and not creator_url.startswith('https://'):
        creator_url = ''
    lang = {'english': 'en', 'arabic': 'ar'}.get(form.get('language', '').strip().lower(), 'other')
    series = {
        'id': f'gh{number}', 'title': title, 'title_ar': form.get('title_ar', '').strip()[:80],
        'synopsis': synopsis[:600], 'synopsis_ar': form.get('synopsis_ar', '').strip()[:600],
        'creator': form.get('creator', '').strip()[:60], 'creator_url': creator_url,
        'genres': genres, 'language': lang, 'mature': form.get('mature', '').strip() == 'Yes',
        'trailer': trailer or '', 'free': free, 'episodes': episodes,
        'price': form.get('price', '').strip()[:20], 'buy_url': store,
        'tools': form.get('tools', '').strip()[:120],
    }
    return series, errors


def main(event_path, catalog_path, comment_path):
    event = json.load(open(event_path, encoding='utf-8'))
    action = event.get('action')
    issue = event['issue']
    labels = {l['name'] for l in issue.get('labels', [])}
    catalog = json.load(open(catalog_path, encoding='utf-8'))
    items = catalog.setdefault('series', [])
    by_id = {s['id']: s for s in items}
    comment = ''
    sid = f"gh{issue['number']}"

    if 'drama-submission' in labels:
        if action == 'closed' or 'remove' in labels:
            if sid in by_id:
                items.remove(by_id[sid])
                comment = 'This series has been taken down from Hikaya.'
        elif action in ('opened', 'edited', 'reopened'):
            series, errors = build_series(parse_form(issue.get('body', '')), issue['number'])
            if errors:
                comment = 'Thanks! A few things need fixing before your series can go live. Edit this issue and the checks run again:\n\n' + '\n'.join(f'- {e}' for e in errors)
            else:
                old = by_id.get(sid)
                series['added'] = old['added'] if old else datetime.date.today().isoformat()
                if old and old.get('hidden'):
                    series['hidden'] = True
                if old and old.get('featured'):
                    series['featured'] = True
                if old:
                    items[items.index(old)] = series
                else:
                    items.append(series)
                comment = (f'**{series["title"]}** passed the checks and will appear in Hikaya within about 15 minutes. '
                           'To change it, edit this issue. To take it down, close this issue.')
                if not series['buy_url']:
                    comment += '\n\nIt is listed as a free series. Add an affiliate store link any time to sell the full series.'
    elif 'drama-report' in labels:
        form = parse_form(issue.get('body', ''))
        target = by_id.get(form.get('series', '').strip())
        if target is None:
            comment = 'Thanks for the report. We could not find that series id, so we will check it by hand.'
        elif 'restore' in labels:
            target.pop('hidden', None)
            comment = f'**{target["title"]}** has been reviewed and is visible again.'
        elif action == 'opened' and form.get('reason', '').startswith(HIDE_REASONS):
            target['hidden'] = True
            comment = f'Thanks for the report. **{target["title"]}** is hidden while we review it.'
        elif action == 'opened':
            comment = 'Thanks for the report. We will look at it.'

    json.dump(catalog, open(catalog_path, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    open(comment_path, 'w', encoding='utf-8').write(comment)


if __name__ == '__main__':
    main(*sys.argv[1:4])
