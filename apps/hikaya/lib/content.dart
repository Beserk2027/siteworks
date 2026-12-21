/// Catalog model for Hikaya. The catalog is a JSON file on the free website
/// (site/config/dramas.json), written by the submission bot, so new series
/// appear without an app update.
library;

const genres = <String, (String, String)>{
  'romance': ('Romance', 'رومانسي'),
  'revenge': ('Revenge', 'انتقام'),
  'fantasy': ('Fantasy', 'خيال'),
  'thriller': ('Thriller', 'إثارة'),
  'mystery': ('Mystery', 'غموض'),
  'comedy': ('Comedy', 'كوميدي'),
  'family': ('Family', 'عائلي'),
  'scifi': ('Sci-fi', 'خيال علمي'),
  'horror': ('Horror', 'رعب'),
  'history': ('Historical', 'تاريخي'),
  'action': ('Action', 'أكشن'),
  'kids': ('Kids', 'أطفال'),
};

class Episode {
  const Episode(this.title, this.youtube);
  final String title;
  final String youtube;
  factory Episode.fromJson(Map<String, dynamic> j) =>
      Episode((j['title'] ?? '') as String, (j['youtube'] ?? '') as String);
}

class Series {
  const Series({
    required this.id,
    required this.title,
    this.titleAr = '',
    this.synopsis = '',
    this.synopsisAr = '',
    this.creator = '',
    this.creatorUrl = '',
    this.genres = const [],
    this.language = 'en',
    this.mature = false,
    this.trailer = '',
    this.free = const [],
    this.episodes = 0,
    this.price = '',
    this.buyUrl = '',
    this.added = '',
    this.featured = false,
    this.tools = '',
  });

  final String id, title, titleAr, synopsis, synopsisAr, creator, creatorUrl;
  final List<String> genres;
  final String language; // spoken language of the series: en, ar, other
  final bool mature;
  final String trailer; // YouTube video id
  final List<Episode> free;
  final int episodes; // total episodes, free + paid
  final String price; // as shown by the creator, e.g. "$4.99"
  final String buyUrl; // creator's checkout, carrying our partner tag
  final String added; // yyyy-mm-dd
  final bool featured;
  final String tools; // AI tools used, as declared by the creator

  factory Series.fromJson(Map<String, dynamic> j) => Series(
        id: '${j['id']}',
        title: (j['title'] ?? '') as String,
        titleAr: (j['title_ar'] ?? '') as String,
        synopsis: (j['synopsis'] ?? '') as String,
        synopsisAr: (j['synopsis_ar'] ?? '') as String,
        creator: (j['creator'] ?? '') as String,
        creatorUrl: (j['creator_url'] ?? '') as String,
        genres: ((j['genres'] ?? const []) as List).map((e) => '$e').toList(),
        language: (j['language'] ?? 'en') as String,
        mature: j['mature'] == true,
        trailer: (j['trailer'] ?? '') as String,
        free: ((j['free'] ?? const []) as List)
            .map((e) => Episode.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        episodes: (j['episodes'] as num?)?.toInt() ?? 0,
        price: (j['price'] ?? '') as String,
        buyUrl: (j['buy_url'] ?? '') as String,
        added: (j['added'] ?? '') as String,
        featured: j['featured'] == true,
        tools: (j['tools'] ?? '') as String,
      );

  String titleIn(bool ar) => ar && titleAr.isNotEmpty ? titleAr : title;
  String synopsisIn(bool ar) => ar && synopsisAr.isNotEmpty ? synopsisAr : synopsis;
  bool get isPaid => buyUrl.isNotEmpty;
  int get paidEpisodes => (episodes - free.length).clamp(0, 100000);

  /// Picture for cards: the trailer's thumbnail, else the first free episode's.
  String get poster {
    final id = trailer.isNotEmpty ? trailer : (free.isNotEmpty ? free.first.youtube : '');
    return id.isEmpty ? '' : youtubeThumb(id);
  }
}

final _ytId = RegExp(r'^[A-Za-z0-9_-]{11}$');

/// Video id from a YouTube link (watch, youtu.be, shorts, embed) or a bare id.
String? youtubeId(String input) {
  final s = input.trim();
  if (_ytId.hasMatch(s)) return s;
  final u = Uri.tryParse(s);
  if (u == null || u.host.isEmpty) return null;
  final host = u.host.replaceFirst('www.', '').replaceFirst('m.', '');
  String? id;
  if (host == 'youtu.be') {
    id = u.pathSegments.isNotEmpty ? u.pathSegments.first : null;
  } else if (host == 'youtube.com' || host == 'music.youtube.com') {
    id = u.queryParameters['v'];
    final p = u.pathSegments;
    if (id == null && p.length >= 2 && ['shorts', 'embed', 'live'].contains(p[0])) id = p[1];
  }
  return id != null && _ytId.hasMatch(id) ? id : null;
}

String youtubeThumb(String id) => 'https://i.ytimg.com/vi/$id/hqdefault.jpg';
String youtubeWatch(String id) => 'https://www.youtube.com/watch?v=$id';

/// Series that match the search text, genre and the mature-content setting,
/// featured first, then newest.
List<Series> filterSeries(List<Series> all,
    {String query = '', String? genre, bool showMature = false}) {
  final q = query.trim().toLowerCase();
  final out = all.where((s) {
    if (s.mature && !showMature) return false;
    if (genre != null && !s.genres.contains(genre)) return false;
    if (q.isEmpty) return true;
    return [s.title, s.titleAr, s.creator, s.synopsis, s.synopsisAr]
        .any((t) => t.toLowerCase().contains(q));
  }).toList();
  out.sort((a, b) {
    if (a.featured != b.featured) return a.featured ? -1 : 1;
    return b.added.compareTo(a.added);
  });
  return out;
}

List<Series> parseCatalog(Map<String, dynamic> data) {
  final list = (data['series'] as List?) ?? const [];
  final out = <Series>[];
  for (final e in list) {
    if (e is Map && e['hidden'] == true) continue;
    try {
      final s = Series.fromJson((e as Map).cast<String, dynamic>());
      if (s.id.isNotEmpty && s.title.isNotEmpty && (s.trailer.isNotEmpty || s.free.isNotEmpty)) out.add(s);
    } catch (_) {}
  }
  return out;
}

/// What a creator keeps from a sale after the store fee and our share.
double creatorShare(double price, {required double commissionPct, double storeFeePct = 10}) =>
    price * (1 - (commissionPct + storeFeePct) / 100);
