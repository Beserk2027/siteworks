class Series {
  Series(this.id, this.en, this.ar, this.unit, this.points);
  final String id, en, ar, unit;
  final List<(String, double)> points; // (yyyy-MM, value)

  static List<Series> parse(Map<String, dynamic> json) {
    final m = (json['series'] as Map?) ?? {};
    return [
      for (final e in m.entries)
        Series(
          e.key as String,
          (e.value as Map)['en'] as String? ?? e.key as String,
          (e.value as Map)['ar'] as String? ?? '',
          (e.value as Map)['unit'] as String? ?? '',
          [for (final p in ((e.value as Map)['points'] as List? ?? [])) ((p as List)[0] as String, (p[1] as num).toDouble())],
        ),
    ];
  }

  double? get latest => points.isEmpty ? null : points.last.$2;

  /// Percent change over the last [months] points, or null if not enough data.
  double? change(int months) {
    if (points.length <= months) return null;
    final a = points[points.length - 1 - months].$2, b = points.last.$2;
    return a == 0 ? null : (b - a) / a * 100;
  }
}

class PriceEntry {
  PriceEntry(this.material, this.supplier, this.price, this.unit, this.date, {this.currency = ''});

  /// The currency is empty in prices logged before version 1.0.4 offered it.
  final String material, supplier, unit, currency;
  final double price;
  final DateTime date;
  Map<String, dynamic> toJson() => {'m': material, 's': supplier, 'p': price, 'u': unit, 'd': date.toIso8601String(), 'c': currency};
  static PriceEntry fromJson(Map<String, dynamic> j) => PriceEntry(j['m'] as String? ?? '', j['s'] as String? ?? '',
      (j['p'] as num?)?.toDouble() ?? 0, j['u'] as String? ?? '', DateTime.tryParse(j['d'] as String? ?? '') ?? DateTime.now(), currency: j['c'] as String? ?? '');
}

/// The cheapest recent price in each currency, because prices in different
/// currencies cannot be compared. Without a recent one it is the newest price.
/// [entries] are newest first.
List<PriceEntry> cheapest(List<PriceEntry> entries, DateTime now) {
  final recent = entries.where((e) => now.difference(e.date).inDays < 90);
  final best = <String, PriceEntry>{};
  for (final e in recent) {
    final b = best[e.currency];
    if (b == null || e.price < b.price) best[e.currency] = e;
  }
  return best.isEmpty ? [entries.first] : best.values.toList();
}

/// "USD/t" as its currency and the rest, or null for a unit without one.
(String, String)? splitUnit(String unit) {
  final m = RegExp(r'^([A-Z]{3})(/.*)$').firstMatch(unit);
  return m == null ? null : (m[1]!, m[2]!);
}

/// Groups the user's own price log by material, newest first.
Map<String, List<PriceEntry>> byMaterial(List<PriceEntry> all) {
  final out = <String, List<PriceEntry>>{};
  for (final e in all) {
    out.putIfAbsent(e.material.trim(), () => []).add(e);
  }
  for (final l in out.values) {
    l.sort((a, b) => b.date.compareTo(a.date));
  }
  return out;
}
