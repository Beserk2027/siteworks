import 'package:intl/intl.dart';
import 'package:site_core/site_core.dart';

import 'model.dart';

String fmt(double v, int decimals) {
  final f = NumberFormat.decimalPatternDigits(locale: 'en', decimalDigits: decimals);
  return f.format(v.isFinite ? v : 0);
}

String outText(Out o, bool metric) {
  final unit = o.kind.label(metric, arabic: Strings.isArabic);
  final value = fmt(o.kind.fromSi(o.value, metric), o.decimals);
  return unit.isEmpty ? value : '$value $unit';
}

String fieldLabel(Field f, bool metric) {
  final name = Strings.isArabic ? f.ar : f.en;
  final unit = f.kind.label(metric, arabic: Strings.isArabic);
  return unit.isEmpty ? name : '$name ($unit)';
}

String nameOf(Calc c) => Strings.isArabic ? c.ar : c.en;
String outName(Out o) => Strings.isArabic ? o.ar : o.en;
