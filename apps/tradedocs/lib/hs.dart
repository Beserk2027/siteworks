import 'package:site_core/site_core.dart';

/// Common HS 4-digit headings for construction and general trading, with
/// search words. A starting point only: the national tariff and customs
/// broker decide the final 6 to 12 digit code.
class Hs {
  const Hs(this.code, this.en, this.ar, this.words);
  final String code, en, ar, words;
}

const hsTable = <Hs>[
  Hs('2505', 'Natural sands', 'الرمال الطبيعية', 'sand silica رمل'),
  Hs('2517', 'Gravel, crushed stone, aggregate', 'الحصى والحجر المكسر', 'gravel aggregate crushed stone حصى بحص ركام'),
  Hs('2520', 'Gypsum, plasters', 'الجبس', 'gypsum plaster جبس'),
  Hs('2523', 'Portland and other hydraulic cement', 'الأسمنت', 'cement portland clinker أسمنت اسمنت'),
  Hs('3208', 'Paints and varnishes, solvent based', 'دهانات وورنيش بمذيبات', 'paint enamel varnish solvent oil دهان زيتي'),
  Hs('3209', 'Paints and varnishes, water based', 'دهانات وورنيش مائية', 'paint emulsion water acrylic دهان مائي بلاستيك'),
  Hs('3214', 'Putty, mastics, fillers, sealants', 'المعاجين ومواد الحشو والسيليكون', 'putty filler sealant silicone mastic معجون سيليكون'),
  Hs('3824', 'Mortars, concretes, construction chemicals', 'المونة والخرسانة والكيماويات', 'mortar admixture grout tile adhesive مونة لاصق بلاط كيماويات'),
  Hs('3917', 'Plastic tubes, pipes, fittings', 'أنابيب ووصلات بلاستيك', 'pvc upvc ppr hdpe pipe fitting أنابيب بلاستيك'),
  Hs('3918', 'Plastic floor coverings (vinyl)', 'أرضيات بلاستيكية (فينيل)', 'vinyl flooring spc lvt أرضيات فينيل'),
  Hs('3920', 'Plastic sheets and films', 'ألواح وأغشية بلاستيك', 'plastic sheet film polyethylene نايلون ألواح'),
  Hs('3922', 'Plastic baths, sinks, toilet seats', 'أحواض ومقاعد حمام بلاستيك', 'plastic bath tub toilet seat'),
  Hs('3925', 'Plastic builders\' ware (tanks, doors, windows)', 'أدوات بناء بلاستيكية (خزانات، أبواب)', 'water tank upvc door window plastic خزان'),
  Hs('4011', 'New rubber tyres', 'إطارات مطاطية جديدة', 'tyre tire إطار كفر'),
  Hs('4407', 'Sawn wood', 'الخشب المنشور', 'timber lumber sawn wood خشب'),
  Hs('4411', 'Fibreboard (MDF, HDF)', 'ألواح الألياف (MDF)', 'mdf hdf fibreboard'),
  Hs('4412', 'Plywood', 'الخشب الرقائقي (بلايوود)', 'plywood بلايوود معاكس'),
  Hs('4418', 'Wooden doors, windows, joinery, formwork', 'أبواب ونوافذ وأعمال نجارة خشبية', 'wooden door window formwork shuttering parquet باب خشب'),
  Hs('4818', 'Toilet paper, tissues', 'ورق الحمام والمناديل', 'tissue toilet paper napkin مناديل'),
  Hs('6403', 'Leather footwear (incl. safety boots)', 'أحذية جلدية (منها أحذية السلامة)', 'safety shoes boots footwear حذاء سلامة'),
  Hs('6506', 'Safety helmets and other headgear', 'خوذ السلامة', 'helmet hard hat خوذة'),
  Hs('6802', 'Worked building stone (marble, granite)', 'حجر البناء المشغول (رخام، جرانيت)', 'marble granite stone رخام جرانيت حجر'),
  Hs('6806', 'Mineral wool insulation', 'الصوف المعدني للعزل', 'rock wool glass wool insulation عزل صوف صخري'),
  Hs('6809', 'Plaster articles (gypsum board)', 'منتجات الجبس (ألواح جبس)', 'gypsum board plasterboard drywall جبس بورد'),
  Hs('6810', 'Cement and concrete articles (blocks, pavers)', 'منتجات الأسمنت والخرسانة (بلوك، انترلوك)', 'concrete block paver interlock precast بلوك انترلوك'),
  Hs('6811', 'Fibre-cement boards and sheets', 'ألواح الأسمنت الليفي', 'fibre cement board sheet'),
  Hs('6907', 'Ceramic and porcelain tiles', 'البلاط الخزفي والبورسلان', 'ceramic porcelain tile بلاط سيراميك بورسلان'),
  Hs('6910', 'Ceramic sinks, basins, toilets', 'المغاسل والمراحيض الخزفية', 'wc toilet basin sink sanitary ware مغسلة مرحاض أطقم حمام'),
  Hs('7005', 'Float glass', 'الزجاج المسطح', 'float glass sheet زجاج'),
  Hs('7007', 'Safety glass (tempered, laminated)', 'زجاج الأمان (مقسى، مصفح)', 'tempered laminated safety glass سيكوريت'),
  Hs('7008', 'Insulating glass units (double glazing)', 'زجاج عازل (دبل)', 'double glazing insulated glass unit'),
  Hs('7019', 'Glass fibres (fibreglass mesh)', 'ألياف زجاجية', 'fiberglass mesh glass fibre فايبر'),
  Hs('7208', 'Hot-rolled flat steel, 600 mm or wider', 'صاج حديد مدرفل على الساخن', 'steel plate hot rolled coil صاج'),
  Hs('7210', 'Coated flat steel (galvanised, coloured)', 'صاج مجلفن أو مطلي', 'galvanised galvanized ppgi coated sheet صاج مجلفن'),
  Hs('7213', 'Steel bars and rods in coils', 'قضبان حديد في لفات', 'wire rod coil'),
  Hs('7214', 'Steel bars and rods (rebar)', 'حديد التسليح', 'rebar reinforcement deformed bar حديد تسليح'),
  Hs('7216', 'Steel angles, shapes, sections (beams)', 'زوايا ومقاطع حديد (جسور)', 'angle channel beam ibeam hbeam section زاوية جسر'),
  Hs('7217', 'Steel wire', 'سلك حديد', 'binding wire tie wire سلك ربط'),
  Hs('7306', 'Steel tubes and hollow sections', 'أنابيب ومقاطع حديد مجوفة', 'steel pipe tube hollow section rhs shs مواسير'),
  Hs('7308', 'Steel structures and parts (scaffolding)', 'هياكل حديدية وأجزاؤها (سقالات)', 'structure scaffolding steel frame سقالات هيكل'),
  Hs('7314', 'Steel wire mesh, netting, fencing', 'شبك حديد وسياج', 'wire mesh fence netting شبك'),
  Hs('7317', 'Nails, tacks, staples', 'المسامير', 'nail مسمار مسامير'),
  Hs('7318', 'Screws, bolts, nuts, washers, anchors', 'البراغي والصواميل', 'screw bolt nut washer anchor برغي صامولة'),
  Hs('7408', 'Copper wire', 'سلك نحاس', 'copper wire نحاس'),
  Hs('7411', 'Copper tubes and pipes', 'أنابيب النحاس', 'copper pipe tube ac pipe أنابيب نحاس'),
  Hs('7604', 'Aluminium bars and profiles', 'قطاعات الألمنيوم', 'aluminium aluminum profile extrusion ألمنيوم قطاعات'),
  Hs('7610', 'Aluminium structures, doors, windows', 'هياكل وأبواب ونوافذ ألمنيوم', 'aluminium door window curtain wall باب ألمنيوم'),
  Hs('8205', 'Hand tools', 'العدد اليدوية', 'hand tool hammer spanner wrench شاكوش مفتاح'),
  Hs('8414', 'Fans, pumps for air, compressors', 'المراوح والضواغط', 'fan compressor blower مروحة كمبروسر'),
  Hs('8415', 'Air conditioning machines', 'أجهزة التكييف', 'air conditioner ac split مكيف تكييف'),
  Hs('8418', 'Refrigerators, freezers, chillers', 'الثلاجات والمجمدات', 'fridge refrigerator freezer chiller ثلاجة'),
  Hs('8426', 'Cranes', 'الرافعات', 'crane tower crane رافعة كرين'),
  Hs('8427', 'Forklift trucks', 'الرافعات الشوكية', 'forklift فوركلفت'),
  Hs('8429', 'Excavators, bulldozers, loaders', 'الحفارات والجرافات', 'excavator bulldozer loader حفار جرافة شيول'),
  Hs('8467', 'Power tools for hand use', 'العدد الكهربائية اليدوية', 'drill grinder saw power tool دريل صاروخ'),
  Hs('8474', 'Concrete mixers, crushers', 'خلاطات الخرسانة والكسارات', 'concrete mixer crusher خلاطة'),
  Hs('8481', 'Taps, valves', 'الحنفيات والصمامات', 'tap faucet valve mixer حنفية خلاط صمام محبس'),
  Hs('8502', 'Generating sets (generators)', 'مولدات الكهرباء', 'generator genset مولد'),
  Hs('8504', 'Transformers, power supplies, inverters', 'المحولات ومزودات الطاقة', 'transformer inverter ups محول'),
  Hs('8536', 'Switches, sockets, breakers (up to 1,000 V)', 'المفاتيح والأفياش والقواطع', 'switch socket breaker mcb plug مفتاح فيش قاطع'),
  Hs('8537', 'Electrical boards and panels', 'لوحات التوزيع الكهربائية', 'distribution board panel db لوحة'),
  Hs('8544', 'Insulated wire and cable', 'الأسلاك والكابلات المعزولة', 'cable wire كابل أسلاك'),
  Hs('8703', 'Cars', 'السيارات', 'car vehicle سيارة'),
  Hs('8708', 'Vehicle parts', 'قطع غيار السيارات', 'auto parts spare parts قطع غيار'),
  Hs('9401', 'Seats and chairs', 'المقاعد والكراسي', 'chair seat sofa كرسي'),
  Hs('9403', 'Other furniture', 'الأثاث', 'furniture desk cabinet table أثاث طاولة'),
  Hs('9405', 'Lights and luminaires', 'الإنارة والكشافات', 'light lamp led luminaire إنارة كشاف'),
  Hs('1006', 'Rice', 'الأرز', 'rice أرز رز'),
  Hs('1101', 'Wheat flour', 'دقيق القمح', 'flour wheat طحين دقيق'),
  Hs('1511', 'Palm oil', 'زيت النخيل', 'palm oil زيت'),
  Hs('1701', 'Sugar', 'السكر', 'sugar سكر'),
  Hs('2201', 'Drinking water', 'مياه الشرب', 'water bottled ماء مياه'),
  Hs('2710', 'Petroleum oils, lubricants', 'الزيوت البترولية ومواد التشحيم', 'lubricant oil diesel زيت محرك'),
  Hs('3401', 'Soap', 'الصابون', 'soap صابون'),
  Hs('3402', 'Detergents, cleaning products', 'المنظفات', 'detergent cleaner منظف'),
];

List<Hs> searchHs(String q) {
  final words = q.toLowerCase().split(RegExp(r'\s+')).where((w) => w.length > 1).toList();
  if (words.isEmpty) return [];
  final scored = <(Hs, int)>[];
  for (final h in hsTable) {
    final hay = '${h.code} ${h.en} ${h.ar} ${pick(h.en, h.ar)} ${h.words}'.toLowerCase();
    final score = words.where(hay.contains).length;
    if (score > 0) scored.add((h, score));
  }
  scored.sort((a, b) => b.$2.compareTo(a.$2));
  return scored.map((e) => e.$1).take(8).toList();
}

/// Landed cost of an import shipment.
({double cif, double duty, double vat, double landed, double unitCost, double sellPrice}) landedCost({
  required double goods,
  required double freight,
  required double insurancePct,
  required double dutyPct,
  required double vatPct,
  required double otherFees,
  required double units,
  required double marginPct,
}) {
  final insurance = (goods + freight) * insurancePct / 100;
  final cif = goods + freight + insurance;
  final duty = cif * dutyPct / 100;
  final vat = (cif + duty) * vatPct / 100;
  final landed = cif + duty + vat + otherFees;
  final unit = units > 0 ? landed / units : 0.0;
  return (cif: cif, duty: duty, vat: vat, landed: landed, unitCost: unit, sellPrice: unit * (1 + marginPct / 100));
}
