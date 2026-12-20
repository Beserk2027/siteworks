import 'dart:convert';

import 'settings.dart';

/// A list of JSON records kept on the device under one key.
class JsonStore {
  const JsonStore(this.key);
  final String key;

  List<Map<String, dynamic>> load() {
    final raw = Settings.instance.getString(key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  Future<void> save(List<Map<String, dynamic>> items) =>
      Settings.instance.setString(key, jsonEncode(items));

  Map<String, dynamic>? loadObject() {
    final raw = Settings.instance.getString(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveObject(Map<String, dynamic> obj) =>
      Settings.instance.setString(key, jsonEncode(obj));
}

/// Short unique id based on time.
String newId() => DateTime.now().microsecondsSinceEpoch.toRadixString(36);

/// Counts uses of a limited free feature per calendar month.
class MonthlyQuota {
  const MonthlyQuota(this.key, this.limit);
  final String key;
  final int limit;

  String get _k {
    final now = DateTime.now();
    return 'quota_${key}_${now.year}_${now.month}';
  }

  int get used => Settings.instance.getInt(_k);
  bool get available => Settings.instance.proUnlocked || used < limit;
  Future<void> use() => Settings.instance.setInt(_k, used + 1);
}
