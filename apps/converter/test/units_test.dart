import 'package:converter/home.dart';
import 'package:converter/units.dart';
import 'package:flutter_test/flutter_test.dart';

Quantity q(String en) => quantities.firstWhere((x) => x.en == en);
Unit u(Quantity q, String s) => q.units.firstWhere((x) => x.symbol == s);

void main() {
  test('length and temperature conversions', () {
    final l = q('Length');
    expect(l.convert(1, u(l, 'ft'), u(l, 'mm')), closeTo(304.8, 1e-9));
    final t = q('Temperature');
    expect(t.convert(100, u(t, '°C'), u(t, '°F')), closeTo(212, 1e-9));
    expect(t.convert(32, u(t, '°F'), u(t, '°C')), closeTo(0, 1e-9));
    expect(t.convert(0, u(t, '°C'), u(t, 'K')), closeTo(273.15, 1e-9));
  });
  test('1 ton of refrigeration = 12000 BTU/h', () {
    final p = q('Power');
    expect(p.convert(1, u(p, 'TR'), u(p, 'BTU/h')), closeTo(12000, 1));
  });
  test('cartons in a 20ft container', () {
    // 60x40x40 cm cartons: 9 x 5 x 5 = 225 (rotated: 14 x 3 x 5 = 210)
    expect(cartonsFit(containers[0], 60, 40, 40, 20), 225);
    // heavy cartons are weight limited: 28200 / 500 = 56
    expect(cartonsFit(containers[0], 60, 40, 40, 500), 56);
  });
}
