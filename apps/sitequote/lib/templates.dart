import 'model.dart';

/// Quick estimate builders: answer one or two questions and get draft line
/// items. Rates start at 0 (or the user's library rate) so the contractor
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
        LineItem(desc: 'Surface preparation, filling and sanding', unit: 'm²', qty: v['area']!),
        LineItem(desc: 'Primer / sealer, one coat', unit: 'm²', qty: v['area']!),
        LineItem(desc: 'Emulsion paint, ${v['coats']!.round()} coats', unit: 'm²', qty: v['area']!),
        LineItem(desc: 'Paint materials (approx. ${r1(v['area']! * (v['coats']! + 1) / 10)} L)', unit: 'lot', qty: 1),
      ]),
  EstimateBuilder('Floor tiling', 'تبليط أرضيات', [
    ('area', 'Floor area (m²)', 'مساحة الأرضية (م²)', 40),
    ('skirt', 'Skirting length (m)', 'طول النعلات (م)', 30),
  ], (v) => [
        LineItem(desc: 'Screed / levelling', unit: 'm²', qty: v['area']!),
        LineItem(desc: 'Supply and fix floor tiles incl. adhesive and grout', unit: 'm²', qty: r1(v['area']! * 1.1)),
        LineItem(desc: 'Tile skirting', unit: 'm', qty: v['skirt']!),
      ]),
  EstimateBuilder('Blockwork', 'أعمال البلوك', [
    ('area', 'Wall area (m²)', 'مساحة الجدران (م²)', 60),
  ], (v) => [
        LineItem(desc: 'Blockwork 200 mm incl. mortar', unit: 'm²', qty: v['area']!),
        LineItem(desc: 'Plaster both sides', unit: 'm²', qty: v['area']! * 2),
      ]),
  EstimateBuilder('AC maintenance', 'صيانة التكييف', [
    ('units', 'Number of AC units', 'عدد وحدات التكييف', 4),
  ], (v) => [
        LineItem(desc: 'AC unit service: filter clean, coil wash, drain check', unit: 'unit', qty: v['units']!),
        LineItem(desc: 'Gas top-up (if required)', unit: 'unit', qty: 0),
        LineItem(desc: 'Call-out and transport', unit: 'visit', qty: 1),
      ]),
  EstimateBuilder('Electrical points', 'نقاط كهربائية', [
    ('points', 'Light and socket points', 'نقاط الإنارة والأفياش', 20),
    ('db', 'Distribution boards', 'لوحات التوزيع', 1),
  ], (v) => [
        LineItem(desc: 'Wiring for light / socket point incl. conduit', unit: 'point', qty: v['points']!),
        LineItem(desc: 'Switches and sockets, supply and fix', unit: 'no.', qty: v['points']!),
        LineItem(desc: 'Distribution board with breakers', unit: 'no.', qty: v['db']!),
        LineItem(desc: 'Testing and commissioning', unit: 'lot', qty: 1),
      ]),
  EstimateBuilder('Plumbing (bathroom)', 'سباكة (حمام)', [
    ('baths', 'Bathrooms', 'عدد الحمامات', 2),
  ], (v) => [
        LineItem(desc: 'Water supply pipework per bathroom', unit: 'no.', qty: v['baths']!),
        LineItem(desc: 'Drainage pipework per bathroom', unit: 'no.', qty: v['baths']!),
        LineItem(desc: 'Install sanitary fittings (WC, basin, shower)', unit: 'set', qty: v['baths']!),
        LineItem(desc: 'Pressure test', unit: 'lot', qty: 1),
      ]),
  EstimateBuilder('Cleaning', 'تنظيف', [
    ('area', 'Area (m²)', 'المساحة (م²)', 200),
  ], (v) => [
        LineItem(desc: 'Post-construction deep cleaning', unit: 'm²', qty: v['area']!),
        LineItem(desc: 'Debris removal', unit: 'trip', qty: (v['area']! / 300).ceilToDouble()),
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
