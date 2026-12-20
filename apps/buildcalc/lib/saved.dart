import 'dart:convert';

import 'package:site_core/site_core.dart';

/// A calculation the user added to their list (a mini bill of quantities).
class SavedItem {
  SavedItem(this.title, this.lines, this.at);
  final String title;
  final List<String> lines;
  final DateTime at;

  Map<String, dynamic> toJson() =>
      {'t': title, 'l': lines, 'a': at.toIso8601String()};
  static SavedItem fromJson(Map<String, dynamic> j) => SavedItem(
      j['t'] as String,
      (j['l'] as List).cast<String>(),
      DateTime.tryParse(j['a'] as String? ?? '') ?? DateTime.now());
}

class SavedList {
  static const _key = 'saved_items';

  static List<SavedItem> load() {
    final raw = Settings.instance.getString(_key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => SavedItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> save(List<SavedItem> items) => Settings.instance
      .setString(_key, jsonEncode(items.map((e) => e.toJson()).toList()));

  static Future<void> add(SavedItem item) => save([...load(), item]);

  static String asText(List<SavedItem> items) => items
      .map((i) => '${i.title}\n${i.lines.map((l) => '  $l').join('\n')}')
      .join('\n\n');
}
