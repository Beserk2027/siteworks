import 'dart:math' as math;

/// Physical quantity of an input or result. Values are always stored in SI
/// (metric) units; [UnitKind] converts for display when Imperial is chosen.
enum UnitKind {
  length('m', 'ft', 0.3048),
  small('mm', 'in', 25.4),
  area('m²', 'ft²', 0.09290304),
  volume('m³', 'yd³', 0.764554858),
  weight('kg', 'lb', 0.45359237),
  tonnes('t', 'US ton', 0.90718474),
  litres('L', 'US gal', 3.785411784),
  coverage('m²/L', 'ft²/gal', 0.0245424),
  percent('%', '%', 1),
  count('', '', 1),
  degrees('°', '°', 1),
  amps('A', 'A', 1),
  volts('V', 'V', 1),
  cable('mm²', 'mm²', 1),
  money('', '', 1),
  plain('', '', 1);

  const UnitKind(this.metric, this.imperial, this.factor);
  final String metric;
  final String imperial;

  /// How many SI units one imperial unit equals.
  final double factor;

  String label(bool isMetric) => isMetric ? metric : imperial;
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

  /// Extra words for search, in both languages.
  final String keywords;

  Map<String, double> defaults() =>
      {for (final f in fields) f.key: f.initial};

  bool matches(String q) {
    final s = q.trim().toLowerCase();
    if (s.isEmpty) return true;
    final hay = '$en $ar ${category.en} ${category.ar} $keywords'.toLowerCase();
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
