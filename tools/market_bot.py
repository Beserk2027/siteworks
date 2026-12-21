"""DevSouq robot. Runs in GitHub Actions (.github/workflows/market.yml) so the
marketplace needs no one at the keyboard:

* A developer opens a "List my app" issue. The robot checks the form and the
  links. Apps whose links are only official stores (Google Play, App Store,
  Microsoft Store) are published at once, because those stores review apps.
  Web apps and checkout links wait for the owner's /approve comment.
* The owner comments on a listing issue:
    /approve [checkout link with our affiliate code]   publish (or update)
    /reject <reason>   /remove   /restore   /feature   /unfeature
  The developer can comment /remove on their own listing.
* Anyone files a "Report an app" issue: a "Malware or scam" report hides the
  app at once; the owner answers /restore or /remove on the report.
* Once a month it re-checks every link and hides apps whose links stay dead.

It edits site/market/listings.json and site/market/icons/; the workflow
commits the change and rebuilds the website.

Usage: python market_bot.py event   (reads GITHUB_EVENT_NAME / GITHUB_EVENT_PATH)
       python market_bot.py sweep
"""
import datetime
import ipaddress
import json
import os
import re
import sys
import urllib.error
import urllib.parse
import urllib.request

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MDIR = os.path.join(root, 'site', 'market')
LISTINGS = os.path.join(MDIR, 'listings.json')
CFG = json.load(open(os.path.join(MDIR, 'config.json'), encoding='utf-8'))
OWNER = CFG['owner_login'].lower()
REPO = os.environ.get('GITHUB_REPOSITORY', '')
TOKEN = os.environ.get('GITHUB_TOKEN', '')
PCT = CFG['commission_percent']
CAT_BY_LABEL = {c[1]: c[0] for c in CFG['categories']}
PRICE_BY_LABEL = {'Free': 'free', 'Free + upgrades': 'freemium', 'Paid': 'paid'}
FIELDS = {  # form label -> key
    'App name': 'name', 'App name in Arabic (optional)': 'name_ar', 'Developer or company name': 'developer',
    'Developer website (optional)': 'developer_url', 'Category': 'category', 'Price': 'price',
    'Price details (optional)': 'price_text', 'Description in English': 'desc', 'Description in Arabic (optional)': 'desc_ar',
    'Google Play link': 'play', 'App Store link': 'appstore', 'Microsoft Store link': 'windows', 'Web app link': 'web',
    'Checkout link (Lemon Squeezy, Gumroad or Payhip)': 'buy',
    'Affiliate programme signup link (if you gave a checkout link)': 'affiliate',
    'Icon image link (optional)': 'icon', 'App page link or app id': 'app', 'Reason': 'reason', 'Details': 'details',
}
LIMITS = {'name': 60, 'name_ar': 60, 'developer': 80, 'price_text': 120, 'desc': 1200, 'desc_ar': 1200}
FILE_EXT = re.compile(r'\.(apk|aab|xapk|exe|msi|dmg|zip|rar|7z|ipa|bat|sh|jar)(\?|#|$)', re.I)
SHORTENERS = {'bit.ly', 'tinyurl.com', 't.co', 'goo.gl', 'is.gd', 'cutt.ly', 'rb.gy', 'shorturl.at', 'ow.ly'}
FILE_HOSTS = {'mediafire.com', 'mega.nz', 'drive.google.com', 'dropbox.com', 'we.tl', 'wetransfer.com', 'sendspace.com'}
MAX_PER_DEVELOPER = 10
UA = 'Mozilla/5.0 (compatible; DevSouqLinkCheck/1.0)'


# ---------- GitHub API ----------
def gh(method, path, data=None):
    req = urllib.request.Request(f'https://api.github.com/repos/{REPO}{path}', method=method,
                                 data=json.dumps(data).encode() if data is not None else None,
                                 headers={'Authorization': f'Bearer {TOKEN}', 'Accept': 'application/vnd.github+json',
                                          'User-Agent': 'devsouq-bot'})
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            body = r.read()
            return json.loads(body) if body else None
    except urllib.error.HTTPError as e:
        print(f'GitHub API {method} {path}: {e.code} {e.read()[:200]!r}')
        return None


def comment(issue, text):
    gh('POST', f'/issues/{issue}/comments', {'body': text + '\n\n<sub>DevSouq robot</sub>'})


def set_labels(issue, add=(), remove=()):
    for l in remove:
        gh('DELETE', f'/issues/{issue}/labels/{urllib.parse.quote(l)}')
    if add:
        gh('POST', f'/issues/{issue}/labels', {'labels': list(add)})


def close(issue, reason='completed'):
    gh('PATCH', f'/issues/{issue}', {'state': 'closed', 'state_reason': reason})


def ensure_labels():
    for name, color in [('listing', '0b7a5c'), ('report', 'b60205'), ('live', '0e8a16'), ('needs-changes', 'fbca04'),
                        ('needs-review', '1d76db'), ('hidden', '6a737d')]:
        gh('POST', '/labels', {'name': name, 'color': color})  # 422 if it exists: fine


# ---------- listings ----------
def load():
    return json.load(open(LISTINGS, encoding='utf-8'))


def save(items):
    with open(LISTINGS, 'w', encoding='utf-8') as f:
        json.dump(items, f, ensure_ascii=False, indent=1)
        f.write('\n')


def by_issue(items, n):
    return next((l for l in items if l.get('issue') == n), None)


def slug(s):
    s = re.sub(r'[^a-z0-9]+', '-', s.lower()).strip('-')[:40]
    return s or 'app'


# ---------- form parsing and checks ----------
def parse_form(body):
    out = {}
    for part in re.split(r'^### ', body or '', flags=re.M)[1:]:
        label, _, value = part.partition('\n')
        key = FIELDS.get(label.strip())
        if key:
            value = value.strip()
            out[key] = '' if value == '_No response_' else value
    return out


def clean(s, limit):
    s = re.sub(r'[\x00-\x08\x0b-\x1f\x7f\u202a-\u202e\u2066-\u2069]', '', s or '').strip()
    return s[:limit]


def host_of(url):
    return (urllib.parse.urlsplit(url).hostname or '').lower()


def host_in(host, allowed):
    return any(host == a or host.endswith('.' + a) for a in allowed)


def url_problem(url):
    """Static checks on a link. Returns a reason string or ''."""
    try:
        p = urllib.parse.urlsplit(url)
    except ValueError:
        return 'is not a valid link'
    if p.scheme != 'https' or not p.hostname or p.username or p.port:
        return 'must be a plain https:// link'
    try:
        ipaddress.ip_address(p.hostname)
        return 'must use a domain name, not an IP address'
    except ValueError:
        pass
    h = p.hostname.lower()
    if host_in(h, SHORTENERS):
        return 'must not use a link shortener'
    if host_in(h, FILE_HOSTS) or FILE_EXT.search(p.path):
        return 'must not be a direct file download (use a store, a web app or a checkout page)'
    return ''


def reachable(url):
    req = urllib.request.Request(url, headers={'User-Agent': UA, 'Accept-Language': 'en'})
    try:
        with urllib.request.urlopen(req, timeout=25) as r:
            return r.status < 400
    except urllib.error.HTTPError as e:
        return e.code in (401, 403, 429)  # some sites block robots; not proof the page is gone
    except Exception:
        return False


def check(form):
    """Returns (listing, errors, needs_review_reasons)."""
    errors, review = [], []
    l = {k: clean(form.get(k, ''), n) for k, n in LIMITS.items()}
    if not l['name']:
        errors.append('App name is missing.')
    if not l['developer']:
        errors.append('Developer name is missing.')
    if len(l['desc']) < 40:
        errors.append('Please write a description of at least 40 characters.')
    l['category'] = CAT_BY_LABEL.get(form.get('category', ''), 'other')
    l['price'] = PRICE_BY_LABEL.get(form.get('price', ''), 'free')
    links = {}
    stores = CFG['store_hosts']
    for key in ('play', 'appstore', 'windows', 'web', 'buy'):
        url = clean(form.get(key, ''), 500)
        if not url:
            continue
        label = {'play': 'Google Play link', 'appstore': 'App Store link', 'windows': 'Microsoft Store link',
                 'web': 'Web app link', 'buy': 'Checkout link'}[key]
        bad = url_problem(url)
        h = host_of(url)
        if not bad and key in stores and not host_in(h, stores[key]):
            bad = f'must be on {stores[key][0]}'
        if not bad and key == 'play' and 'id=' not in url:
            bad = 'must be the app page (it contains ?id=)'
        if not bad and key == 'buy' and not host_in(h, CFG['checkout_hosts']):
            bad = 'must be a Lemon Squeezy, Gumroad or Payhip page'
        if not bad and key == 'web' and (host_in(h, sum(stores.values(), [])) or host_in(h, CFG['checkout_hosts'])):
            bad = 'should go in its own store or checkout field'
        if not bad and not reachable(url):
            bad = 'does not open (we got an error or no answer)'
        if bad:
            errors.append(f'{label} {bad}: {url}')
        else:
            links[key] = url
    if not links:
        errors.append('Give at least one link: Google Play, App Store, Microsoft Store, web app or checkout.')
    if l['price'] == 'paid' and not ({'play', 'appstore', 'windows'} & links.keys()) and 'buy' not in links:
        errors.append('A paid app needs a store link or a checkout link.')
    if 'buy' in links:
        review.append(f'checkout link: join the developer\'s affiliate programme ({clean(form.get("affiliate", ""), 300) or "no signup link given"}) '
                      f'and reply `/approve <checkout link with your affiliate code>`')
    if 'web' in links:
        review.append(f'web app: open {links["web"]} and check it is a real app with no scam or malware')
    dev_url = clean(form.get('developer_url', ''), 300)
    if dev_url and not url_problem(dev_url):
        l['developer_url'] = dev_url
    l['links'] = links
    l['icon_url'] = clean(form.get('icon', ''), 500)
    return l, errors, review


def fetch_icon(url, lid):
    if not url or url_problem(url):
        return ''
    try:
        req = urllib.request.Request(url, headers={'User-Agent': UA})
        with urllib.request.urlopen(req, timeout=25) as r:
            data = r.read(1_000_001)
    except Exception:
        return ''
    ext = 'png' if data.startswith(b'\x89PNG\r\n\x1a\n') else 'jpg' if data.startswith(b'\xff\xd8\xff') else ''
    if not ext or len(data) > 1_000_000:
        return ''
    os.makedirs(os.path.join(MDIR, 'icons'), exist_ok=True)
    for old in ('png', 'jpg'):
        p = os.path.join(MDIR, 'icons', f'{lid}.{old}')
        if os.path.exists(p):
            os.remove(p)
    open(os.path.join(MDIR, 'icons', f'{lid}.{ext}'), 'wb').write(data)
    return f'icons/{lid}.{ext}'


def publish(issue, author, l, buy_override='', by_owner=False):
    items = load()
    cur = by_issue(items, issue['number'])
    if cur and cur.get('blocked') and not by_owner:
        comment(issue['number'], f'This listing was taken down after a report. @{CFG["owner_login"]} will review your changes.')
        set_labels(issue['number'], add=['needs-review'])
        return
    if not cur and sum(1 for x in items if x.get('github') == author) >= MAX_PER_DEVELOPER:
        comment(issue['number'], f'You already have {MAX_PER_DEVELOPER} apps listed, which is the limit per developer.')
        return
    if buy_override:
        l['links']['buy'] = buy_override
    ids = {x['id'] for x in items if x is not cur}
    lid = cur['id'] if cur else slug(l['name'])
    n = 2
    while lid in ids or lid.startswith('siteworks-'):
        lid, n = f'{slug(l["name"])}-{n}', n + 1
    icon_url = l.pop('icon_url', '')
    entry = dict(l, id=lid, issue=issue['number'], github=author,
                 added=cur['added'] if cur else datetime.date.today().isoformat(),
                 featured=bool(cur and cur.get('featured')), hidden=False, blocked=False, dead=0)
    entry['icon'] = fetch_icon(icon_url, lid) or (cur or {}).get('icon', '')
    if cur:
        items[items.index(cur)] = entry
    else:
        items.append(entry)
    save(items)
    set_labels(issue['number'], add=['live'], remove=['needs-changes', 'needs-review', 'hidden'])
    comment(issue['number'], f'✅ **{l["name"]}** is live. It appears on the website within about 10 minutes at `market/app/{lid}.html`.\n\n'
                             f'To change it, edit this issue. To take it down, comment `/remove`.')


def set_flag(items, issue_no, **flags):
    cur = by_issue(items, issue_no)
    if cur:
        cur.update(flags)
        save(items)
    return cur


# ---------- event handlers ----------
def on_listing(issue, review_only=False):
    n = issue['number']
    author = issue['user']['login'].lower()
    form = parse_form(issue.get('body'))
    l, errors, review = check(form)
    if errors:
        set_labels(n, add=['needs-changes'], remove=['needs-review'])
        comment(n, 'Thanks! A few things need fixing before we can list this app. Edit the issue and the robot checks it again.\n\n'
                + '\n'.join(f'- {e}' for e in errors))
        return
    if review and author != OWNER:
        set_labels(n, add=['needs-review'], remove=['needs-changes'])
        comment(n, f'Thanks! The links check out. Because this listing has a web app or checkout link, a person looks at it first '
                   f'(usually within a few days).\n\n@{CFG["owner_login"]} to do:\n' + '\n'.join(f'- {r}' for r in review)
                + '\n\nThen reply `/approve` (or `/approve <checkout link>`), or `/reject <reason>`.')
        return
    if not CFG.get('auto_publish_store_links') and author != OWNER:
        set_labels(n, add=['needs-review'])
        comment(n, f'@{CFG["owner_login"]} the links check out. Reply `/approve` to publish.')
        return
    publish(issue, author, l)


def on_report(issue):
    form = parse_form(issue.get('body'))
    ref = form.get('app', '')
    m = re.search(r'([a-z0-9-]+)(?:\.html)?/?\s*$', ref.strip().lower())
    items = load()
    target = next((x for x in items if m and x['id'] == m.group(1)), None)
    if not target:
        comment(issue['number'], 'Thanks for the report. We could not find that app id; the owner will look at it.')
        return
    if form.get('reason') == 'Malware or scam' and not target.get('hidden'):
        target['hidden'] = target['blocked'] = True
        save(items)
        set_labels(target['issue'], add=['hidden'])
        comment(target['issue'], f'This app was reported in #{issue["number"]} and is hidden until the owner checks it.')
        comment(issue['number'], f'Thanks. **{target["name"]}** is hidden while @{CFG["owner_login"]} checks it '
                                 f'(reply `/restore` to bring it back or `/remove` to delete it).')
    else:
        comment(issue['number'], f'Thanks. @{CFG["owner_login"]} will check **{target["name"]}** '
                                 f'(reply `/remove` to hide it, or close this issue).')
    gh('PATCH', f'/issues/{issue["number"]}', {'body': (issue.get('body') or '') + f'\n\n<!-- devsouq-target:{target["issue"]} -->'})


def on_comment(issue, c):
    text = (c.get('body') or '').strip()
    if not text.startswith('/'):
        return
    cmd, _, arg = text.partition(' ')
    who = c['user']['login'].lower()
    n = issue['number']
    labels = {l['name'] for l in issue.get('labels', [])}
    is_report = 'report' in labels or issue['title'].startswith('Report:')
    if is_report:
        m = re.search(r'devsouq-target:(\d+)', issue.get('body') or '')
        if who != OWNER or not m:
            return
        n_target = int(m.group(1))
        items = load()
        if cmd in ('/restore', '/remove'):
            hidden = cmd == '/remove'
            if set_flag(items, n_target, hidden=hidden, blocked=hidden):
                set_labels(n_target, add=['hidden'] if hidden else [], remove=[] if hidden else ['hidden'])
                comment(n, 'Done: the app is ' + ('removed.' if hidden else 'back on the website.'))
                close(n)
        return
    if not issue['title'].startswith('Listing:'):
        return
    items = load()
    if who == OWNER:
        if cmd == '/approve':
            l, errors, _ = check(parse_form(issue.get('body')))
            buy = arg.strip()
            if buy:
                bad = url_problem(buy) or ('' if host_in(host_of(buy), CFG['checkout_hosts']) else 'is not a checkout page')
                if bad:
                    errors.append(f'Checkout link {bad}.')
            if errors:
                comment(n, 'Cannot publish yet:\n' + '\n'.join(f'- {e}' for e in errors))
            else:
                publish(issue, issue['user']['login'].lower(), l, buy, by_owner=True)
        elif cmd == '/reject':
            set_labels(n, remove=['needs-review'])
            comment(n, 'Sorry, we cannot list this app' + (f': {arg.strip()}' if arg.strip() else '.'))
            close(n, 'not_planned')
        elif cmd in ('/feature', '/unfeature') and set_flag(items, n, featured=cmd == '/feature'):
            comment(n, 'Featured.' if cmd == '/feature' else 'No longer featured.')
        elif cmd == '/restore' and set_flag(items, n, hidden=False, blocked=False, dead=0):
            set_labels(n, add=['live'], remove=['hidden'])
            comment(n, 'Back on the website.')
    if cmd == '/remove' and who in (OWNER, issue['user']['login'].lower()) and set_flag(items, n, hidden=True, **({'blocked': True} if who == OWNER else {})):
        set_labels(n, add=['hidden'], remove=['live'])
        comment(n, 'Removed from the website.')
        close(n)


def event():
    name = os.environ['GITHUB_EVENT_NAME']
    ev = json.load(open(os.environ['GITHUB_EVENT_PATH'], encoding='utf-8'))
    issue = ev.get('issue') or {}
    if issue.get('pull_request') or issue.get('state') == 'closed' and name == 'issues':
        return
    ensure_labels()
    title = issue.get('title', '')
    if name == 'issues' and ev['action'] in ('opened', 'edited'):
        if title.startswith('Listing:') and '### App name' in (issue.get('body') or ''):
            on_listing(issue)
        elif title.startswith('Report:') and ev['action'] == 'opened':
            on_report(issue)
    elif name == 'issue_comment' and ev['action'] == 'created':
        if ev['comment']['user']['type'] != 'Bot':
            on_comment(issue, ev['comment'])


def sweep():
    """Monthly link check: hide apps whose links fail two sweeps in a row."""
    items = load()
    changed = False
    for l in items:
        if l.get('hidden'):
            continue
        urls = [u for k, u in l['links'].items()]
        ok = any(reachable(u) for u in urls)
        if ok and l.get('dead'):
            l['dead'], changed = 0, True
        elif not ok:
            l['dead'] = l.get('dead', 0) + 1
            changed = True
            if l['dead'] >= 2:
                l['hidden'] = True
                set_labels(l['issue'], add=['hidden'], remove=['live'])
                comment(l['issue'], 'The links for this app stopped working, so it is hidden. Fix the links by editing this issue '
                                    'and the robot lists it again.')
    if changed:
        save(items)


if __name__ == '__main__':
    {'event': event, 'sweep': sweep}[sys.argv[1]]()
