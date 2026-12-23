import 'package:intl/intl.dart';
import 'package:site_core/site_core.dart';

import 'model.dart';

String fmt(double v, int decimals) {
  final f = NumberFormat.decimalPatternDigits(locale: 'en', decimalDigits: decimals);
  return f.format(v.isFinite ? v : 0);
}

String outText(Out o, bool metric) {
  final unit = o.kind.label(metric);
  final value = fmt(o.kind.fromSi(o.value, metric), o.decimals);
  return unit.isEmpty ? value : '$value $unit';
}

String fieldLabel(Field f, bool metric) {
  final name = pick(f.en, f.ar);
  final unit = f.kind.label(metric);
  return unit.isEmpty ? name : '$name ($unit)';
}

String nameOf(Calc c) => pick(c.en, c.ar);
String outName(Out o) => pick(o.en, o.ar);
