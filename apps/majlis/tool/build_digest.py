"""Builds digest.json for Majlis Feed: the latest headlines from every
built-in source in site/config/feeds.json, plus a health record that hides a
source from the app after it has failed for a whole day and brings it back
once it works again. Runs every two hours in a free GitHub Actions job.

Sites that refuse servers but serve phones are listed under "direct" and the
app reads them itself. A feed that moved is found again through the site's
home page.

Only the headline, a short excerpt, the image address and the link are kept;
readers open the publisher's own page for the story.

Usage: python build_digest.py feeds.json previous_digest.json out.json
"""
import concurrent.futures
import datetime as dt
import html
import json
import re
import sys
import urllib.parse
import urllib.request

import feedparser

EXCERPT = 220
PER_SOURCE = 20
MAX_AGE_DAYS = 4
DEAD_AFTER = 12  # failed runs in a row; 12 runs two hours apart is one day
UA = "MajlisFeed/1.0 (+https://github.com/beserk2027/siteworks; RSS reader)"


def feed_url(s):
    t, u = s.get("type", "rss"), s["url"]
    if t == "youtube":
        return f"https://www.youtube.com/feeds/videos.xml?channel_id={u}"
    if t == "bluesky":
        return f"https://bsky.app/profile/{u}/rss"
    if t == "mastodon":
        user, _, server = u.lstrip("@").partition("@")
        return f"https://{server}/@{user}.rss"
    return u


TAGS = re.compile(r"<[^>]*>")
SPACE = re.compile(r"\s+")
IMG = re.compile(r"""<img[^>]+src=["']([^"']+)["']""", re.I)


def clean(text):
    return SPACE.sub(" ", html.unescape(TAGS.sub(" ", text or ""))).strip()


def excerpt(text, title):
    if not text or text == title:
        return ""
    if len(text) <= EXCERPT:
        return text
    cut = text[:EXCERPT]
    sp = cut.rfind(" ")
    return (cut[:sp] if sp > 80 else cut) + "…"


def image(e, raw):
    for key in ("media_thumbnail", "media_content"):
        for m in e.get(key) or []:
            url = m.get("url")
            if url and (key == "media_thumbnail" or str(m.get("type", m.get("medium", "image"))).startswith("image")):
                return url
    for l in e.get("links") or []:
        if l.get("rel") == "enclosure" and str(l.get("type", "")).startswith("image"):
            return l.get("href")
    m = IMG.search(raw or "")
    return m.group(1) if m and m.group(1).startswith("http") else None


def when(e):
    for key in ("published_parsed", "updated_parsed"):
        t = e.get(key)
        if t:
            return dt.datetime(*t[:6], tzinfo=dt.timezone.utc)
    return None


HEADERS = {"User-Agent": UA, "Accept": "application/rss+xml, application/atom+xml, application/xml, text/xml, */*"}
LINK = re.compile(r"<link[^>]+>", re.I)
HREF = re.compile(r"""href=["']([^"']+)["']""", re.I)
# Answers that mean the site refuses servers but would answer a phone, so the
# app reads these sources directly instead of hiding them.
BLOCKED = {401, 403, 405, 406, 429, 451, 503}


def download(url):
    with urllib.request.urlopen(urllib.request.Request(url, headers=HEADERS), timeout=25) as r:
        return r.read()


def discover(url):
    """Finds the feed a site's home page advertises, for feeds that moved."""
    parts = urllib.parse.urlsplit(url)
    page = download(f"{parts.scheme}://{parts.netloc}/").decode("utf-8", "replace")
    for tag in LINK.findall(page):
        low = tag.lower()
        if "alternate" in low and ("application/rss+xml" in low or "application/atom+xml" in low):
            m = HREF.search(tag)
            if m:
                return urllib.parse.urljoin(url, html.unescape(m.group(1)))
    return None


def fetch(s):
    url = feed_url(s)
    try:
        parsed = feedparser.parse(download(url))
        if not parsed.entries:
            raise ValueError("no entries")
    except Exception as ex:  # noqa: BLE001
        if getattr(ex, "code", None) in BLOCKED or s.get("type", "rss") != "rss":
            raise
        moved = discover(url)
        if not moved or moved == url:
            raise
        parsed = feedparser.parse(download(moved))
        if not parsed.entries:
            raise
        s["moved_to"] = moved
    cutoff = dt.datetime.now(dt.timezone.utc) - dt.timedelta(days=MAX_AGE_DAYS)
    items = []
    for e in parsed.entries[:40]:
        title = clean(e.get("title"))
        link = (e.get("link") or "").strip()
        if not title or not link.startswith("http"):
            continue
        published = when(e)
        if published and published < cutoff:
            continue
        raw = e.get("summary") or ""
        if not raw and e.get("content"):
            raw = e["content"][0].get("value", "")
        item = {"s": s["id"], "t": title, "l": link, "d": excerpt(clean(raw), title)}
        img = image(e, raw)
        if img:
            item["i"] = img
        if published:
            item["p"] = published.strftime("%Y-%m-%dT%H:%M:%SZ")
        items.append(item)
        if len(items) >= PER_SOURCE:
            break
    return items


def main(feeds_path, prev_path, out_path):
    sources = json.load(open(feeds_path, encoding="utf-8"))["sources"]
    try:
        prev = json.load(open(prev_path, encoding="utf-8"))
    except Exception:
        prev = {}
    prev_health = prev.get("health", {})
    items, health = [], {}
    with concurrent.futures.ThreadPoolExecutor(max_workers=8) as pool:
        futures = {pool.submit(fetch, s): s for s in sources}
        for f in concurrent.futures.as_completed(futures):
            s = futures[f]
            try:
                got = f.result()
                items.extend(got)
                health[s["id"]] = {"fails": 0, "n": len(got)}
                if s.get("moved_to"):
                    health[s["id"]]["moved_to"] = s["moved_to"]
            except Exception as ex:  # noqa: BLE001 - any failure counts
                code = getattr(ex, "code", None)
                if code in BLOCKED:
                    # Refused to servers only: phones read it directly.
                    health[s["id"]] = {"fails": 0, "n": 0, "blocked": True, "error": str(ex)[:120]}
                    continue
                fails = prev_health.get(s["id"], {}).get("fails", 0) + 1
                health[s["id"]] = {"fails": fails, "n": 0, "error": str(ex)[:120]}
    items.sort(key=lambda i: i.get("p", ""), reverse=True)
    dead = sorted(i for i, h in health.items() if h["fails"] >= DEAD_AFTER)
    blocked = sorted(i for i, h in health.items() if h.get("blocked"))
    out = {
        "updated": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "items": items,
        "dead": dead,
        "direct": blocked,
        "health": health,
    }
    json.dump(out, open(out_path, "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))
    ok = sum(1 for h in health.values() if h["fails"] == 0)
    print(f"{len(items)} stories from {ok - len(blocked)}/{len(sources)} sources; read on phones: {', '.join(blocked) or 'none'}; hidden: {', '.join(dead) or 'none'}")
    for sid, h in sorted(health.items()):
        if h.get("moved_to"):
            print(f"  MOVED {sid}: {h['moved_to']}")
        if h["fails"]:
            print(f"  FAIL {sid}: {h.get('error')}")
        elif h["n"] == 0 and not h.get("blocked"):
            print(f"  EMPTY {sid} (no stories in the last {MAX_AGE_DAYS} days)")


if __name__ == "__main__":
    main(*sys.argv[1:4])
