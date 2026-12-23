import 'model.dart';

/// Quick estimate builders: answer one or two questions and get draft line
/// items, in English or Arabic. Rates start at 0 (or the user's library rate) so the contractor
/// always prices the job; quantities come from simple, stated rules.
class EstimateBuilder {
  const EstimateBuilder(this.en, this.ar, this.inputs, this.build);
  final String en, ar;
  final List<(String key, String en, String ar, double initial)> inputs;
  final List<LineItem> Function(Map<String, double> v, bool ar) build;
}

double r1(double v) => (v * 10).roundToDouble() / 10;

final builders = <EstimateBuilder>[
  EstimateBuilder('Painting', 'دهان', [
    ('area', 'Wall and ceiling area (m²)', 'مساحة الجدران والأسقف (م²)', 100),
    ('coats', 'Finish coats', 'عدد طبقات الوجه', 2),
  ], (v, ar) => [
        LineItem(desc: ar ? 'تجهيز السطح والمعجون والصنفرة' : 'Surface preparation, filling and sanding', unit: ar ? 'م²' : 'm²', qty: v['area']!),
        LineItem(desc: ar ? 'طبقة أساس واحدة' : 'Primer / sealer, one coat', unit: ar ? 'م²' : 'm²', qty: v['area']!),
        LineItem(desc: ar ? 'دهان مستحلب، عدد الطبقات: ${v['coats']!.round()}' : 'Emulsion paint, ${v['coats']!.round()} coats', unit: ar ? 'م²' : 'm²', qty: v['area']!),
        LineItem(desc: ar ? 'مواد الدهان (حوالي ${r1(v['area']! * (v['coats']! + 1) / 10)} لتر)' : 'Paint materials (approx. ${r1(v['area']! * (v['coats']! + 1) / 10)} L)', unit: ar ? 'مقطوعية' : 'lot', qty: 1),
      ]),
  EstimateBuilder('Floor tiling', 'تبليط أرضيات', [
    ('area', 'Floor area (m²)', 'مساحة الأرضية (م²)', 40),
    ('skirt', 'Skirting length (m)', 'طول النعلات (م)', 30),
  ], (v, ar) => [
        LineItem(desc: ar ? 'طبقة تسوية للأرضية (سكريد)' : 'Screed / levelling', unit: ar ? 'م²' : 'm²', qty: v['area']!),
        LineItem(desc: ar ? 'توريد وتركيب بلاط الأرضيات شاملاً اللاصق والترويب' : 'Supply and fix floor tiles incl. adhesive and grout', unit: ar ? 'م²' : 'm²', qty: r1(v['area']! * 1.1)),
        LineItem(desc: ar ? 'نعلات بلاط' : 'Tile skirting', unit: ar ? 'م' : 'm', qty: v['skirt']!),
      ]),
  EstimateBuilder('Blockwork', 'أعمال البلوك', [
    ('area', 'Wall area (m²)', 'مساحة الجدران (م²)', 60),
  ], (v, ar) => [
        LineItem(desc: ar ? 'بناء بلوك 200 مم شاملاً المونة' : 'Blockwork 200 mm incl. mortar', unit: ar ? 'م²' : 'm²', qty: v['area']!),
        LineItem(desc: ar ? 'لياسة الوجهين' : 'Plaster both sides', unit: ar ? 'م²' : 'm²', qty: v['area']! * 2),
      ]),
  EstimateBuilder('AC maintenance', 'صيانة التكييف', [
    ('units', 'Number of AC units', 'عدد وحدات التكييف', 4),
  ], (v, ar) => [
        LineItem(desc: ar ? 'صيانة وحدة تكييف: تنظيف الفلتر وغسل الملف وفحص التصريف' : 'AC unit service: filter clean, coil wash, drain check', unit: ar ? 'وحدة' : 'unit', qty: v['units']!),
        LineItem(desc: ar ? 'تعبئة غاز (عند الحاجة)' : 'Gas top-up (if required)', unit: ar ? 'وحدة' : 'unit', qty: 0),
        LineItem(desc: ar ? 'زيارة ونقل' : 'Call-out and transport', unit: ar ? 'زيارة' : 'visit', qty: 1),
      ]),
  EstimateBuilder('Electrical points', 'نقاط كهربائية', [
    ('points', 'Light and socket points', 'نقاط الإنارة والأفياش', 20),
    ('db', 'Distribution boards', 'لوحات التوزيع', 1),
  ], (v, ar) => [
        LineItem(desc: ar ? 'تمديد أسلاك نقطة إنارة أو مقبس شاملاً المواسير' : 'Wiring for light / socket point incl. conduit', unit: ar ? 'نقطة' : 'point', qty: v['points']!),
        LineItem(desc: ar ? 'توريد وتركيب المفاتيح والمقابس' : 'Switches and sockets, supply and fix', unit: ar ? 'عدد' : 'no.', qty: v['points']!),
        LineItem(desc: ar ? 'لوحة توزيع مع القواطع' : 'Distribution board with breakers', unit: ar ? 'عدد' : 'no.', qty: v['db']!),
        LineItem(desc: ar ? 'الاختبار والتشغيل' : 'Testing and commissioning', unit: ar ? 'مقطوعية' : 'lot', qty: 1),
      ]),
  EstimateBuilder('Plumbing (bathroom)', 'سباكة (حمام)', [
    ('baths', 'Bathrooms', 'عدد الحمامات', 2),
  ], (v, ar) => [
        LineItem(desc: ar ? 'مواسير تغذية المياه لكل حمام' : 'Water supply pipework per bathroom', unit: ar ? 'عدد' : 'no.', qty: v['baths']!),
        LineItem(desc: ar ? 'مواسير الصرف لكل حمام' : 'Drainage pipework per bathroom', unit: ar ? 'عدد' : 'no.', qty: v['baths']!),
        LineItem(desc: ar ? 'تركيب الأدوات الصحية (مرحاض ومغسلة ودش)' : 'Install sanitary fittings (WC, basin, shower)', unit: ar ? 'طقم' : 'set', qty: v['baths']!),
        LineItem(desc: ar ? 'اختبار الضغط' : 'Pressure test', unit: ar ? 'مقطوعية' : 'lot', qty: 1),
      ]),
  EstimateBuilder('Cleaning', 'تنظيف', [
    ('area', 'Area (m²)', 'المساحة (م²)', 200),
  ], (v, ar) => [
        LineItem(desc: ar ? 'تنظيف عميق بعد البناء' : 'Post-construction deep cleaning', unit: ar ? 'م²' : 'm²', qty: v['area']!),
        LineItem(desc: ar ? 'إزالة المخلفات' : 'Debris removal', unit: ar ? 'نقلة' : 'trip', qty: (v['area']! / 300).ceilToDouble()),
      ]),
];

/// Fills rates from the user's library where the description matches.
List<LineItem> applyLibraryRates(List<LineItem> items, List<LibItem> lib) {
  for (final i in items) {
    for (final l in lib) {
      if (l.desc.trim().toLowerCase() == i.desc.trim().toLowerCase()) i.rate = l.rate;
    }
  }
  return items;
}
