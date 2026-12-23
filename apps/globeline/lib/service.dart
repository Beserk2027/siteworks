import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:site_core/site_core.dart';

import 'model.dart';

/// Free limits; the one-time Pro licence lifts them and removes ads.
const freeCustomSources = 8;
const freeSaved = 30;

/// Serves the timeline: default sources come from feeds.json on the website
/// (with a copy built into the app), stories for them come from a digest a
/// free GitHub job rebuilds every two hours, and the user's own sources are
/// read straight from their feeds on the phone.
class FeedService extends ChangeNotifier {
  FeedService._();
  static final instance = FeedService._();

  final _remote = RemoteConfig(configUrl('feeds.json'), {});
  Map<String, dynamic> _bundled = {};
  Map<String, dynamic> _digest = {};

  static const _custom = JsonStore('mj_custom');
  static const _choices = JsonStore('mj_on');
  static const _cache = JsonStore('mj_cache');
  static const _saved = JsonStore('mj_saved');
  static const _social = JsonStore('mj_social');

  List<FeedItem> _items = [];
  bool loading = false;
  DateTime? updated;
  final Map<String, String> errors = {};

  Map<String, dynamic> get config => {..._bundled, ..._remote.data};

  Future<void> init() async {
    try {
      _bundled = jsonDecode(await rootBundle.loadString('assets/feeds.json')) as Map<String, dynamic>;
    } catch (_) {}
    _items = [for (final j in _cache.load()) FeedItem.fromJson(j)];
    final u = Settings.instance.getString('mj_updated');
    updated = u == null ? null : DateTime.tryParse(u);
    notifyListeners();
  }

  // ----- sources

  Set<String> get _dead => {...((_digest['dead'] as List?) ?? const []).cast<String>()};

  List<Source> get defaultSources {
    final on = _choices.loadObject() ?? {};
    final dead = _dead;
    return [
      for (final j in ((config['sources'] as List?) ?? const []).cast<Map<String, dynamic>>())
        if (!dead.contains(j['id']))
          Source.fromJson(j)..on = (on[j['id']] as bool?) ?? (j['on'] as bool? ?? false),
    ];
  }

  List<Source> get customSources => [for (final j in _custom.load()) Source.fromJson(j, custom: true)];

  List<Source> get allSources => [...defaultSources, ...customSources];

  Source? sourceById(String id) {
    for (final s in allSources) {
      if (s.id == id) return s;
    }
    return null;
  }

  Future<void> setOn(Source s, bool on) async {
    if (s.custom) {
      final list = _custom.load();
      for (final j in list) {
        if (j['id'] == s.id) j['on'] = on;
      }
      await _custom.save(list);
    } else {
      final m = _choices.loadObject() ?? {};
      m[s.id] = on;
      await _choices.saveObject(m);
    }
    notifyListeners();
  }

  bool get canAddCustom => Settings.instance.proUnlocked || customSources.length < freeCustomSources;

  /// Checks what the user typed, finds its feed and adds it. Returns an error
  /// key for [tr] or null on success.
  Future<String?> addCustom(String input, {String? name, String? id}) async {
    final d = detectSource(input);
    if (d == null) return 'bad_source';
    var type = d.type;
    var url = d.url;
    String? title;
    try {
      if (type == SourceType.youtube && url.startsWith('http')) {
        final page = await _get(url);
        final id = page == null ? null : youtubeChannelId(page);
        if (id == null) return 'not_found';
        url = id;
      }
      final probe = Source(id: 'probe', name: '', type: type, url: url);
      var body = await _get(probe.feedUrl);
      if (body != null && type == SourceType.rss && !looksLikeFeed(body)) {
        final found = discoverFeed(body, Uri.parse(url));
        if (found == null) return 'not_found';
        url = found;
        body = await _get(url);
      }
      if (body == null || !looksLikeFeed(body)) return kIsWeb ? 'web_custom' : 'not_found';
      final items = parseFeed(body, 'probe');
      if (items.isEmpty) return 'not_found';
      title = RegExp(r'<title[^>]*>(?:<!\[CDATA\[)?([^<\]]+)').firstMatch(body)?.group(1);
    } catch (_) {
      return kIsWeb ? 'web_custom' : 'network';
    }
    final s = Source(
      id: id ?? 'c_${newId()}',
      name: (name?.trim().isNotEmpty ?? false) ? name!.trim() : cleanText(title ?? url),
      type: type,
      url: url,
      lang: Settings.instance.languageCode,
      custom: true,
    );
    await _custom.save([..._custom.load(), s.toJson()]);
    notifyListeners();
    unawaited(refresh());
    return null;
  }

  Future<void> removeCustom(Source s) async {
    await _custom.save(_custom.load()..removeWhere((j) => j['id'] == s.id));
    _items.removeWhere((i) => i.sourceId == s.id);
    notifyListeners();
  }

  // ----- reading

  /// Stories from the sources the user has switched on, filtered and sorted.
  List<FeedItem> timeline({String? cat, String? sourceId}) {
    final langs = contentLangs;
    final on = {
      for (final s in allSources)
        if (s.on && (s.custom || langs.contains(s.lang)) && (cat == null || s.cat == cat) && (sourceId == null || s.id == sourceId))
          s.id,
    };
    return mergeItems(_items.where((i) => on.contains(i.sourceId)), muted: muted);
  }

  Future<void> refresh() async {
    if (loading) return;
    loading = true;
    notifyListeners();
    await _remote.refresh();
    final digestItems = await _loadDigest();
    final digestTime = DateTime.tryParse('${_digest['updated'] ?? ''}');
    final digestFresh = digestTime != null && DateTime.now().toUtc().difference(digestTime) < const Duration(hours: 6);

    // Sources read on the phone: the user's own, the built-in ones that
    // refuse the digest server, and all built-in ones when the digest is
    // missing or old. Not on the web, where browsers block other sites.
    final refuseServer = {...((_digest['direct'] as List?) ?? const []).cast<String>()};
    final direct = [
      ...customSources.where((s) => s.on),
      if (!kIsWeb) ...defaultSources.where((s) => s.on && (!digestFresh || refuseServer.contains(s.id))),
    ];
    final fetched = <FeedItem>[];
    errors.clear();
    for (var i = 0; i < direct.length; i += 6) {
      final batch = direct.skip(i).take(6);
      final results = await Future.wait(batch.map(_fetchSource));
      for (final r in results) {
        fetched.addAll(r);
      }
    }
    final keep = DateTime.now().toUtc().subtract(const Duration(days: 4));
    final all = mergeItems([...fetched, ...digestItems, ..._items])
        .where((i) => i.published == null || i.published!.isAfter(keep))
        .take(900)
        .toList();
    if (all.isNotEmpty) {
      _items = all;
      updated = DateTime.now();
      await _cache.save([for (final i in _items) i.toJson()]);
      await Settings.instance.setString('mj_updated', updated!.toIso8601String());
    }
    loading = false;
    notifyListeners();
  }

  Future<List<FeedItem>> _loadDigest() async {
    final url = config['digest_url'] as String?;
    if (url == null || url.isEmpty) return [];
    final body = await _get(url);
    if (body == null) return [];
    try {
      _digest = jsonDecode(body) as Map<String, dynamic>;
      return [for (final j in ((_digest['items'] as List?) ?? const []).cast<Map<String, dynamic>>()) FeedItem.fromJson(j)];
    } catch (_) {
      return [];
    }
  }

  Future<List<FeedItem>> _fetchSource(Source s) async {
    final body = await _get(s.feedUrl);
    if (body == null) {
      errors[s.id] = 'network';
      return [];
    }
    final items = parseFeed(body, s.id);
    if (items.isEmpty) errors[s.id] = 'not_found';
    return items;
  }

  Future<String?> _get(String url) async {
    try {
      final res = await http.get(Uri.parse(url), headers: kIsWeb ? null : {'User-Agent': 'Globeline/1.0 (Android; RSS reader)'})
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return null;
      return utf8.decode(res.bodyBytes, allowMalformed: true);
    } catch (_) {
      return null;
    }
  }

  // ----- preferences

  /// Languages of the stories to show. Starts with the language of the
  /// interface, with English where few or no built-in sources use it.
  Set<String> get contentLangs {
    final v = Settings.instance.getString('mj_langs');
    if (v == null) {
      final lang = Settings.instance.languageCode;
      return switch (lang) { 'ar' => {'ar'}, 'en' => {'en', 'ar'}, _ => {lang, 'en'} };
    }
    return v.split(',').where((s) => s.isNotEmpty).toSet();
  }

  Future<void> toggleLang(String lang) async {
    final set = contentLangs;
    if (!set.remove(lang)) set.add(lang);
    if (set.isEmpty) return;
    await Settings.instance.setString('mj_langs', set.join(','));
    notifyListeners();
  }

  /// Languages that built-in sources are available in, most sources first.
  List<String> get availableLangs {
    final count = <String, int>{};
    for (final s in defaultSources) {
      count[s.lang] = (count[s.lang] ?? 0) + 1;
    }
    return count.keys.toList()..sort((a, b) => count[b]!.compareTo(count[a]!));
  }

  List<String> get muted => (Settings.instance.getString('mj_muted') ?? '').split('\n').where((s) => s.trim().isNotEmpty).toList();
  set muted(List<String> v) {
    Settings.instance.setString('mj_muted', v.join('\n'));
    notifyListeners();
  }

  // ----- saved stories

  List<FeedItem> get saved => [for (final j in _saved.load()) FeedItem.fromJson(j)];
  bool isSaved(FeedItem i) => _saved.load().any((j) => j['l'] == i.link);
  bool get canSave => Settings.instance.proUnlocked || _saved.load().length < freeSaved;

  Future<void> toggleSaved(FeedItem i) async {
    final list = _saved.load();
    if (list.any((j) => j['l'] == i.link)) {
      list.removeWhere((j) => j['l'] == i.link);
    } else {
      list.insert(0, i.toJson());
    }
    await _saved.save(list);
    notifyListeners();
  }

  // ----- social shortcuts

  List<Map<String, dynamic>> get social => _social.load();

  bool isFollowing(String platform, String user) {
    final p = platformById(platform);
    final u = p.cleanUser(user).toLowerCase();
    return _social.load().any((j) => j['p'] == platform && p.cleanUser('${j['u']}').toLowerCase() == u);
  }

  /// Saves the account. When [inFeed] is set and the network has a public
  /// feed, its posts are added to the feed too. Returns a note key for [tr]
  /// when the posts could not be added, or null.
  Future<String?> addSocial(String platform, String user, String label, {bool inFeed = false}) async {
    final p = platformById(platform);
    final entry = <String, dynamic>{'p': platform, 'u': user.trim(), 'n': label.trim()};
    String? note;
    if (inFeed && p.feedable) {
      if (!canAddCustom) {
        note = 'custom_limit';
      } else {
        final id = 's_${newId()}';
        final err = await addCustom(p.feedInput(user)!, name: label.trim().isEmpty ? '${p.cleanUser(user)} · ${p.name}' : label, id: id);
        if (err == null) {
          entry['src'] = id;
        } else {
          note = err == 'web_custom' ? err : 'feed_not_added';
        }
      }
    }
    await _social.save([entry, ..._social.load()]);
    notifyListeners();
    return note;
  }

  Future<void> removeSocial(int index) async {
    final list = _social.load();
    final removed = list.removeAt(index);
    await _social.save(list);
    final src = removed['src'];
    if (src != null) {
      for (final s in customSources) {
        if (s.id == src) await removeCustom(s);
      }
    }
    notifyListeners();
  }

  /// Well-known accounts to follow, from feeds.json, in the reader's
  /// languages and not already followed.
  List<Map<String, dynamic>> get suggestions {
    final langs = contentLangs;
    return [
      for (final j in ((config['social_suggestions'] as List?) ?? const []).cast<Map<String, dynamic>>())
        if (langs.contains(j['lang'] ?? 'en') && !isFollowing('${j['p']}', '${j['u']}')) j,
    ];
  }

  // ----- sponsored

  List<Map<String, dynamic>> get featured => ((config['featured'] as List?) ?? const []).cast<Map<String, dynamic>>();
  String get advertiseEmail => (config['advertise_email'] as String?) ?? 'siteworks.apps@gmail.com';
}
