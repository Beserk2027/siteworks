/// Buying guides written for this app. They describe types and specs, not
/// brands, so they stay correct as models change.
class ToolGuide {
  const ToolGuide(this.id, this.en, this.ar, this.useEn, this.useAr, this.specs, this.diyQuery, this.proQuery, {this.cordless = true});
  final String id, en, ar, useEn, useAr;
  final List<(String, String, String, String)> specs; // spec en, spec ar, DIY level, Pro level
  final String diyQuery, proQuery;
  final bool cordless; // whether a cordless/corded choice applies
}

const guides = <ToolGuide>[
  ToolGuide('drill', 'Drill driver', 'مثقاب ومفك', 'Drilling wood and metal, driving screws.', 'ثقب الخشب والمعدن وربط البراغي.', [
    ('Voltage', 'الجهد', '12 V', '18 V / 20 V'),
    ('Motor', 'المحرك', 'Brushed is fine', 'Brushless'),
    ('Torque', 'عزم الدوران', '30 to 40 Nm', '60 Nm or more'),
    ('Batteries', 'البطاريات', '1 × 2 Ah', '2 × 4 Ah or larger'),
    ('Chuck', 'الظرف', '10 mm', '13 mm metal chuck'),
  ], '12V cordless drill driver', '18V brushless drill driver 2 batteries'),
  ToolGuide('hammer', 'Rotary hammer (SDS)', 'مثقاب تكسير (SDS)', 'Drilling concrete and block, light chiselling.', 'ثقب الخرسانة والبلوك والتكسير الخفيف.', [
    ('Chuck type', 'نوع الظرف', 'SDS-plus', 'SDS-plus or SDS-max for big holes'),
    ('Impact energy', 'طاقة الطرق', '1.5 to 2 J', '2.5 J or more'),
    ('Modes', 'الأوضاع', 'Drill and hammer drill', 'Plus chisel mode'),
    ('Extras', 'إضافات', 'Depth stop', 'Vibration control, dust extraction'),
  ], 'SDS plus rotary hammer', 'SDS plus rotary hammer 3 mode anti vibration'),
  ToolGuide('grinder', 'Angle grinder', 'جلاخة', 'Cutting steel, tiles and block; grinding welds.', 'قطع الحديد والبلاط والبلوك وجلخ اللحامات.', [
    ('Disc size', 'مقاس القرص', '115 mm', '125 mm (230 mm for heavy cutting)'),
    ('Power', 'القدرة', '700 to 900 W', '1,200 W or more'),
    ('Safety', 'السلامة', 'Guard and side handle', 'Soft start, restart protection, brake'),
  ], '125mm angle grinder', '125mm angle grinder soft start 1200W'),
  ToolGuide('circsaw', 'Circular saw', 'منشار دائري', 'Straight cuts in timber and boards.', 'قطع مستقيم في الخشب والألواح.', [
    ('Blade', 'الشفرة', '165 to 185 mm', '185 to 190 mm'),
    ('Depth of cut', 'عمق القطع', '55 mm', '65 mm or more'),
    ('Extras', 'إضافات', 'Parallel guide', 'Guide rail compatible, dust port'),
  ], '185mm circular saw', '190mm circular saw guide rail'),
  ToolGuide('laserlevel', 'Laser level', 'ميزان ليزر', 'Setting out levels, tiles, ceilings and partitions.', 'ضبط المناسيب والبلاط والأسقف والقواطع.', [
    ('Lines', 'الخطوط', 'Cross line', '360° lines (3 × 360 for fit-out)'),
    ('Colour', 'اللون', 'Red indoors', 'Green for bright sites'),
    ('Range', 'المدى', '10 to 15 m', '30 m, with receiver outdoors'),
    ('Accuracy', 'الدقة', '±0.5 mm/m', '±0.3 mm/m'),
  ], 'cross line laser level', 'green 3x360 laser level', cordless: false),
  ToolGuide('distance', 'Laser distance meter', 'متر ليزر', 'Measuring rooms and sites quickly.', 'قياس الغرف والمواقع بسرعة.', [
    ('Range', 'المدى', '30 to 40 m', '80 m or more'),
    ('Functions', 'الوظائف', 'Area and volume', 'Tilt sensor, Bluetooth, memory'),
    ('Accuracy', 'الدقة', '±2 mm', '±1.5 mm'),
  ], 'laser distance meter 40m', 'laser distance meter 100m bluetooth', cordless: false),
  ToolGuide('generator', 'Site generator', 'مولد كهرباء للموقع', 'Power where there is no supply.', 'توفير الكهرباء حيث لا توجد تغذية.', [
    ('Output', 'القدرة', '2 to 3 kVA', '5 to 8 kVA'),
    ('Type', 'النوع', 'Inverter for sensitive tools', 'Open frame with AVR'),
    ('Fuel', 'الوقود', 'Petrol', 'Diesel for long running'),
    ('Sockets', 'المقابس', '230 V', '230 V and 110 V site supply'),
  ], 'inverter generator 3kVA', 'diesel generator 6kVA AVR', cordless: false),
  ToolGuide('welder', 'Welding machine', 'ماكينة لحام', 'Steel fabrication and repairs.', 'تصنيع الحديد والإصلاحات.', [
    ('Process', 'النوع', 'Stick (MMA) inverter', 'Multi-process MIG / MMA / TIG'),
    ('Current', 'التيار', '140 to 160 A', '200 A or more'),
    ('Duty cycle', 'دورة التشغيل', '20 to 30%', '60% at rated current'),
  ], 'MMA inverter welder 160A', 'multi process MIG welder 200A', cordless: false),
  ToolGuide('tilecutter', 'Tile cutter', 'قطاعة بلاط', 'Straight cuts in ceramic and porcelain.', 'قطع مستقيم في السيراميك والبورسلان.', [
    ('Cut length', 'طول القطع', '600 mm', '900 to 1,200 mm for large format'),
    ('Type', 'النوع', 'Manual push', 'Manual with breaker, or wet saw for porcelain'),
  ], 'manual tile cutter 600mm', 'large format tile cutter 1200mm', cordless: false),
  ToolGuide('multimeter', 'Multimeter', 'جهاز قياس متعدد', 'Checking voltage, continuity and current.', 'قياس الجهد والاستمرارية والتيار.', [
    ('Rating', 'التصنيف', 'CAT III 600 V', 'CAT IV 600 V / CAT III 1000 V'),
    ('Features', 'الميزات', 'Auto range', 'True RMS, clamp for current'),
  ], 'auto range multimeter CAT III', 'true RMS clamp meter CAT IV', cordless: false),
];

/// Default store search links. {q} is replaced by the search words. The
/// affiliate tag is added once the partner account exists; the remote config
/// file can change these without a new app version.
const defaultStores = [
  {'name': 'Amazon.com', 'url': 'https://www.amazon.com/s?k={q}&tag={tag}', 'tag': ''},
  {'name': 'Amazon.ae', 'url': 'https://www.amazon.ae/s?k={q}&tag={tag}', 'tag': ''},
  {'name': 'Amazon.sa', 'url': 'https://www.amazon.sa/s?k={q}&tag={tag}', 'tag': ''},
  {'name': 'Amazon.co.uk', 'url': 'https://www.amazon.co.uk/s?k={q}&tag={tag}', 'tag': ''},
];

String storeLink(Map<String, dynamic> store, String query) {
  final url = (store['url'] as String).replaceAll('{q}', Uri.encodeQueryComponent(query));
  final tag = (store['tag'] as String?) ?? '';
  return tag.isEmpty ? url.replaceAll(RegExp(r'[&?]tag=\{tag\}'), '') : url.replaceAll('{tag}', Uri.encodeQueryComponent(tag));
}

/// Total cost of owning versus renting, per year.
({double buyPerYear, double rentPerYear, double breakEvenDays}) rentOrBuy({
  required double price,
  required double resalePct,
  required double years,
  required double maintenancePerYear,
  required double daysPerYear,
  required double rentPerDay,
}) {
  final own = years > 0 ? (price * (1 - resalePct / 100)) / years + maintenancePerYear : 0.0;
  final rent = daysPerYear * rentPerDay;
  final be = rentPerDay > 0 ? own / rentPerDay : 0.0;
  return (buyPerYear: own, rentPerYear: rent, breakEvenDays: be);
}
