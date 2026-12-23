import 'package:site_core/site_core.dart';

import 'model.dart';

/// Quick estimate builders: answer one or two questions and get draft line
/// items, in the chosen language. Rates start at 0 (or the user's library rate) so the contractor
/// always prices the job; quantities come from simple, stated rules.
class EstimateBuilder {
  const EstimateBuilder(this.en, this.ar, this.inputs, this.build);
  final String en, ar;
  final List<(String key, String en, String ar, double initial)> inputs;
  final List<LineItem> Function(Map<String, double> v) build;
}

double r1(double v) => (v * 10).roundToDouble() / 10;

final builders = <EstimateBuilder>[
  EstimateBuilder('Painting', 'دهان', [
    ('area', 'Wall and ceiling area (m²)', 'مساحة الجدران والأسقف (م²)', 100),
    ('coats', 'Finish coats', 'عدد طبقات الوجه', 2),
  ], (v) => [
        LineItem(desc: pick('Surface preparation, filling and sanding', 'تجهيز السطح والمعجون والصنفرة'), unit: pick('m²', 'م²'), qty: v['area']!),
        LineItem(desc: pick('Primer / sealer, one coat', 'طبقة أساس واحدة'), unit: pick('m²', 'م²'), qty: v['area']!),
        LineItem(desc: pickWith('Emulsion paint, coats: {n}', 'دهان مستحلب، عدد الطبقات: {n}', {'n': v['coats']!.round()}), unit: pick('m²', 'م²'), qty: v['area']!),
        LineItem(desc: pickWith('Paint materials (approx. {n} L)', 'مواد الدهان (حوالي {n} لتر)', {'n': r1(v['area']! * (v['coats']! + 1) / 10)}), unit: pick('lot', 'مقطوعية'), qty: 1),
      ]),
  EstimateBuilder('Floor tiling', 'تبليط أرضيات', [
    ('area', 'Floor area (m²)', 'مساحة الأرضية (م²)', 40),
    ('skirt', 'Skirting length (m)', 'طول النعلات (م)', 30),
  ], (v) => [
        LineItem(desc: pick('Screed / levelling', 'طبقة تسوية للأرضية (سكريد)'), unit: pick('m²', 'م²'), qty: v['area']!),
        LineItem(desc: pick('Supply and fix floor tiles incl. adhesive and grout', 'توريد وتركيب بلاط الأرضيات شاملاً اللاصق والترويب'), unit: pick('m²', 'م²'), qty: r1(v['area']! * 1.1)),
        LineItem(desc: pick('Tile skirting', 'نعلات بلاط'), unit: pick('m', 'م'), qty: v['skirt']!),
      ]),
  EstimateBuilder('Blockwork', 'أعمال البلوك', [
    ('area', 'Wall area (m²)', 'مساحة الجدران (م²)', 60),
  ], (v) => [
        LineItem(desc: pick('Blockwork 200 mm incl. mortar', 'بناء بلوك 200 مم شاملاً المونة'), unit: pick('m²', 'م²'), qty: v['area']!),
        LineItem(desc: pick('Plaster both sides', 'لياسة الوجهين'), unit: pick('m²', 'م²'), qty: v['area']! * 2),
      ]),
  EstimateBuilder('AC maintenance', 'صيانة التكييف', [
    ('units', 'Number of AC units', 'عدد وحدات التكييف', 4),
  ], (v) => [
        LineItem(desc: pick('AC unit service: filter clean, coil wash, drain check', 'صيانة وحدة تكييف: تنظيف الفلتر وغسل الملف وفحص التصريف'), unit: pick('unit', 'وحدة'), qty: v['units']!),
        LineItem(desc: pick('Gas top-up (if required)', 'تعبئة غاز (عند الحاجة)'), unit: pick('unit', 'وحدة'), qty: 0),
        LineItem(desc: pick('Call-out and transport', 'زيارة ونقل'), unit: pick('visit', 'زيارة'), qty: 1),
      ]),
  EstimateBuilder('Electrical points', 'نقاط كهربائية', [
    ('points', 'Light and socket points', 'نقاط الإنارة والأفياش', 20),
    ('db', 'Distribution boards', 'لوحات التوزيع', 1),
  ], (v) => [
        LineItem(desc: pick('Wiring for light / socket point incl. conduit', 'تمديد أسلاك نقطة إنارة أو مقبس شاملاً المواسير'), unit: pick('point', 'نقطة'), qty: v['points']!),
        LineItem(desc: pick('Switches and sockets, supply and fix', 'توريد وتركيب المفاتيح والمقابس'), unit: pick('no.', 'عدد'), qty: v['points']!),
        LineItem(desc: pick('Distribution board with breakers', 'لوحة توزيع مع القواطع'), unit: pick('no.', 'عدد'), qty: v['db']!),
        LineItem(desc: pick('Testing and commissioning', 'الاختبار والتشغيل'), unit: pick('lot', 'مقطوعية'), qty: 1),
      ]),
  EstimateBuilder('Plumbing (bathroom)', 'سباكة (حمام)', [
    ('baths', 'Bathrooms', 'عدد الحمامات', 2),
  ], (v) => [
        LineItem(desc: pick('Water supply pipework per bathroom', 'مواسير تغذية المياه لكل حمام'), unit: pick('no.', 'عدد'), qty: v['baths']!),
        LineItem(desc: pick('Drainage pipework per bathroom', 'مواسير الصرف لكل حمام'), unit: pick('no.', 'عدد'), qty: v['baths']!),
        LineItem(desc: pick('Install sanitary fittings (WC, basin, shower)', 'تركيب الأدوات الصحية (مرحاض ومغسلة ودش)'), unit: pick('set', 'طقم'), qty: v['baths']!),
        LineItem(desc: pick('Pressure test', 'اختبار الضغط'), unit: pick('lot', 'مقطوعية'), qty: 1),
      ]),
  EstimateBuilder('Cleaning', 'تنظيف', [
    ('area', 'Area (m²)', 'المساحة (م²)', 200),
  ], (v) => [
        LineItem(desc: pick('Post-construction deep cleaning', 'تنظيف عميق بعد البناء'), unit: pick('m²', 'م²'), qty: v['area']!),
        LineItem(desc: pick('Debris removal', 'إزالة المخلفات'), unit: pick('trip', 'نقلة'), qty: (v['area']! / 300).ceilToDouble()),
      ]),
];

/// Fills rates from the user's library where the description and the currency
/// match.
List<LineItem> applyLibraryRates(List<LineItem> items, List<LibItem> lib, String currency) {
  for (final i in items) {
    for (final l in lib.where((l) => l.currency == currency)) {
      if (l.desc.trim().toLowerCase() == i.desc.trim().toLowerCase()) i.rate = l.rate;
    }
  }
  return items;
}
