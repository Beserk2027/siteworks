import 'package:site_core/site_core.dart';
import 'package:xml/xml.dart';

/// Kinds of source the app can read. Every one is read through a public feed
/// that the platform offers for this purpose, so no scraping and no paid API.
enum SourceType { rss, youtube, bluesky, mastodon }

class Source {
  Source({
    required this.id,
    required this.name,
    required this.type,
    required this.url,
    this.lang = 'en',
    this.cat = 'mine',
    this.on = true,
    this.custom = false,
  });

  final String id;
  final String name;
  final SourceType type;

  /// Feed address, YouTube channel id, Bluesky handle or @user@server.
  final String url;
  final String lang;
  final String cat;
  bool on;
  final bool custom;

  /// The address of the feed that is actually downloaded.
  String get feedUrl => switch (type) {
        SourceType.rss => url,
        SourceType.youtube => 'https://www.youtube.com/feeds/videos.xml?channel_id=$url',
        SourceType.bluesky => 'https://bsky.app/profile/$url/rss',
        SourceType.mastodon => _mastodonRss(url),
      };

  static String _mastodonRss(String handle) {
    final h = handle.startsWith('@') ? handle.substring(1) : handle;
    final at = h.indexOf('@');
    if (at < 0) return h;
    return 'https://${h.substring(at + 1)}/@${h.substring(0, at)}.rss';
  }

  factory Source.fromJson(Map<String, dynamic> j, {bool custom = false}) => Source(
        id: j['id'] as String,
        name: j['name'] as String? ?? j['id'] as String,
        type: SourceType.values.firstWhere((t) => t.name == j['type'], orElse: () => SourceType.rss),
        url: j['url'] as String,
        lang: j['lang'] as String? ?? 'en',
        cat: j['cat'] as String? ?? (custom ? 'mine' : 'world'),
        on: j['on'] as bool? ?? true,
        custom: custom || (j['custom'] as bool? ?? false),
      );

  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'type': type.name, 'url': url,
        'lang': lang, 'cat': cat, 'on': on, 'custom': custom,
      };
}

class FeedItem {
  FeedItem({
    required this.sourceId,
    required this.title,
    required this.link,
    this.summary = '',
    this.image,
    this.published,
  });

  final String sourceId;
  final String title;
  final String link;
  final String summary;
  final String? image;
  final DateTime? published;

  factory FeedItem.fromJson(Map<String, dynamic> j) => FeedItem(
        sourceId: j['s'] as String,
        title: j['t'] as String? ?? '',
        link: j['l'] as String? ?? '',
        summary: j['d'] as String? ?? '',
        image: j['i'] as String?,
        published: j['p'] == null ? null : DateTime.tryParse(j['p'] as String),
      );

  Map<String, dynamic> toJson() => {
        's': sourceId, 't': title, 'l': link, 'd': summary,
        if (image != null) 'i': image,
        if (published != null) 'p': published!.toUtc().toIso8601String(),
      };
}

/// Longest excerpt kept from a story. The app shows headlines and a short
/// excerpt only, and sends readers to the publisher for the full story.
const excerptLength = 220;

/// Reads RSS 2.0, RSS 1.0 (RDF) and Atom. Returns at most [limit] items.
List<FeedItem> parseFeed(String body, String sourceId, {int limit = 30}) {
  final XmlDocument doc;
  try {
    doc = XmlDocument.parse(body);
  } catch (_) {
    return [];
  }
  final out = <FeedItem>[];
  final entries = [
    ...doc.descendants.whereType<XmlElement>().where((e) => e.localName == 'item' || e.localName == 'entry'),
  ];
  for (final e in entries.take(limit)) {
    final title = cleanText(_child(e, 'title')?.innerText ?? '');
    if (title.isEmpty) continue;
    final link = _link(e);
    if (link.isEmpty) continue;
    final rawSummary = _child(e, 'description')?.innerText ??
        _child(e, 'summary')?.innerText ??
        _child(e, 'encoded')?.innerText ??
        _mediaDescription(e) ??
        _child(e, 'content')?.innerText ??
        '';
    out.add(FeedItem(
      sourceId: sourceId,
      title: title,
      link: link,
      summary: excerpt(cleanText(rawSummary), title),
      image: _image(e, rawSummary),
      published: parseDate(_child(e, 'pubDate')?.innerText ??
          _child(e, 'published')?.innerText ??
          _child(e, 'updated')?.innerText ??
          _child(e, 'date')?.innerText),
    ));
  }
  return out;
}

XmlElement? _child(XmlElement e, String local) {
  for (final c in e.childElements) {
    if (c.localName == local) return c;
  }
  return null;
}

String _link(XmlElement e) {
  for (final c in e.childElements.where((c) => c.localName == 'link')) {
    final href = c.getAttribute('href');
    final rel = c.getAttribute('rel');
    if (href != null && (rel == null || rel == 'alternate')) return href.trim();
    if (href == null && c.innerText.trim().isNotEmpty) return c.innerText.trim();
  }
  final guid = _child(e, 'guid')?.innerText.trim() ?? '';
  return guid.startsWith('http') ? guid : '';
}

String? _mediaDescription(XmlElement e) {
  for (final d in e.descendants.whereType<XmlElement>()) {
    if (d.localName == 'description' && d.namespacePrefix == 'media') return d.innerText;
  }
  return null;
}

final _imgTag = RegExp(r'''<img[^>]+src=["']([^"']+)["']''', caseSensitive: false);

String? _image(XmlElement e, String rawSummary) {
  for (final d in e.descendants.whereType<XmlElement>()) {
    final n = d.localName;
    if ((n == 'thumbnail' || n == 'content') && d.getAttribute('url') != null) {
      final type = d.getAttribute('type') ?? d.getAttribute('medium') ?? 'image';
      if (type.startsWith('image') || n == 'thumbnail') return d.getAttribute('url');
    }
    if (n == 'enclosure' && (d.getAttribute('type') ?? '').startsWith('image')) {
      return d.getAttribute('url');
    }
  }
  final m = _imgTag.firstMatch(rawSummary);
  final src = m?.group(1);
  return src != null && src.startsWith('http') ? src : null;
}

final _tags = RegExp(r'<[^>]*>');
final _space = RegExp(r'\s+');
const _entities = {
  '&amp;': '&', '&lt;': '<', '&gt;': '>', '&quot;': '"', '&#39;': "'", '&apos;': "'",
  '&nbsp;': ' ', '&#8217;': '’', '&#8216;': '‘', '&#8220;': '“', '&#8221;': '”',
  '&#8211;': '–', '&#8212;': '—', '&hellip;': '…', '&#8230;': '…',
};
final _numEntity = RegExp(r'&#(x?[0-9a-fA-F]+);');

/// Removes HTML tags and entities and squeezes white space.
String cleanText(String s) {
  var t = s.replaceAll(_tags, ' ');
  _entities.forEach((k, v) => t = t.replaceAll(k, v));
  t = t.replaceAllMapped(_numEntity, (m) {
    final g = m.group(1)!;
    final code = g.startsWith('x') ? int.tryParse(g.substring(1), radix: 16) : int.tryParse(g);
    return code == null ? m.group(0)! : String.fromCharCode(code);
  });
  return t.replaceAll(_space, ' ').trim();
}

/// A short excerpt, cut on a word boundary. Empty if it only repeats the title.
String excerpt(String text, String title) {
  if (text.isEmpty || text == title) return '';
  if (text.length <= excerptLength) return text;
  final cut = text.substring(0, excerptLength);
  final sp = cut.lastIndexOf(' ');
  return '${sp > 80 ? cut.substring(0, sp) : cut}…';
}

const _months = {
  'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
  'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
};
final _rfc822 = RegExp(r'(\d{1,2})\s+([A-Za-z]{3})[a-z]*\s+(\d{2,4})\s+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*([+-]\d{4}|[A-Z]{1,4})?');

/// Parses ISO 8601 (Atom) and RFC 822 (RSS) dates, returned in UTC.
DateTime? parseDate(String? s) {
  if (s == null) return null;
  final t = s.trim();
  if (t.isEmpty) return null;
  final iso = DateTime.tryParse(t);
  if (iso != null) return iso.toUtc();
  final m = _rfc822.firstMatch(t);
  if (m == null) return null;
  final month = _months[m.group(2)!.toLowerCase()];
  if (month == null) return null;
  var year = int.parse(m.group(3)!);
  if (year < 100) year += 2000;
  var d = DateTime.utc(year, month, int.parse(m.group(1)!), int.parse(m.group(4)!),
      int.parse(m.group(5)!), int.tryParse(m.group(6) ?? '') ?? 0);
  final z = m.group(7);
  if (z != null && (z.startsWith('+') || z.startsWith('-'))) {
    final sign = z.startsWith('-') ? -1 : 1;
    final mins = int.parse(z.substring(1, 3)) * 60 + int.parse(z.substring(3, 5));
    d = d.subtract(Duration(minutes: sign * mins));
  }
  return d;
}

/// Works out what the user typed when adding a source: a YouTube channel
/// link, a Bluesky profile or handle, a Mastodon handle, or a website / feed.
/// Returns null when it cannot tell.
({SourceType type, String url})? detectSource(String input) {
  var s = input.trim();
  if (s.isEmpty) return null;
  final yt = RegExp(r'youtube\.com/channel/(UC[\w-]{22})').firstMatch(s) ?? RegExp(r'^(UC[\w-]{22})$').firstMatch(s);
  if (yt != null) return (type: SourceType.youtube, url: yt.group(1)!);
  if (s.contains('youtube.com/@') || s.contains('youtube.com/c/') || s.contains('youtube.com/user/')) {
    return (type: SourceType.youtube, url: s.startsWith('http') ? s : 'https://$s');
  }
  final bsky = RegExp(r'bsky\.app/profile/([^/?#]+)').firstMatch(s);
  if (bsky != null) return (type: SourceType.bluesky, url: bsky.group(1)!);
  if (s.endsWith('.bsky.social') && !s.contains('/')) {
    return (type: SourceType.bluesky, url: s.startsWith('@') ? s.substring(1) : s);
  }
  final masto = RegExp(r'^@?([\w.]+)@([\w.-]+\.[a-z]{2,})$', caseSensitive: false).firstMatch(s);
  if (masto != null) return (type: SourceType.mastodon, url: '@${masto.group(1)}@${masto.group(2)}');
  final mastoUrl = RegExp(r'^https?://([\w.-]+)/@([\w.]+)/?$').firstMatch(s);
  if (mastoUrl != null) return (type: SourceType.mastodon, url: '@${mastoUrl.group(2)}@${mastoUrl.group(1)}');
  if (!s.contains('.') || s.contains(' ')) return null;
  if (!s.startsWith('http')) s = 'https://$s';
  return (type: SourceType.rss, url: s);
}

/// Finds the channel id in a YouTube channel page.
String? youtubeChannelId(String html) =>
    RegExp(r'"(?:channelId|externalId)":"(UC[\w-]{22})"').firstMatch(html)?.group(1) ??
    RegExp(r'channel_id=(UC[\w-]{22})').firstMatch(html)?.group(1);

/// Finds the feed advertised by a web page (<link rel="alternate" ...>).
String? discoverFeed(String html, Uri page) {
  final links = RegExp(r'<link[^>]+>', caseSensitive: false).allMatches(html);
  for (final m in links) {
    final tag = m.group(0)!;
    final lower = tag.toLowerCase();
    if (!lower.contains('alternate')) continue;
    if (!lower.contains('application/rss+xml') && !lower.contains('application/atom+xml')) continue;
    final href = RegExp(r'''href=["']([^"']+)["']''', caseSensitive: false).firstMatch(tag)?.group(1);
    if (href != null) return page.resolve(href.replaceAll('&amp;', '&')).toString();
  }
  return null;
}

/// True when the text looks like a feed rather than a web page.
bool looksLikeFeed(String body) {
  final head = body.length > 600 ? body.substring(0, 600) : body;
  return head.contains('<rss') || head.contains('<feed') || head.contains('<rdf:RDF');
}

// ---------------------------------------------------------------------------
// Stories covered by several outlets.

const _stop = {
  'the', 'a', 'an', 'of', 'to', 'in', 'on', 'for', 'and', 'or', 'at', 'by', 'with', 'from', 'as', 'is',
  'are', 'was', 'be', 'has', 'have', 'after', 'over', 'new', 'says', 'said', 'its', 'his', 'her', 'their',
  'into', 'about', 'more', 'than', 'how', 'why', 'what', 'who', 'will', 'can', 'not', 'but', 'up', 'out',
  'في', 'من', 'على', 'إلى', 'الى', 'عن', 'مع', 'أن', 'ان', 'هذا', 'هذه', 'التي', 'الذي', 'بعد', 'قبل',
  'خلال', 'حول', 'او', 'أو', 'ما', 'لا', 'كما', 'بين', 'منذ', 'عند', 'قد', 'تم', 'كل', 'ذلك',
};
final _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

/// Words that carry meaning in a headline, lower-cased. Arabic "al-" and
/// "wa-" prefixes are removed so the same name matches across outlets.
Set<String> keywords(String title) {
  final out = <String>{};
  for (final m in _word.allMatches(title.toLowerCase())) {
    var w = m.group(0)!;
    if (w.length > 4 && (w.startsWith('وال') || w.startsWith('بال'))) w = w.substring(3);
    if (w.length > 3 && w.startsWith('ال')) w = w.substring(2);
    if (w.length < 3 || _stop.contains(w)) continue;
    out.add(w);
  }
  return out;
}

double similarity(Set<String> a, Set<String> b) {
  if (a.isEmpty || b.isEmpty) return 0;
  final common = a.intersection(b).length;
  return common / (a.length < b.length ? a.length : b.length);
}

class Story {
  Story(this.items);
  final List<FeedItem> items;
  FeedItem get lead => items.first;
  int get outlets => items.map((i) => i.sourceId).toSet().length;
}

/// Groups headlines from different sources that are about the same story.
/// Only stories covered by at least [minOutlets] sources are returned, most
/// covered first.
List<Story> topStories(List<FeedItem> items, {int minOutlets = 2, double threshold = 0.5}) {
  final groups = <(Set<String>, List<FeedItem>)>[];
  for (final it in items) {
    final k = keywords(it.title);
    if (k.length < 2) continue;
    (Set<String>, List<FeedItem>)? best;
    var bestScore = 0.0;
    for (final g in groups) {
      final sc = similarity(k, g.$1);
      if (sc > bestScore) {
        bestScore = sc;
        best = g;
      }
    }
    if (best != null && bestScore >= threshold && common(k, best.$1) >= 2) {
      if (!best.$2.any((x) => x.sourceId == it.sourceId)) best.$2.add(it);
    } else {
      groups.add((k, [it]));
    }
  }
  final stories = [for (final g in groups) Story(g.$2)]..removeWhere((s) => s.outlets < minOutlets);
  stories.sort((a, b) {
    final c = b.outlets.compareTo(a.outlets);
    if (c != 0) return c;
    return (b.lead.published ?? DateTime(2000)).compareTo(a.lead.published ?? DateTime(2000));
  });
  return stories;
}

int common(Set<String> a, Set<String> b) => a.intersection(b).length;

/// Newest first, one copy of each link, muted words removed.
List<FeedItem> mergeItems(Iterable<FeedItem> items, {Iterable<String> muted = const []}) {
  final seen = <String>{};
  final mutedLower = [for (final m in muted) if (m.trim().isNotEmpty) m.trim().toLowerCase()];
  final out = <FeedItem>[];
  for (final it in items) {
    if (!seen.add(it.link)) continue;
    final text = '${it.title} ${it.summary}'.toLowerCase();
    if (mutedLower.any(text.contains)) continue;
    out.add(it);
  }
  out.sort((a, b) => (b.published ?? DateTime(2000)).compareTo(a.published ?? DateTime(2000)));
  return out;
}

// ---------------------------------------------------------------------------
// Social networks. X (Twitter), Facebook, Instagram, TikTok and most others
// only let outside apps read posts through paid or owner-only APIs, so the app
// opens them in their own apps. Networks with public feeds (Bluesky, Mastodon,
// YouTube, Tumblr, Substack, Medium) can also bring posts into the feed.

class SocialPlatform {
  const SocialPlatform(this.id, this.name, this.pattern, this.home, this.color,
      {this.nameAr, this.hint = 'username', this.feed, this.dark = false});
  final String id;
  final String name;
  final String? nameAr;

  /// Profile address with {u} for the user name.
  final String pattern;

  /// Where the platform's tile goes: its app, or its website if not installed.
  final String home;
  final int color;

  /// What to type, shown as a hint.
  final String hint;

  /// What to give [detectSource] so posts can appear in the feed; {u} is the
  /// user name. Null when the platform has no public feed.
  final String? feed;

  /// Light brand colour that needs dark text.
  final bool dark;

  bool get feedable => feed != null;

  String get label => pick(name, nameAr ?? '');

  /// The user name without @, profile links reduced to the name.
  String cleanUser(String user) {
    var u = user.trim();
    if (u.startsWith('http')) {
      final uri = Uri.tryParse(u);
      if (uri == null) return u;
      if (id == 'tumblr' || id == 'substack') return uri.host.split('.').first;
      final segs = uri.pathSegments.where((x) => x.isNotEmpty).toList();
      if (id == 'mastodon' && segs.isNotEmpty) return '${segs.last.replaceFirst('@', '')}@${uri.host}';
      if (id == 'reddit' && segs.length >= 2) return segs[0] == 'r' ? 'r/${segs[1]}' : segs[1];
      if (segs.isEmpty) return u;
      u = segs.last == 'channel' && segs.length > 1 ? segs[segs.length - 2] : segs.last;
    }
    while (u.startsWith('@')) {
      u = u.substring(1);
    }
    if (id == 'reddit' && u.startsWith('u/')) u = u.substring(2);
    return u;
  }

  String profileUrl(String user) {
    final raw = user.trim();
    if (raw.startsWith('http')) return raw;
    final u = cleanUser(raw);
    if (id == 'mastodon') {
      final at = u.indexOf('@');
      return at < 0 ? 'https://mastodon.social/@$u' : 'https://${u.substring(at + 1)}/@${u.substring(0, at)}';
    }
    if (id == 'reddit') return u.startsWith('r/') ? 'https://www.reddit.com/$u' : 'https://www.reddit.com/user/$u';
    return pattern.replaceAll('{u}', u);
  }

  /// Input for [detectSource] that brings this account's posts into the feed.
  String? feedInput(String user) {
    if (feed == null) return null;
    final u = cleanUser(user);
    if (id == 'mastodon') return u.contains('@') ? '@$u' : '@$u@mastodon.social';
    if (id == 'bluesky') return 'https://bsky.app/profile/${u.contains('.') ? u : '$u.bsky.social'}';
    return feed!.replaceAll('{u}', u);
  }
}

const platforms = [
  SocialPlatform('x', 'X (Twitter)', 'https://x.com/{u}', 'https://x.com', 0xFF000000, nameAr: 'إكس (تويتر)'),
  SocialPlatform('facebook', 'Facebook', 'https://www.facebook.com/{u}', 'https://www.facebook.com', 0xFF1877F2, nameAr: 'فيسبوك', hint: 'page'),
  SocialPlatform('instagram', 'Instagram', 'https://www.instagram.com/{u}', 'https://www.instagram.com', 0xFFE1306C, nameAr: 'إنستغرام'),
  SocialPlatform('tiktok', 'TikTok', 'https://www.tiktok.com/@{u}', 'https://www.tiktok.com', 0xFF111111, nameAr: 'تيك توك'),
  SocialPlatform('youtube', 'YouTube', 'https://www.youtube.com/@{u}', 'https://www.youtube.com', 0xFFFF0000, nameAr: 'يوتيوب', hint: 'channel', feed: 'https://www.youtube.com/@{u}'),
  SocialPlatform('snapchat', 'Snapchat', 'https://www.snapchat.com/add/{u}', 'https://www.snapchat.com', 0xFFFFFC00, nameAr: 'سناب شات', dark: true),
  SocialPlatform('whatsapp', 'WhatsApp', 'https://whatsapp.com/channel/{u}', 'https://www.whatsapp.com/channel', 0xFF25D366, nameAr: 'واتساب', hint: 'channel_link'),
  SocialPlatform('telegram', 'Telegram', 'https://t.me/{u}', 'https://t.me', 0xFF229ED9, nameAr: 'تيليغرام', hint: 'channel'),
  SocialPlatform('threads', 'Threads', 'https://www.threads.net/@{u}', 'https://www.threads.net', 0xFF101010, nameAr: 'ثريدز'),
  SocialPlatform('linkedin', 'LinkedIn', 'https://www.linkedin.com/in/{u}', 'https://www.linkedin.com', 0xFF0A66C2, nameAr: 'لينكدإن', hint: 'profile_link'),
  SocialPlatform('pinterest', 'Pinterest', 'https://www.pinterest.com/{u}', 'https://www.pinterest.com', 0xFFE60023, nameAr: 'بنترست'),
  SocialPlatform('reddit', 'Reddit', 'https://www.reddit.com/user/{u}', 'https://www.reddit.com', 0xFFFF4500, nameAr: 'ريديت', hint: 'reddit'),
  SocialPlatform('bluesky', 'Bluesky', 'https://bsky.app/profile/{u}', 'https://bsky.app', 0xFF1185FE, hint: 'handle', feed: '{u}'),
  SocialPlatform('mastodon', 'Mastodon', 'https://mastodon.social/@{u}', 'https://joinmastodon.org', 0xFF6364FF, nameAr: 'ماستودون', hint: 'mastodon', feed: '{u}'),
  SocialPlatform('twitch', 'Twitch', 'https://www.twitch.tv/{u}', 'https://www.twitch.tv', 0xFF9146FF, nameAr: 'تويتش'),
  SocialPlatform('kick', 'Kick', 'https://kick.com/{u}', 'https://kick.com', 0xFF53FC18, nameAr: 'كيك', dark: true),
  SocialPlatform('discord', 'Discord', 'https://discord.gg/{u}', 'https://discord.com/app', 0xFF5865F2, nameAr: 'ديسكورد', hint: 'invite'),
  SocialPlatform('tumblr', 'Tumblr', 'https://{u}.tumblr.com', 'https://www.tumblr.com', 0xFF36465D, nameAr: 'تمبلر', hint: 'blog', feed: 'https://{u}.tumblr.com/rss'),
  SocialPlatform('substack', 'Substack', 'https://{u}.substack.com', 'https://substack.com', 0xFFFF6719, nameAr: 'سبستاك', hint: 'blog', feed: 'https://{u}.substack.com/feed'),
  SocialPlatform('medium', 'Medium', 'https://medium.com/@{u}', 'https://medium.com', 0xFF000000, nameAr: 'ميديوم', feed: 'https://medium.com/feed/@{u}'),
];

SocialPlatform platformById(String id) => platforms.firstWhere((p) => p.id == id, orElse: () => platforms.first);
