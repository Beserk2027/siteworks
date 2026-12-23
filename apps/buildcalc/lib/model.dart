import 'dart:math' as math;

import 'package:site_core/site_core.dart';

/// Physical quantity of an input or result. Values are always stored in SI
/// (metric) units; [UnitKind] converts for display when Imperial is chosen.
enum UnitKind {
  length('m', 'ft', 'م', 'قدم', 0.3048),
  small('mm', 'in', 'مم', 'إنش', 25.4),
  area('m²', 'ft²', 'م²', 'قدم²', 0.09290304),
  volume('m³', 'yd³', 'م³', 'ياردة³', 0.764554858),
  weight('kg', 'lb', 'كغ', 'رطل', 0.45359237),
  tonnes('t', 'US ton', 'طن', 'طن أمريكي', 0.90718474),
  litres('L', 'US gal', 'لتر', 'غالون', 3.785411784),
  coverage('m²/L', 'ft²/gal', 'م²/لتر', 'قدم²/غالون', 0.0245424),
  percent('%', '%', '%', '%', 1),
  count('', '', '', '', 1),
  degrees('°', '°', '°', '°', 1),
  amps('A', 'A', 'أمبير', 'أمبير', 1),
  volts('V', 'V', 'فولت', 'فولت', 1),
  cable('mm²', 'mm²', 'مم²', 'مم²', 1),
  money('', '', '', '', 1),
  plain('', '', '', '', 1);

  const UnitKind(this.metric, this.imperial, this.metricAr, this.imperialAr, this.factor);
  final String metric, imperial;
  final String metricAr, imperialAr;

  /// How many SI units one imperial unit equals.
  final double factor;

  String label(bool isMetric) => isMetric ? pick(metric, metricAr) : pick(imperial, imperialAr);
  double toSi(double v, bool isMetric) => isMetric ? v : v * factor;
  double fromSi(double v, bool isMetric) => isMetric ? v : v / factor;
}

class Field {
  const Field(this.key, this.en, this.ar, this.kind, this.initial,
      {this.choices});
  final String key;
  final String en;
  final String ar;
  final UnitKind kind;

  /// Default value in SI units (or the choice index for [choices]).
  final double initial;

  /// When set, the field is a dropdown; the value is the chosen index.
  final List<Choice>? choices;
}

class Choice {
  const Choice(this.en, this.ar);
  final String en;
  final String ar;
}

class Out {
  const Out(this.en, this.ar, this.value, this.kind, {this.decimals = 2});
  final String en;
  final String ar;
  final double value;
  final UnitKind kind;
  final int decimals;
}

enum Category {
  concrete('Concrete', 'الخرسانة'),
  masonry('Masonry & plaster', 'البناء واللياسة'),
  steel('Steel', 'الحديد'),
  finishes('Finishes', 'التشطيبات'),
  earthwork('Earthwork', 'أعمال التربة'),
  geometry('Roof, stairs & slopes', 'الأسقف والسلالم والميول'),
  mep('Electrical & plumbing', 'الكهرباء والسباكة'),
  cost('Cost', 'التكلفة');

  const Category(this.en, this.ar);
  final String en;
  final String ar;
}

class Calc {
  const Calc({
    required this.id,
    required this.en,
    required this.ar,
    required this.category,
    required this.fields,
    required this.compute,
    this.keywords = '',
  });
  final String id;
  final String en;
  final String ar;
  final Category category;
  final List<Field> fields;

  /// Takes SI inputs by key and returns results in SI.
  final List<Out> Function(Map<String, double> v) compute;

  /// Extra words for search, in English and Arabic.
  final String keywords;

  Map<String, double> defaults() =>
      {for (final f in fields) f.key: f.initial};

  bool matches(String q) {
    final s = q.trim().toLowerCase();
    if (s.isEmpty) return true;
    final hay = '$en $ar ${pick(en, ar)} ${category.en} ${category.ar} ${pick(category.en, category.ar)} $keywords'.toLowerCase();
    return s.split(RegExp(r'\s+')).every(hay.contains);
  }
}

double pct(double p) => p / 100;
double ceil(double v) => v.isFinite ? v.ceilToDouble() : 0;
const steelDensity = 7850.0; // kg/m³
const cementBagKg = 50.0;
const cementDensity = 1440.0; // kg/m³ (loose)
const dryFactor = 1.54; // dry volume of concrete materials per wet m³
const mortarDryFactor = 1.33;

double deg(double rad) => rad * 180 / math.pi;
