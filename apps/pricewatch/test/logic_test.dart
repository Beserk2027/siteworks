import 'package:flutter_test/flutter_test.dart';
import 'package:pricewatch/logic.dart';

void main() {
  test('parses feed and computes changes', () {
    final s = Series.parse({
      'series': {
        'copper': {'en': 'Copper', 'unit': 'USD/t', 'points': [['2026-01', 100], ['2026-02', 110], ['2026-03', 121]]},
      },
    }).single;
    expect(s.latest, 121);
    expect(s.change(1), closeTo(10, 1e-9));
    expect(s.change(2), closeTo(21, 1e-9));
    expect(s.change(12), isNull);
  });
  test('prices in different currencies are not compared', () {
    final now = DateTime(2026, 3);
    final all = [
      PriceEntry('Cement', 'A', 20, 'bag', DateTime(2026, 2, 20), currency: 'AED'),
      PriceEntry('Cement', 'B', 18, 'bag', DateTime(2026, 2, 10), currency: 'AED'),
      PriceEntry('Cement', 'C', 2, 'bag', DateTime(2026, 2, 5), currency: 'KWD'),
      PriceEntry('Cement', 'D', 1, 'bag', DateTime(2025, 2, 5), currency: 'KWD'),
    ];
    expect(cheapest(all, now).map((e) => e.supplier), ['B', 'C']);
    expect(cheapest([all.last], now).single.supplier, 'D');
    expect(PriceEntry.fromJson(all.first.toJson()).currency, 'AED');
    expect(PriceEntry.fromJson({'m': 'Old', 'p': 5}).currency, '');
  });
  test('splits the currency from a unit', () {
    expect(splitUnit('USD/m³'), ('USD', '/m³'));
    expect(splitUnit('index'), isNull);
  });
  test('groups prices by material', () {
    final g = byMaterial([
      PriceEntry('Cement', 'A', 1.2, 'bag', DateTime(2026, 1)),
      PriceEntry('Cement ', 'B', 1.1, 'bag', DateTime(2026, 2)),
      PriceEntry('Steel', 'A', 600, 't', DateTime(2026, 1)),
    ]);
    expect(g['Cement']!.first.supplier, 'B');
    expect(g.length, 2);
  });
}
