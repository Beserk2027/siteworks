/// Unit tables. Each unit stores how many base units one of it equals.
class Unit {
  const Unit(this.symbol, this.en, this.ar, this.toBase, {this.offset = 0});
  final String symbol;
  final String en;
  final String ar;
  final double toBase;

  /// Only used for temperature: base = value * toBase + offset.
  final double offset;
}

class Quantity {
  const Quantity(this.en, this.ar, this.units);
  final String en;
  final String ar;
  final List<Unit> units;

  double convert(double v, Unit from, Unit to) =>
      ((v * from.toBase + from.offset) - to.offset) / to.toBase;
}

const quantities = <Quantity>[
  Quantity('Length', 'الطول', [
    Unit('mm', 'Millimetre', 'مليمتر', 0.001),
    Unit('cm', 'Centimetre', 'سنتيمتر', 0.01),
    Unit('m', 'Metre', 'متر', 1),
    Unit('km', 'Kilometre', 'كيلومتر', 1000),
    Unit('in', 'Inch', 'إنش', 0.0254),
    Unit('ft', 'Foot', 'قدم', 0.3048),
    Unit('yd', 'Yard', 'ياردة', 0.9144),
    Unit('mi', 'Mile', 'ميل', 1609.344),
  ]),
  Quantity('Area', 'المساحة', [
    Unit('m²', 'Square metre', 'متر مربع', 1),
    Unit('cm²', 'Square centimetre', 'سنتيمتر مربع', 0.0001),
    Unit('ft²', 'Square foot', 'قدم مربع', 0.09290304),
    Unit('yd²', 'Square yard', 'ياردة مربعة', 0.83612736),
    Unit('ha', 'Hectare', 'هكتار', 10000),
    Unit('acre', 'Acre', 'فدان إنجليزي', 4046.8564224),
    Unit('dunam', 'Dunam', 'دونم', 1000),
  ]),
  Quantity('Volume', 'الحجم', [
    Unit('m³', 'Cubic metre', 'متر مكعب', 1),
    Unit('L', 'Litre', 'لتر', 0.001),
    Unit('ft³', 'Cubic foot', 'قدم مكعب', 0.028316846592),
    Unit('yd³', 'Cubic yard', 'ياردة مكعبة', 0.764554857984),
    Unit('US gal', 'US gallon', 'جالون أمريكي', 0.003785411784),
    Unit('Imp gal', 'Imperial gallon', 'جالون إمبراطوري', 0.00454609),
    Unit('bbl', 'Oil barrel', 'برميل نفط', 0.158987294928),
  ]),
  Quantity('Weight', 'الوزن', [
    Unit('g', 'Gram', 'غرام', 0.001),
    Unit('kg', 'Kilogram', 'كيلوغرام', 1),
    Unit('t', 'Tonne', 'طن متري', 1000),
    Unit('lb', 'Pound', 'رطل', 0.45359237),
    Unit('oz', 'Ounce', 'أونصة', 0.028349523125),
    Unit('US ton', 'Short ton', 'طن أمريكي', 907.18474),
    Unit('long ton', 'Long ton', 'طن طويل', 1016.0469088),
  ]),
  Quantity('Pressure', 'الضغط', [
    Unit('Pa', 'Pascal', 'باسكال', 1),
    Unit('kPa', 'Kilopascal', 'كيلوباسكال', 1000),
    Unit('MPa', 'Megapascal (N/mm²)', 'ميغاباسكال', 1e6),
    Unit('bar', 'Bar', 'بار', 1e5),
    Unit('psi', 'Pound per sq inch', 'رطل لكل إنش مربع', 6894.757293168),
    Unit('kg/cm²', 'Kilogram per cm²', 'كغ/سم²', 98066.5),
  ]),
  Quantity('Temperature', 'الحرارة', [
    Unit('°C', 'Celsius', 'درجة مئوية', 1),
    Unit('°F', 'Fahrenheit', 'فهرنهايت', 5 / 9, offset: -160 / 9),
    Unit('K', 'Kelvin', 'كلفن', 1, offset: -273.15),
  ]),
  Quantity('Speed', 'السرعة', [
    Unit('m/s', 'Metre per second', 'متر/ثانية', 1),
    Unit('km/h', 'Kilometre per hour', 'كم/ساعة', 1 / 3.6),
    Unit('mph', 'Mile per hour', 'ميل/ساعة', 0.44704),
    Unit('kn', 'Knot', 'عقدة', 1852 / 3600),
  ]),
  Quantity('Flow', 'التدفق', [
    Unit('L/s', 'Litre per second', 'لتر/ثانية', 0.001),
    Unit('m³/h', 'Cubic metre per hour', 'م³/ساعة', 1 / 3600),
    Unit('US gpm', 'US gallon per minute', 'جالون/دقيقة', 0.003785411784 / 60),
    Unit('cfm', 'Cubic foot per minute', 'قدم³/دقيقة', 0.028316846592 / 60),
  ]),
  Quantity('Power', 'القدرة', [
    Unit('W', 'Watt', 'واط', 1),
    Unit('kW', 'Kilowatt', 'كيلوواط', 1000),
    Unit('hp', 'Horsepower', 'حصان', 745.69987158),
    Unit('BTU/h', 'BTU per hour', 'وحدة حرارية/ساعة', 0.29307107),
    Unit('TR', 'Ton of refrigeration', 'طن تبريد', 3516.8528421),
  ]),
];

/// Standard rebar sizes: diameter (mm) -> kg per metre (d²/162.2).
const rebarSizes = [6, 8, 10, 12, 14, 16, 18, 20, 22, 25, 28, 32, 36, 40];
double rebarKgPerM(num d) => d * d / 162.2;

/// Sheet metal gauges (steel, Manufacturers' Standard) -> thickness in mm.
const sheetGauges = {
  10: 3.416, 11: 3.038, 12: 2.657, 13: 2.278, 14: 1.897, 16: 1.519,
  18: 1.214, 20: 0.912, 22: 0.759, 24: 0.607, 26: 0.455, 28: 0.378, 30: 0.305,
};

class ContainerType {
  const ContainerType(this.name, this.ar, this.cbm, this.payloadKg, this.l, this.w, this.h);
  final String name, ar;
  final double cbm;
  final double payloadKg;
  final double l, w, h; // internal metres
}

/// Typical internal sizes and payloads. Exact figures vary by owner.
const containers = [
  ContainerType("20' standard", 'حاوية 20 قدماً عادية', 33.2, 28200, 5.90, 2.35, 2.39),
  ContainerType("40' standard", 'حاوية 40 قدماً عادية', 67.7, 26700, 12.03, 2.35, 2.39),
  ContainerType("40' high cube", 'حاوية 40 قدماً عالية (هاي كيوب)', 76.4, 26500, 12.03, 2.35, 2.69),
];

class Incoterm {
  const Incoterm(this.code, this.en, this.ar, this.riskEn, this.riskAr);
  final String code, en, ar, riskEn, riskAr;
}

/// Plain-language summaries written for this app (Incoterms® is a trademark
/// of the ICC; buyers should read the official rules for contracts).
const incoterms = [
  Incoterm('EXW', 'Ex Works', 'تسليم أرض المصنع',
      'Buyer collects at the seller\'s premises and handles everything after that.',
      'يستلم المشتري البضاعة من موقع البائع ويتحمل كل ما بعد ذلك.'),
  Incoterm('FCA', 'Free Carrier', 'تسليم الناقل',
      'Seller hands export-cleared goods to the buyer\'s carrier at a named place.',
      'يسلم البائع البضاعة مخلّصة للتصدير إلى ناقل المشتري في مكان محدد.'),
  Incoterm('FAS', 'Free Alongside Ship', 'تسليم بجانب السفينة',
      'Seller places goods next to the ship at the port of loading. Sea freight only.',
      'يضع البائع البضاعة بجانب السفينة في ميناء الشحن. للشحن البحري فقط.'),
  Incoterm('FOB', 'Free On Board', 'تسليم على ظهر السفينة',
      'Risk passes when goods are on board the ship. Buyer pays sea freight.',
      'تنتقل المخاطر عند تحميل البضاعة على السفينة. يدفع المشتري الشحن البحري.'),
  Incoterm('CFR', 'Cost and Freight', 'التكلفة والشحن',
      'Seller pays sea freight to the destination port; risk passes at loading.',
      'يدفع البائع الشحن البحري إلى ميناء الوصول، وتنتقل المخاطر عند التحميل.'),
  Incoterm('CIF', 'Cost, Insurance and Freight', 'التكلفة والتأمين والشحن',
      'Like CFR, plus the seller buys minimum cargo insurance for the buyer.',
      'مثل CFR، ويشتري البائع أيضاً الحد الأدنى من التأمين على البضاعة لصالح المشتري.'),
  Incoterm('CPT', 'Carriage Paid To', 'أجور النقل مدفوعة إلى',
      'Seller pays carriage to a named place; risk passes at the first carrier.',
      'يدفع البائع أجور النقل إلى مكان محدد، وتنتقل المخاطر عند الناقل الأول.'),
  Incoterm('CIP', 'Carriage and Insurance Paid To', 'أجور النقل والتأمين مدفوعة إلى',
      'Like CPT, plus the seller buys broad cargo insurance.',
      'مثل CPT مع تأمين شامل على البضاعة يشتريه البائع.'),
  Incoterm('DAP', 'Delivered at Place', 'التسليم في المكان',
      'Seller delivers to the named place, ready for unloading. Buyer pays import duty.',
      'يسلم البائع البضاعة في المكان المحدد جاهزة للتفريغ. يدفع المشتري رسوم الاستيراد.'),
  Incoterm('DPU', 'Delivered at Place Unloaded', 'التسليم في المكان مع التفريغ',
      'Like DAP, but the seller also unloads the goods.',
      'مثل DAP لكن البائع يتولى التفريغ أيضاً.'),
  Incoterm('DDP', 'Delivered Duty Paid', 'التسليم مع دفع الرسوم',
      'Seller delivers and pays import duty and taxes. Most work for the seller.',
      'يسلم البائع ويدفع رسوم وضرائب الاستيراد. أكبر التزام على البائع.'),
];
