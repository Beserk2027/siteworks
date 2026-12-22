import 'package:flutter/foundation.dart';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'settings.dart';

/// Small JSON file hosted for free (for example on GitHub Pages) that lets
/// links, partner lists and content change without publishing a new app
/// version. Falls back to the last copy, then to the built-in defaults.
class RemoteConfig {
  RemoteConfig(this.url, this.defaults);
  final String? url;
  final Map<String, dynamic> defaults;
  Map<String, dynamic>? _data;

  String get _key => 'rc_${url.hashCode}';

  Map<String, dynamic> get data {
    if (_data != null) return _data!;
    final raw = Settings.instance.getString(_key);
    if (raw != null) {
      try {
        return _data = {...defaults, ...jsonDecode(raw) as Map<String, dynamic>};
      } catch (_) {}
    }
    return defaults;
  }

  /// Forgets the in-memory copy so the next read uses the stored one.
  @visibleForTesting
  void reset() => _data = null;

  /// Refreshes in the background; safe to call on every start.
  Future<void> refresh() async {
    if (url == null) return;
    try {
      final res = await http.get(Uri.parse(url!)).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return;
      final j = jsonDecode(res.body) as Map<String, dynamic>;
      await Settings.instance.setString(_key, res.body);
      _data = {...defaults, ...j};
    } catch (_) {}
  }
}

/// Base address of the free website that hosts the config files, set at build
/// time with `--dart-define=SITE_BASE=https://USER.github.io/REPO`.
const siteBase = String.fromEnvironment('SITE_BASE');

/// Address of a file under the website's /config folder. On the web it is
/// found next to the app itself, so no setting is needed there.
String? configUrl(String file) {
  if (siteBase.isNotEmpty) return '$siteBase/config/$file';
  if (kIsWeb) return Uri.base.resolve('../config/$file').toString();
  return null;
}

/// Address of a page on the website, such as `privacy/sitequote.html`.
String? sitePage(String path) {
  if (path.startsWith('http')) return path;
  if (siteBase.isNotEmpty) return '$siteBase/$path';
  if (kIsWeb) return Uri.base.resolve('../$path').toString();
  return null;
}
