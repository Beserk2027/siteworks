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
  const MonthlyQuota(this.key, this.free, {this.bonus});
  final String key;
  final int free;

  /// More uses this month, earned by watching ads.
  final AdBonus? bonus;

  int get limit => free + (bonus?.earned ?? 0);

  String get _k {
    final now = DateTime.now();
    return 'quota_${key}_${now.year}_${now.month}';
  }

  int get used => Settings.instance.getInt(_k);
  bool get available => Settings.instance.proUnlocked || used < limit;
  Future<void> use() => Settings.instance.setInt(_k, used + 1);
}

/// Extra free use earned by watching ads: at most [max] times, for good or
/// [monthly]. Kept small, so that buying stays the better choice.
class AdBonus {
  const AdBonus(this.key, {required this.max, this.monthly = false});
  final String key;
  final int max;
  final bool monthly;

  String get _k {
    final now = DateTime.now();
    return 'adbonus_$key${monthly ? '_${now.year}_${now.month}' : ''}';
  }

  int get earned => Settings.instance.getInt(_k);
  bool get available => earned < max;
  Future<void> add() => Settings.instance.setInt(_k, earned + 1);
}
