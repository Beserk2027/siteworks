import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:globeline/home.dart' show categories;
import 'package:globeline/model.dart';
import 'package:globeline/strings.dart';

const rss = '''<?xml version="1.0"?>
<rss version="2.0" xmlns:media="http://search.yahoo.com/mrss/"><channel><title>Demo</title>
<item><title><![CDATA[Dubai Metro &amp; tram extend hours]]></title><link>https://ex.com/a</link>
<description><![CDATA[<p><img src="https://ex.com/a.jpg"/>The RTA said <b>services</b> will run later.</p>]]></description>
<pubDate>Sat, 19 Dec 2026 10:30:00 +0400</pubDate></item>
<item><title>Second</title><link>https://ex.com/b</link><media:thumbnail url="https://ex.com/b.jpg"/>
<pubDate>Sat, 19 Dec 2026 06:00:00 GMT</pubDate></item>
<item><title></title><link>https://ex.com/c</link></item>
</channel></rss>''';

const atom = '''<?xml version="1.0" encoding="UTF-8"?>
<feed xmlns="http://www.w3.org/2005/Atom" xmlns:media="http://search.yahoo.com/mrss/" xmlns:yt="http://www.youtube.com/xml/schemas/2015">
<title>Channel</title>
<entry><title>Video one</title><link rel="alternate" href="https://www.youtube.com/watch?v=1"/>
<published>2026-12-18T08:00:00+00:00</published>
<media:group><media:thumbnail url="https://i.ytimg.com/1.jpg"/><media:description>About the video</media:description></media:group></entry>
</feed>''';

const rdf = '''<?xml version="1.0"?>
<rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#" xmlns="http://purl.org/rss/1.0/" xmlns:dc="http://purl.org/dc/elements/1.1/">
<channel><title>DW</title></channel>
<item><title>خبر عاجل</title><link>https://dw.com/ar/1</link><description>نص</description><dc:date>2026-12-19T09:00:00Z</dc:date></item>
</rdf:RDF>''';

void main() {
  test('RSS 2.0: entities, images, time zones, items without titles skipped', () {
    final items = parseFeed(rss, 's');
    expect(items.length, 2);
    expect(items[0].title, 'Dubai Metro & tram extend hours');
    expect(items[0].summary, 'The RTA said services will run later.');
    expect(items[0].image, 'https://ex.com/a.jpg');
    expect(items[0].published, DateTime.utc(2026, 12, 19, 6, 30));
    expect(items[1].image, 'https://ex.com/b.jpg');
    expect(items[1].published, DateTime.utc(2026, 12, 19, 6));
  });

  test('Atom (YouTube) and RDF', () {
    final a = parseFeed(atom, 'y').single;
    expect(a.link, 'https://www.youtube.com/watch?v=1');
    expect(a.image, 'https://i.ytimg.com/1.jpg');
    expect(a.summary, 'About the video');
    expect(a.published, DateTime.utc(2026, 12, 18, 8));
    final r = parseFeed(rdf, 'd').single;
    expect(r.title, 'خبر عاجل');
    expect(r.published, DateTime.utc(2026, 12, 19, 9));
  });

  test('broken XML gives no items', () => expect(parseFeed('<html>nope', 's'), isEmpty));

  test('excerpts are short and cut on a word', () {
    final long = List.filled(100, 'word').join(' ');
    final e = excerpt(long, 't');
    expect(e.length, lessThanOrEqualTo(excerptLength + 1));
    expect(e.endsWith('…'), isTrue);
    expect(excerpt('Same', 'Same'), '');
  });

  test('detects the kind of source typed in', () {
    expect(detectSource('https://www.youtube.com/channel/UCNye-wNBqNL5ZzHSJj3l8Bg')?.type, SourceType.youtube);
    expect(detectSource('youtube.com/@aljazeeraenglish')?.url, 'https://youtube.com/@aljazeeraenglish');
    expect(detectSource('https://bsky.app/profile/nasa.gov')?.url, 'nasa.gov');
    expect(detectSource('@someone.bsky.social')?.type, SourceType.bluesky);
    expect(detectSource('@user@mastodon.social')?.url, '@user@mastodon.social');
    expect(detectSource('https://mastodon.social/@user')?.url, '@user@mastodon.social');
    expect(detectSource('gulfnews.com')?.url, 'https://gulfnews.com');
    expect(detectSource('hello world'), isNull);
  });

  test('feed addresses per source type', () {
    expect(Source(id: 'a', name: '', type: SourceType.mastodon, url: '@user@mastodon.social').feedUrl,
        'https://mastodon.social/@user.rss');
    expect(Source(id: 'a', name: '', type: SourceType.bluesky, url: 'nasa.gov').feedUrl, 'https://bsky.app/profile/nasa.gov/rss');
    expect(Source(id: 'a', name: '', type: SourceType.youtube, url: 'UC1').feedUrl, contains('channel_id=UC1'));
  });

  test('finds feeds and channel ids in pages', () {
    expect(discoverFeed('<link rel="alternate" type="application/rss+xml" href="/feed/">', Uri.parse('https://ex.com/news')),
        'https://ex.com/feed/');
    expect(youtubeChannelId('..."externalId":"UCNye-wNBqNL5ZzHSJj3l8Bg"...'), 'UCNye-wNBqNL5ZzHSJj3l8Bg');
  });

  test('groups the same story from different outlets', () {
    final t = DateTime.utc(2026, 12, 19);
    final items = [
      FeedItem(sourceId: 'a', title: 'UAE announces new visa rules for remote workers', link: '1', published: t),
      FeedItem(sourceId: 'b', title: 'New UAE visa rules: what remote workers need to know', link: '2', published: t),
      FeedItem(sourceId: 'c', title: 'Oil prices climb as OPEC meets', link: '3', published: t),
      FeedItem(sourceId: 'a', title: 'UAE visa rules for remote workers explained', link: '4', published: t),
      FeedItem(sourceId: 'd', title: 'الإمارات تعلن قواعد جديدة للتأشيرات', link: '5', published: t),
      FeedItem(sourceId: 'e', title: 'قواعد جديدة للتأشيرات في الإمارات', link: '6', published: t),
    ];
    final s = topStories(items);
    expect(s.length, 2);
    expect(s.every((x) => x.outlets == 2), isTrue);
  });

  test('merge removes duplicates and muted words, newest first', () {
    final items = mergeItems([
      FeedItem(sourceId: 'a', title: 'Old', link: '1', published: DateTime.utc(2026, 1, 1)),
      FeedItem(sourceId: 'a', title: 'New', link: '2', published: DateTime.utc(2026, 2, 1)),
      FeedItem(sourceId: 'b', title: 'New copy', link: '2', published: DateTime.utc(2026, 2, 1)),
      FeedItem(sourceId: 'a', title: 'Football result', link: '3', published: DateTime.utc(2026, 3, 1)),
    ], muted: ['football']);
    expect(items.map((i) => i.title), ['New', 'Old']);
  });

  test('social profile links', () {
    expect(platformById('x').profileUrl('@siteworks'), 'https://x.com/siteworks');
    expect(platformById('tiktok').profileUrl('siteworks'), 'https://www.tiktok.com/@siteworks');
    expect(platformById('tiktok').profileUrl('@siteworks'), 'https://www.tiktok.com/@siteworks');
    expect(platformById('instagram').profileUrl('https://instagram.com/a'), 'https://instagram.com/a');
    expect(platformById('facebook').profileUrl('bbcnews'), 'https://www.facebook.com/bbcnews');
    expect(platformById('reddit').profileUrl('r/worldnews'), 'https://www.reddit.com/r/worldnews');
    expect(platformById('reddit').profileUrl('u/someone'), 'https://www.reddit.com/user/someone');
    expect(platformById('mastodon').profileUrl('@user@mastodon.social'), 'https://mastodon.social/@user');
    expect(platformById('tumblr').profileUrl('nasa'), 'https://nasa.tumblr.com');
  });

  test('user names are cleaned from links and @', () {
    expect(platformById('x').cleanUser('https://x.com/BBCWorld'), 'BBCWorld');
    expect(platformById('youtube').cleanUser('https://www.youtube.com/@BBCNews'), 'BBCNews');
    expect(platformById('substack').cleanUser('https://example.substack.com/'), 'example');
    expect(platformById('mastodon').cleanUser('https://mastodon.social/@user'), 'user@mastodon.social');
  });

  test('open networks bring posts into the feed', () {
    expect(detectSource(platformById('bluesky').feedInput('nasa.gov')!)?.url, 'nasa.gov');
    expect(detectSource(platformById('bluesky').feedInput('someone')!)?.url, 'someone.bsky.social');
    expect(detectSource(platformById('mastodon').feedInput('@user@mastodon.social')!)?.type, SourceType.mastodon);
    expect(detectSource(platformById('youtube').feedInput('@BBCNews')!)?.type, SourceType.youtube);
    expect(detectSource(platformById('tumblr').feedInput('nasa')!)?.url, 'https://nasa.tumblr.com/rss');
    expect(detectSource(platformById('medium').feedInput('@someone')!)?.url, 'https://medium.com/feed/@someone');
    for (final id in ['x', 'facebook', 'instagram', 'tiktok', 'snapchat']) {
      expect(platformById(id).feedable, isFalse, reason: id);
    }
  });

  test('every network has a unique id and the big ones are there', () {
    final ids = platforms.map((p) => p.id).toList();
    expect(ids.toSet().length, ids.length);
    for (final id in ['x', 'facebook', 'instagram', 'tiktok', 'youtube', 'snapchat', 'whatsapp', 'telegram', 'linkedin', 'threads', 'pinterest', 'reddit']) {
      expect(ids, contains(id));
    }
  });

  test('built-in source list is valid', () {
    final j = jsonDecode(File('assets/feeds.json').readAsStringSync()) as Map<String, dynamic>;
    final sources = (j['sources'] as List).cast<Map<String, dynamic>>();
    final ids = <String>{};
    for (final s in sources) {
      expect(ids.add(s['id'] as String), isTrue, reason: 'duplicate ${s['id']}');
      expect(categories, contains(s['cat']), reason: s['id'] as String);
      expect(languageNames.keys, contains(s['lang']), reason: s['id'] as String);
      expect(SourceType.values.map((t) => t.name), contains(s['type']));
    }
    expect(sources.where((s) => s['on'] == true && s['lang'] == 'ar'), isNotEmpty);
    expect(sources.where((s) => s['on'] == true && s['lang'] == 'en'), isNotEmpty);
    for (final a in (j['social_suggestions'] as List).cast<Map<String, dynamic>>()) {
      expect(platforms.map((p) => p.id), contains(a['p']), reason: '${a['u']}');
      expect(languageNames.keys, contains(a['lang']));
    }
  });
}
