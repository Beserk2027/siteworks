import 'dart:io';

import 'package:buildcalc/catalog.dart';
import 'package:buildcalc/model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../packages/site_core/test/support/languages.dart';

Calc byId(String id) => catalog.firstWhere((c) => c.id == id);
double out(String id, String en, [Map<String, double>? over]) {
  final c = byId(id);
  final v = {...c.defaults(), ...?over};
  return c.compute(v).firstWhere((o) => o.en == en).value;
}

void main() {
  setUpAll(() => useLanguage('en'));
  test('every calculator has a picture', () {
    for (final c in catalog) {
      expect(File('assets/calcs/${c.id}.png').existsSync(), isTrue, reason: c.id);
    }
  });

  test('every calculator runs on its defaults with finite results', () {
    for (final c in catalog) {
      for (final o in c.compute(c.defaults())) {
        expect(o.value.isFinite, isTrue, reason: '${c.id} ${o.en}');
      }
    }
    expect(catalog.map((c) => c.id).toSet().length, catalog.length);
  });

  test('slab volume 5 x 4 x 0.15 = 3 m3', () {
    expect(out('slab', 'Concrete volume'), closeTo(3.0, 1e-9));
  });

  test('C20 mix: 1 m3 needs 8.06 bags, rounded up to 9', () {
    expect(out('mix', 'Cement (50 kg bags)'), 9);
  });

  test('rebar 12 mm weighs about 0.888 kg/m', () {
    expect(out('rebar', 'Weight per metre'), closeTo(0.888, 0.001));
  });

  test('400x200 blocks with 10 mm joints = 11.6 per m2', () {
    expect(out('blocks', 'Blocks per m²'), closeTo(11.61, 0.01));
  });

  test('tiles: 20 m2 of 600x600 with 10% waste = 62 tiles', () {
    expect(out('tiles', 'Tiles needed'), 62);
  });

  test('stairs: 3000 mm / 170 = 18 risers of 166.7 mm', () {
    expect(out('stairs', 'Number of risers'), 18);
    expect(out('stairs', 'Actual riser'), closeTo(166.67, 0.01));
  });

  test('steel plate 2.4 x 1.2 x 6 mm = 135.6 kg', () {
    expect(out('plate', 'Weight'), closeTo(135.65, 0.01));
  });

  test('unit conversion round trip', () {
    for (final k in UnitKind.values) {
      expect(k.fromSi(k.toSi(3.5, false), false), closeTo(3.5, 1e-9));
    }
  });

  test('search finds Arabic and English', () {
    expect(catalog.where((c) => c.matches('بلاط')).map((c) => c.id), contains('tiles'));
    expect(catalog.where((c) => c.matches('rebar')).length, greaterThan(0));
  });
}
