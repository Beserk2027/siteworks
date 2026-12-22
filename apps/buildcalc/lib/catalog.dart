import 'dart:math' as math;

import 'model.dart';

const _waste = Field('waste', 'Waste allowance', 'نسبة الهدر', UnitKind.percent, 5);
const _count = Field('n', 'Quantity', 'العدد', UnitKind.count, 1);

const _mixes = [
  Choice('C15 (1:2:4)', '\u200EC15 (1:2:4)\u200E'),
  Choice('C20 (1:1.5:3)', '\u200EC20 (1:1.5:3)\u200E'),
  Choice('C25 (1:1:2)', '\u200EC25 (1:1:2)\u200E'),
];
const _mixParts = [
  [1.0, 2.0, 4.0],
  [1.0, 1.5, 3.0],
  [1.0, 1.0, 2.0],
];
const _mortarMixes = [
  Choice('1:3', '1:3'),
  Choice('1:4', '1:4'),
  Choice('1:5', '1:5'),
  Choice('1:6', '1:6'),
];

/// Cement bags, sand and aggregate for a wet concrete volume.
List<Out> concreteMaterials(double wet, int mix) {
  final p = _mixParts[mix.clamp(0, 2)];
  final total = p[0] + p[1] + p[2];
  final dry = wet * dryFactor;
  final cementM3 = dry * p[0] / total;
  final bags = cementM3 * cementDensity / cementBagKg;
  return [
    Out('Cement (50 kg bags)', 'أسمنت (أكياس 50 كغ)', ceil(bags), UnitKind.count, decimals: 0),
    Out('Sand', 'رمل', dry * p[1] / total, UnitKind.volume),
    Out('Aggregate', 'حصى (ركام)', dry * p[2] / total, UnitKind.volume),
    Out('Water (approx.)', 'ماء (تقريبي)', cementM3 * cementDensity * 0.5, UnitKind.litres, decimals: 0),
  ];
}

List<Out> _concreteWithMix(double volume, Map<String, double> v) {
  final wet = volume * (1 + pct(v['waste']!));
  return [
    Out('Concrete volume', 'حجم الخرسانة', volume, UnitKind.volume),
    Out('Volume incl. waste', 'الحجم مع الهدر', wet, UnitKind.volume),
    ...concreteMaterials(wet, v['mix']!.round()),
  ];
}

const _mixField = Field('mix', 'Concrete mix', 'خلطة الخرسانة', UnitKind.plain, 1, choices: _mixes);

final List<Calc> catalog = [
  // Concrete
  Calc(
    id: 'slab', en: 'Concrete slab', ar: 'بلاطة خرسانية', category: Category.concrete,
    keywords: 'floor roof volume cement سقف أرضية صب',
    fields: const [
      Field('l', 'Length', 'الطول', UnitKind.length, 5),
      Field('w', 'Width', 'العرض', UnitKind.length, 4),
      Field('t', 'Thickness', 'السماكة', UnitKind.small, 150),
      _mixField, _waste,
    ],
    compute: (v) => _concreteWithMix(v['l']! * v['w']! * v['t']! / 1000, v),
  ),
  Calc(
    id: 'column', en: 'Rectangular column', ar: 'عمود مستطيل', category: Category.concrete,
    keywords: 'pillar عمود',
    fields: const [
      Field('a', 'Width', 'العرض', UnitKind.small, 300),
      Field('b', 'Depth', 'العمق', UnitKind.small, 300),
      Field('h', 'Height', 'الارتفاع', UnitKind.length, 3),
      _count, _mixField, _waste,
    ],
    compute: (v) => _concreteWithMix(v['a']! * v['b']! / 1e6 * v['h']! * v['n']!, v),
  ),
  Calc(
    id: 'round', en: 'Round column or pile', ar: 'عمود دائري أو خازوق', category: Category.concrete,
    keywords: 'circular pile cylinder دائري خازوق',
    fields: const [
      Field('d', 'Diameter', 'القطر', UnitKind.small, 400),
      Field('h', 'Height', 'الارتفاع', UnitKind.length, 3),
      _count, _mixField, _waste,
    ],
    compute: (v) {
      final r = v['d']! / 2000;
      return _concreteWithMix(math.pi * r * r * v['h']! * v['n']!, v);
    },
  ),
  Calc(
    id: 'footing', en: 'Pad footing', ar: 'قاعدة منفصلة', category: Category.concrete,
    keywords: 'foundation base أساس قاعدة',
    fields: const [
      Field('l', 'Length', 'الطول', UnitKind.length, 1.5),
      Field('w', 'Width', 'العرض', UnitKind.length, 1.5),
      Field('t', 'Depth', 'العمق', UnitKind.small, 500),
      _count, _mixField, _waste,
    ],
    compute: (v) => _concreteWithMix(v['l']! * v['w']! * v['t']! / 1000 * v['n']!, v),
  ),
  Calc(
    id: 'mix', en: 'Concrete mix materials', ar: 'مكونات الخلطة الخرسانية', category: Category.concrete,
    keywords: 'cement sand aggregate bags أسمنت رمل حصى',
    fields: const [
      Field('vol', 'Concrete volume', 'حجم الخرسانة', UnitKind.volume, 1),
      _mixField,
    ],
    compute: (v) => concreteMaterials(v['vol']!, v['mix']!.round()),
  ),
  // Masonry
  Calc(
    id: 'blocks', en: 'Block or brick wall', ar: 'جدار بلوك أو طوب', category: Category.masonry,
    keywords: 'block brick wall طابوق بلوك',
    fields: const [
      Field('l', 'Wall length', 'طول الجدار', UnitKind.length, 10),
      Field('h', 'Wall height', 'ارتفاع الجدار', UnitKind.length, 3),
      Field('open', 'Openings area', 'مساحة الفتحات', UnitKind.area, 2),
      Field('bl', 'Block length', 'طول البلوكة', UnitKind.small, 400),
      Field('bh', 'Block height', 'ارتفاع البلوكة', UnitKind.small, 200),
      Field('j', 'Mortar joint', 'سماكة الفاصل (المونة)', UnitKind.small, 10),
      _waste,
    ],
    compute: (v) {
      final area = math.max(0.0, v['l']! * v['h']! - v['open']!);
      final face = (v['bl']! + v['j']!) * (v['bh']! + v['j']!) / 1e6;
      final per = face > 0 ? 1 / face : 0.0;
      return [
        Out('Net wall area', 'صافي مساحة الجدار', area, UnitKind.area),
        Out('Blocks per m²', 'عدد البلوك لكل م²', per, UnitKind.count, decimals: 1),
        Out('Blocks needed', 'عدد البلوك المطلوب', ceil(area * per * (1 + pct(v['waste']!))), UnitKind.count, decimals: 0),
      ];
    },
  ),
  Calc(
    id: 'plaster', en: 'Plaster', ar: 'اللياسة (المحارة)', category: Category.masonry,
    keywords: 'render plaster لياسة محارة',
    fields: const [
      Field('a', 'Area', 'المساحة', UnitKind.area, 50),
      Field('t', 'Thickness', 'السماكة', UnitKind.small, 15),
      Field('mix', 'Mortar mix', 'نسبة المونة', UnitKind.plain, 1, choices: _mortarMixes),
      _waste,
    ],
    compute: (v) {
      final wet = v['a']! * v['t']! / 1000 * (1 + pct(v['waste']!));
      final dry = wet * mortarDryFactor;
      final s = 3 + v['mix']!.round();
      final cement = dry / (1 + s);
      return [
        Out('Wet mortar volume', 'حجم المونة', wet, UnitKind.volume, decimals: 3),
        Out('Cement (50 kg bags)', 'أسمنت (أكياس 50 كغ)', ceil(cement * cementDensity / cementBagKg), UnitKind.count, decimals: 0),
        Out('Sand', 'رمل', dry * s / (1 + s), UnitKind.volume),
      ];
    },
  ),
  Calc(
    id: 'screed', en: 'Floor screed', ar: 'طبقة التسوية (سكريد)', category: Category.masonry,
    keywords: 'screed floor levelling تسوية',
    fields: const [
      Field('a', 'Area', 'المساحة', UnitKind.area, 40),
      Field('t', 'Thickness', 'السماكة', UnitKind.small, 50),
      Field('mix', 'Mortar mix', 'نسبة المونة', UnitKind.plain, 1, choices: _mortarMixes),
      _waste,
    ],
    compute: (v) {
      final wet = v['a']! * v['t']! / 1000 * (1 + pct(v['waste']!));
      final dry = wet * mortarDryFactor;
      final s = 3 + v['mix']!.round();
      final cement = dry / (1 + s);
      return [
        Out('Screed volume', 'حجم السكريد', wet, UnitKind.volume),
        Out('Cement (50 kg bags)', 'أسمنت (أكياس 50 كغ)', ceil(cement * cementDensity / cementBagKg), UnitKind.count, decimals: 0),
        Out('Sand', 'رمل', dry * s / (1 + s), UnitKind.volume),
      ];
    },
  ),
  // Steel
  Calc(
    id: 'rebar', en: 'Rebar weight', ar: 'وزن حديد التسليح', category: Category.steel,
    keywords: 'rebar steel bar weight حديد تسليح',
    fields: const [
      Field('d', 'Bar diameter', 'قطر السيخ', UnitKind.small, 12),
      Field('l', 'Bar length', 'طول السيخ', UnitKind.length, 12),
      Field('n', 'Number of bars', 'عدد الأسياخ', UnitKind.count, 10),
    ],
    compute: (v) {
      final perM = v['d']! * v['d']! / 162.2;
      final len = v['l']! * v['n']!;
      return [
        Out('Weight per metre', 'الوزن لكل متر', perM, UnitKind.weight, decimals: 3),
        Out('Total length', 'الطول الكلي', len, UnitKind.length),
        Out('Total weight', 'الوزن الكلي', perM * len, UnitKind.weight),
      ];
    },
  ),
  Calc(
    id: 'mesh', en: 'Slab rebar quantity', ar: 'كمية حديد البلاطة', category: Category.steel,
    keywords: 'mesh spacing bars slab شبكة تباعد',
    fields: const [
      Field('l', 'Slab length', 'طول البلاطة', UnitKind.length, 6),
      Field('w', 'Slab width', 'عرض البلاطة', UnitKind.length, 4),
      Field('s', 'Bar spacing', 'تباعد الأسياخ', UnitKind.small, 200),
      Field('c', 'Cover', 'الغطاء الخرساني', UnitKind.small, 25),
      Field('d', 'Bar diameter', 'قطر السيخ', UnitKind.small, 10),
      Field('layers', 'Layers', 'عدد الطبقات', UnitKind.count, 1),
    ],
    compute: (v) {
      final c = v['c']! / 1000, s = v['s']! / 1000;
      final lx = math.max(0.0, v['l']! - 2 * c), ly = math.max(0.0, v['w']! - 2 * c);
      final nAlongL = s > 0 ? (ly / s).floorToDouble() + 1 : 0.0; // bars running along length
      final nAlongW = s > 0 ? (lx / s).floorToDouble() + 1 : 0.0;
      final total = (nAlongL * lx + nAlongW * ly) * v['layers']!;
      return [
        Out('Bars along length', 'الأسياخ في اتجاه الطول', nAlongL * v['layers']!, UnitKind.count, decimals: 0),
        Out('Bars along width', 'الأسياخ في اتجاه العرض', nAlongW * v['layers']!, UnitKind.count, decimals: 0),
        Out('Total bar length', 'الطول الكلي للأسياخ', total, UnitKind.length),
        Out('Total weight', 'الوزن الكلي', total * v['d']! * v['d']! / 162.2, UnitKind.weight),
      ];
    },
  ),
  Calc(
    id: 'plate', en: 'Steel plate weight', ar: 'وزن لوح الصلب', category: Category.steel,
    keywords: 'sheet plate صاج لوح',
    fields: const [
      Field('l', 'Length', 'الطول', UnitKind.length, 2.4),
      Field('w', 'Width', 'العرض', UnitKind.length, 1.2),
      Field('t', 'Thickness', 'السماكة', UnitKind.small, 6),
      _count,
    ],
    compute: (v) => [
      Out('Weight', 'الوزن', v['l']! * v['w']! * v['t']! / 1000 * steelDensity * v['n']!, UnitKind.weight),
    ],
  ),
  Calc(
    id: 'pipe', en: 'Steel pipe weight', ar: 'وزن ماسورة الصلب', category: Category.steel,
    keywords: 'tube pipe ماسورة أنبوب',
    fields: const [
      Field('od', 'Outside diameter', 'القطر الخارجي', UnitKind.small, 114.3),
      Field('t', 'Wall thickness', 'سماكة الجدار', UnitKind.small, 6),
      Field('l', 'Length', 'الطول', UnitKind.length, 6),
      _count,
    ],
    compute: (v) {
      final od = v['od']! / 1000, t = v['t']! / 1000;
      final perM = math.pi * (od - t) * t * steelDensity;
      return [
        Out('Weight per metre', 'الوزن لكل متر', perM, UnitKind.weight),
        Out('Total weight', 'الوزن الكلي', perM * v['l']! * v['n']!, UnitKind.weight),
      ];
    },
  ),
  // Finishes
  Calc(
    id: 'tiles', en: 'Tiles', ar: 'البلاط', category: Category.finishes,
    keywords: 'tile ceramic porcelain floor بلاط سيراميك',
    fields: const [
      Field('a', 'Area', 'المساحة', UnitKind.area, 20),
      Field('tl', 'Tile length', 'طول البلاطة', UnitKind.small, 600),
      Field('tw', 'Tile width', 'عرض البلاطة', UnitKind.small, 600),
      Field('box', 'Tiles per box', 'عدد البلاط في الكرتون', UnitKind.count, 4),
      Field('waste', 'Waste allowance', 'نسبة الهدر', UnitKind.percent, 10),
    ],
    compute: (v) {
      final tile = v['tl']! * v['tw']! / 1e6;
      final n = tile > 0 ? ceil(v['a']! / tile * (1 + pct(v['waste']!))) : 0.0;
      return [
        Out('Tiles needed', 'عدد البلاط', n, UnitKind.count, decimals: 0),
        Out('Boxes', 'عدد الكراتين', v['box']! > 0 ? ceil(n / v['box']!) : 0, UnitKind.count, decimals: 0),
      ];
    },
  ),
  Calc(
    id: 'room', en: 'Room wall area', ar: 'مساحة جدران الغرفة', category: Category.finishes,
    keywords: 'room walls ceiling paint area غرفة جدران سقف',
    fields: const [
      Field('l', 'Room length', 'طول الغرفة', UnitKind.length, 4),
      Field('w', 'Room width', 'عرض الغرفة', UnitKind.length, 3.5),
      Field('h', 'Ceiling height', 'ارتفاع السقف', UnitKind.length, 3),
      Field('open', 'Doors and windows area', 'مساحة الأبواب والنوافذ', UnitKind.area, 4),
    ],
    compute: (v) {
      final walls = 2 * (v['l']! + v['w']!) * v['h']! - v['open']!;
      final ceiling = v['l']! * v['w']!;
      return [
        Out('Wall area', 'مساحة الجدران', math.max(0.0, walls), UnitKind.area),
        Out('Ceiling area', 'مساحة السقف', ceiling, UnitKind.area),
        Out('Skirting length', 'طول النعلات', 2 * (v['l']! + v['w']!), UnitKind.length),
      ];
    },
  ),
  Calc(
    id: 'paint', en: 'Paint', ar: 'الدهان', category: Category.finishes,
    keywords: 'paint coats litres دهان طلاء',
    fields: const [
      Field('a', 'Area to paint', 'المساحة المراد دهانها', UnitKind.area, 60),
      Field('coats', 'Coats', 'عدد الطبقات', UnitKind.count, 2),
      Field('cov', 'Coverage', 'معدل التغطية', UnitKind.coverage, 10),
      Field('can', 'Can size', 'حجم العبوة', UnitKind.litres, 18),
    ],
    compute: (v) {
      final l = v['cov']! > 0 ? v['a']! * v['coats']! / v['cov']! : 0.0;
      return [
        Out('Paint needed', 'كمية الدهان', l, UnitKind.litres, decimals: 1),
        Out('Cans', 'عدد العبوات', v['can']! > 0 ? ceil(l / v['can']!) : 0, UnitKind.count, decimals: 0),
      ];
    },
  ),
  // Earthwork
  Calc(
    id: 'excavation', en: 'Excavation', ar: 'الحفر', category: Category.earthwork,
    keywords: 'dig trench soil truck حفر خندق تربة شاحنة',
    fields: const [
      Field('l', 'Length', 'الطول', UnitKind.length, 10),
      Field('w', 'Width', 'العرض', UnitKind.length, 1),
      Field('d', 'Depth', 'العمق', UnitKind.length, 1.5),
      Field('swell', 'Soil swell', 'نسبة انتفاش التربة', UnitKind.percent, 25),
      Field('truck', 'Truck capacity', 'سعة الشاحنة', UnitKind.volume, 12),
    ],
    compute: (v) {
      final bank = v['l']! * v['w']! * v['d']!;
      final loose = bank * (1 + pct(v['swell']!));
      return [
        Out('Excavated volume', 'حجم الحفر', bank, UnitKind.volume),
        Out('Loose volume', 'الحجم بعد الانتفاش', loose, UnitKind.volume),
        Out('Truck loads', 'عدد النقلات', v['truck']! > 0 ? ceil(loose / v['truck']!) : 0, UnitKind.count, decimals: 0),
      ];
    },
  ),
  Calc(
    id: 'aggregate', en: 'Gravel, sand or fill', ar: 'الحصى أو الرمل أو الردم', category: Category.earthwork,
    keywords: 'gravel sand fill subbase tonnes ردم حصى رمل طن',
    fields: const [
      Field('a', 'Area', 'المساحة', UnitKind.area, 50),
      Field('t', 'Depth', 'السماكة', UnitKind.small, 150),
      Field('rho', 'Density (t/m³)', 'الكثافة (طن/م³)', UnitKind.plain, 1.6),
      Field('comp', 'Compaction allowance', 'نسبة الدمك', UnitKind.percent, 15),
    ],
    compute: (v) {
      final vol = v['a']! * v['t']! / 1000 * (1 + pct(v['comp']!));
      return [
        Out('Volume to order', 'الحجم المطلوب', vol, UnitKind.volume),
        Out('Weight', 'الوزن', vol * v['rho']!, UnitKind.tonnes),
      ];
    },
  ),
  // Geometry
  Calc(
    id: 'roof', en: 'Roof pitch and rafter', ar: 'ميل السقف وطول المرابيع', category: Category.geometry,
    keywords: 'roof pitch rafter angle ميل سقف',
    fields: const [
      Field('rise', 'Rise', 'الارتفاع', UnitKind.length, 1.5),
      Field('run', 'Run (half span)', 'المسافة الأفقية (نصف البحر)', UnitKind.length, 4),
    ],
    compute: (v) {
      final rise = v['rise']!, run = v['run']!;
      return [
        Out('Angle', 'الزاوية', run > 0 ? deg(math.atan(rise / run)) : 90, UnitKind.degrees, decimals: 1),
        Out('Pitch', 'الميل', run > 0 ? rise / run * 100 : 0, UnitKind.percent, decimals: 1),
        Out('Rafter length', 'طول المربوع', math.sqrt(rise * rise + run * run), UnitKind.length),
      ];
    },
  ),
  Calc(
    id: 'stairs', en: 'Stairs', ar: 'الدرج', category: Category.geometry,
    keywords: 'stair riser tread step درج قائمة نائمة',
    fields: const [
      Field('rise', 'Floor to floor height', 'الارتفاع بين الطابقين', UnitKind.small, 3000),
      Field('target', 'Preferred riser', 'ارتفاع القائمة المفضل', UnitKind.small, 170),
    ],
    compute: (v) {
      final n = v['target']! > 0 ? (v['rise']! / v['target']!).roundToDouble().clamp(1.0, 1000.0).toDouble() : 1.0;
      final riser = v['rise']! / n;
      final tread = math.max(0.0, 630 - 2 * riser);
      return [
        Out('Number of risers', 'عدد القوائم', n, UnitKind.count, decimals: 0),
        Out('Actual riser', 'ارتفاع القائمة الفعلي', riser, UnitKind.small, decimals: 1),
        Out('Suggested tread (2R + T = 630 mm)', 'عرض النائمة المقترح (2ق + ن = 630 مم)', tread, UnitKind.small, decimals: 0),
        Out('Total run', 'الطول الأفقي الكلي', tread * (n - 1) / 1000, UnitKind.length),
      ];
    },
  ),
  Calc(
    id: 'slope', en: 'Slope and gradient', ar: 'الميل والانحدار', category: Category.geometry,
    keywords: 'ramp drain fall gradient منحدر صرف ميل',
    fields: const [
      Field('rise', 'Rise or fall', 'فرق المنسوب', UnitKind.small, 100),
      Field('run', 'Horizontal length', 'الطول الأفقي', UnitKind.length, 10),
    ],
    compute: (v) {
      final rise = v['rise']! / 1000, run = v['run']!;
      return [
        Out('Gradient', 'نسبة الميل', run > 0 ? rise / run * 100 : 0, UnitKind.percent),
        Out('Angle', 'الزاوية', run > 0 ? deg(math.atan(rise / run)) : 90, UnitKind.degrees),
        Out('Ratio 1 in', 'النسبة 1 إلى', rise > 0 ? run / rise : 0, UnitKind.plain, decimals: 1),
      ];
    },
  ),
  Calc(
    id: 'circle', en: 'Circle area', ar: 'مساحة الدائرة', category: Category.geometry,
    keywords: 'circle round tank area دائرة',
    fields: const [Field('d', 'Diameter', 'القطر', UnitKind.length, 2)],
    compute: (v) => [
      Out('Area', 'المساحة', math.pi * v['d']! * v['d']! / 4, UnitKind.area),
      Out('Circumference', 'المحيط', math.pi * v['d']!, UnitKind.length),
    ],
  ),
  // MEP
  Calc(
    id: 'vdrop', en: 'Cable voltage drop', ar: 'هبوط الجهد في الكابل', category: Category.mep,
    keywords: 'cable voltage drop copper كابل جهد نحاس',
    fields: const [
      Field('i', 'Current', 'التيار', UnitKind.amps, 32),
      Field('l', 'Cable length (one way)', 'طول الكابل (اتجاه واحد)', UnitKind.length, 30),
      Field('a', 'Cable size', 'مقطع الكابل', UnitKind.cable, 6),
      Field('v', 'Supply voltage', 'جهد التغذية', UnitKind.volts, 230),
      Field('ph', 'System', 'النظام', UnitKind.plain, 0,
          choices: [Choice('Single phase', 'أحادي الطور'), Choice('Three phase', 'ثلاثي الأطوار')]),
    ],
    compute: (v) {
      const rho = 0.0175; // ohm·mm²/m, copper
      final k = v['ph']!.round() == 1 ? math.sqrt(3) : 2.0;
      final drop = v['a']! > 0 ? k * v['l']! * v['i']! * rho / v['a']! : 0.0;
      return [
        Out('Voltage drop', 'هبوط الجهد', drop, UnitKind.volts),
        Out('Voltage drop %', 'نسبة هبوط الجهد', v['v']! > 0 ? drop / v['v']! * 100 : 0, UnitKind.percent),
      ];
    },
  ),
  Calc(
    id: 'tank', en: 'Water tank capacity', ar: 'سعة خزان الماء', category: Category.mep,
    keywords: 'water tank litres gallons خزان ماء لتر',
    fields: const [
      Field('l', 'Length', 'الطول', UnitKind.length, 2),
      Field('w', 'Width', 'العرض', UnitKind.length, 2),
      Field('h', 'Water depth', 'عمق الماء', UnitKind.length, 1.5),
    ],
    compute: (v) => [
      Out('Capacity', 'السعة', v['l']! * v['w']! * v['h']! * 1000, UnitKind.litres, decimals: 0),
    ],
  ),
  Calc(
    id: 'pipeflow', en: 'Pipe water volume', ar: 'حجم الماء في الأنبوب', category: Category.mep,
    keywords: 'pipe volume flush fill أنبوب حجم',
    fields: const [
      Field('d', 'Inside diameter', 'القطر الداخلي', UnitKind.small, 50),
      Field('l', 'Pipe length', 'طول الأنبوب', UnitKind.length, 100),
    ],
    compute: (v) {
      final r = v['d']! / 2000;
      return [Out('Water volume', 'حجم الماء', math.pi * r * r * v['l']! * 1000, UnitKind.litres, decimals: 1)];
    },
  ),
  // Cost
  Calc(
    id: 'cost', en: 'Quick cost with VAT', ar: 'تكلفة سريعة مع الضريبة', category: Category.cost,
    keywords: 'price cost vat tax total سعر تكلفة ضريبة',
    fields: const [
      Field('q', 'Quantity', 'الكمية', UnitKind.plain, 10),
      Field('p', 'Unit price', 'سعر الوحدة', UnitKind.money, 25),
      Field('vat', 'VAT', 'ضريبة القيمة المضافة', UnitKind.percent, 5),
      Field('disc', 'Discount', 'الخصم', UnitKind.percent, 0),
    ],
    compute: (v) {
      final sub = v['q']! * v['p']! * (1 - pct(v['disc']!));
      final tax = sub * pct(v['vat']!);
      return [
        Out('Subtotal', 'المجموع الفرعي', sub, UnitKind.money),
        Out('VAT', 'الضريبة', tax, UnitKind.money),
        Out('Total', 'الإجمالي', sub + tax, UnitKind.money),
      ];
    },
  ),
  Calc(
    id: 'markup', en: 'Markup and margin', ar: 'نسبة الربح والهامش', category: Category.cost,
    keywords: 'profit margin markup selling price ربح هامش',
    fields: const [
      Field('c', 'Cost', 'التكلفة', UnitKind.money, 100),
      Field('m', 'Markup', 'نسبة الإضافة', UnitKind.percent, 20),
    ],
    compute: (v) {
      final sell = v['c']! * (1 + pct(v['m']!));
      return [
        Out('Selling price', 'سعر البيع', sell, UnitKind.money),
        Out('Profit', 'الربح', sell - v['c']!, UnitKind.money),
        Out('Margin', 'الهامش', sell > 0 ? (sell - v['c']!) / sell * 100 : 0, UnitKind.percent),
      ];
    },
  ),
];
