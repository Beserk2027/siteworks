/// Safety content written for this app. General guidance only: site rules,
/// local law and the employer's method statements take priority.
class Checklist {
  const Checklist(this.id, this.en, this.ar, this.items);
  final String id, en, ar;
  final List<(String, String)> items;
}

class Talk {
  const Talk(this.en, this.ar, this.points);
  final String en, ar;
  final List<(String, String)> points;
}

const checklists = <Checklist>[
  Checklist('scaffold', 'Scaffolding', 'السقالات', [
    ('Scaffold tag is green and inspected within 7 days', 'بطاقة السقالة خضراء وتم فحصها خلال 7 أيام'),
    ('Base plates and sole boards on firm, level ground', 'القواعد والألواح على أرض صلبة ومستوية'),
    ('Guardrails, mid-rails and toe boards fitted', 'الحواجز العلوية والوسطى وألواح القدم مركبة'),
    ('Platforms fully boarded, no gaps or loose boards', 'المنصات مغطاة بالكامل دون فراغات أو ألواح مفكوكة'),
    ('Safe access ladder secured and extends 1 m above platform', 'السلم مثبت ويرتفع متراً فوق المنصة'),
    ('Ties and bracing in place as per design', 'الروابط والدعامات في مكانها حسب التصميم'),
    ('No overloading of materials on platforms', 'لا تحميل زائد للمواد على المنصات'),
  ]),
  Checklist('height', 'Working at height', 'العمل على ارتفاع', [
    ('Permit to work issued where required', 'تصريح العمل صادر عند الحاجة'),
    ('Full-body harness inspected and worn correctly', 'حزام الأمان الكامل مفحوص ومرتدى بشكل صحيح'),
    ('Lanyard anchored to a rated anchor point above the worker', 'حبل الأمان مثبت بنقطة تثبيت معتمدة فوق العامل'),
    ('Openings and edges protected or covered', 'الفتحات والحواف محمية أو مغطاة'),
    ('Tools tethered or area below barricaded', 'الأدوات مربوطة أو المنطقة أسفلها محاطة'),
    ('Rescue plan known by the team', 'خطة الإنقاذ معروفة للفريق'),
  ]),
  Checklist('excavation', 'Excavation and trenches', 'الحفريات والخنادق', [
    ('Underground services located and marked before digging', 'تحديد الخدمات تحت الأرض ووضع علامات عليها قبل الحفر'),
    ('Sides sloped, benched or shored above 1.2 m depth', 'الجوانب مائلة أو مدرّجة أو مدعومة لعمق يزيد عن 1.2 م'),
    ('Spoil kept at least 1 m from the edge', 'ناتج الحفر على بعد متر على الأقل من الحافة'),
    ('Edge barriers and signs in place', 'حواجز وعلامات على الحافة'),
    ('Safe access ladder every 15 m of trench', 'سلم آمن كل 15 م من الخندق'),
    ('Daily inspection by a competent person recorded', 'فحص يومي موثق من شخص مختص'),
  ]),
  Checklist('hotwork', 'Hot work (welding, cutting)', 'الأعمال الساخنة (لحام وقطع)', [
    ('Hot work permit issued and displayed', 'تصريح الأعمال الساخنة صادر ومعروض في الموقع'),
    ('Combustibles removed or covered within 10 m', 'إزالة أو تغطية المواد القابلة للاشتعال ضمن 10 م'),
    ('Fire extinguisher within reach', 'طفاية حريق في متناول اليد'),
    ('Fire watch assigned during and 30 min after work', 'مراقب حريق أثناء العمل و30 دقيقة بعده'),
    ('Gas cylinders upright, chained, with flashback arrestors', 'أسطوانات الغاز قائمة ومربوطة ومزودة بمانع ارتداد اللهب'),
    ('Welding screen and correct face shield used', 'استخدام حاجز اللحام وواقي الوجه المناسب'),
  ]),
  Checklist('lifting', 'Lifting operations', 'عمليات الرفع', [
    ('Lift plan approved; load weight known', 'خطة الرفع معتمدة ووزن الحمولة معروف'),
    ('Crane and operator certificates valid', 'شهادات الرافعة والمشغل سارية'),
    ('Slings, shackles and hooks inspected and tagged', 'الحمّالات والشواكل والخطاطيف مفحوصة وعليها بطاقات'),
    ('Outriggers fully extended on firm ground or pads', 'الأرجل الداعمة ممدودة بالكامل على أرض صلبة أو قواعد'),
    ('Exclusion zone set; no one under the load', 'منطقة محظورة محددة ولا أحد تحت الحمولة'),
    ('Banksman / signaller assigned and in radio contact', 'مسؤول إشارة معين وعلى اتصال لاسلكي'),
  ]),
  Checklist('electrical', 'Temporary electrics', 'الكهرباء المؤقتة', [
    ('Distribution boards closed, labelled and earthed', 'لوحات التوزيع مغلقة ومعلمة ومؤرضة'),
    ('RCD / earth leakage protection tested', 'اختبار قاطع التسرب الأرضي'),
    ('Cables off the floor or protected from damage', 'الكابلات مرفوعة عن الأرض أو محمية'),
    ('Portable tools inspected and tagged', 'الأدوات الكهربائية المحمولة مفحوصة ومعلمة'),
    ('No damaged plugs, joints or exposed conductors', 'لا توجد مقابس أو وصلات تالفة ولا موصلات مكشوفة'),
    ('Lock-out / tag-out used during electrical work', 'استخدام العزل والقفل أثناء الأعمال الكهربائية'),
  ]),
  Checklist('housekeeping', 'Housekeeping and fire', 'النظافة والحريق', [
    ('Walkways and exits clear', 'الممرات والمخارج خالية'),
    ('Waste removed to skips daily', 'نقل المخلفات إلى الحاويات يومياً'),
    ('Fire extinguishers in place and in date', 'طفايات الحريق في مكانها وصالحة'),
    ('Assembly point signed and known', 'نقطة التجمع معلمة ومعروفة'),
    ('Flammables stored in a ventilated, signed area', 'المواد القابلة للاشتعال مخزنة في مكان جيد التهوية وعليه لافتات'),
    ('Drinking water and shade available', 'مياه الشرب والظل متوفرة'),
  ]),
  Checklist('ppe', 'PPE check', 'فحص معدات الوقاية', [
    ('Hard hats worn and in good condition', 'الخوذ مرتداة وبحالة جيدة'),
    ('Safety shoes worn by all', 'الجميع يرتدي أحذية السلامة'),
    ('Hi-vis vests worn', 'السترات العاكسة مرتداة'),
    ('Eye protection for cutting, grinding and drilling', 'حماية العين عند القطع والجلخ والحفر'),
    ('Gloves suited to the task', 'قفازات مناسبة للعمل'),
    ('Hearing protection in noisy areas', 'حماية السمع في الأماكن الصاخبة'),
  ]),
];

const talks = <Talk>[
  Talk('Heat stress', 'الإجهاد الحراري', [
    ('Drink water every 15 to 20 minutes, even when not thirsty.', 'اشرب الماء كل 15 إلى 20 دقيقة حتى إن لم تشعر بالعطش.'),
    ('Take breaks in the shade during the hottest hours.', 'خذ استراحات في الظل خلال أشد الساعات حرارة.'),
    ('Know the signs: dizziness, headache, confusion, no sweating.', 'اعرف العلامات: دوار، صداع، تشوش، توقف التعرق.'),
    ('If a colleague shows signs, move them to shade, cool them and call for help.', 'إذا ظهرت العلامات على زميل، انقله إلى الظل وبرّده واطلب المساعدة.'),
  ]),
  Talk('Ladders', 'السلالم', [
    ('Check the ladder before use: feet, rungs, locks.', 'افحص السلم قبل الاستخدام: القواعد والدرجات والأقفال.'),
    ('Set at a 1 in 4 angle and tie or foot it.', 'ضعه بميل 1 إلى 4 واربطه أو ثبّت قاعدته.'),
    ('Keep three points of contact; do not carry loads in your hands.', 'حافظ على ثلاث نقاط تلامس ولا تحمل أغراضاً بيديك.'),
    ('Ladders are for short, light work only. Use a platform for longer jobs.', 'السلالم للأعمال القصيرة والخفيفة فقط. استخدم منصة للأعمال الأطول.'),
  ]),
  Talk('Manual handling', 'المناولة اليدوية', [
    ('Plan the lift: weight, route, where it goes.', 'خطط للرفع: الوزن والمسار ومكان الوضع.'),
    ('Bend your knees, keep your back straight and the load close.', 'اثنِ ركبتيك وأبقِ ظهرك مستقيماً والحمولة قريبة.'),
    ('Do not twist while carrying. Turn with your feet.', 'لا تلوِ جذعك أثناء الحمل. استدر بقدميك.'),
    ('Ask for help or use a trolley for heavy or awkward items.', 'اطلب المساعدة أو استخدم عربة للأحمال الثقيلة.'),
  ]),
  Talk('Falling objects', 'الأجسام الساقطة', [
    ('Always wear a hard hat in the work area.', 'ارتدِ الخوذة دائماً في منطقة العمل.'),
    ('Tie tools when working at height.', 'اربط الأدوات عند العمل على ارتفاع.'),
    ('Keep toe boards in place and do not stack materials near edges.', 'أبقِ ألواح القدم في مكانها ولا تكدس المواد قرب الحواف.'),
    ('Never walk under a suspended load.', 'لا تمر أبداً تحت حمولة معلقة.'),
  ]),
  Talk('Power tools', 'الأدوات الكهربائية', [
    ('Inspect cables and guards before use.', 'افحص الكابلات والواقيات قبل الاستخدام.'),
    ('Use the right disc or bit for the material.', 'استخدم القرص أو اللقمة المناسبة للمادة.'),
    ('Unplug before changing discs or bits.', 'افصل الكهرباء قبل تغيير الأقراص أو اللقم.'),
    ('Wear eye protection and keep others clear of sparks.', 'ارتدِ حماية العين وأبعد الآخرين عن الشرر.'),
  ]),
  Talk('Slips, trips and falls', 'الانزلاق والتعثر والسقوط', [
    ('Keep walkways clear of cables, offcuts and tools.', 'أبقِ الممرات خالية من الكابلات والمخلفات والأدوات.'),
    ('Clean up spills straight away.', 'نظف الانسكابات فوراً.'),
    ('Use proper lighting in stairways and basements.', 'استخدم إضاءة مناسبة في السلالم والأقبية.'),
    ('Report damaged floors or missing covers.', 'أبلغ عن الأرضيات التالفة أو الأغطية المفقودة.'),
  ]),
  Talk('Fire prevention', 'الوقاية من الحريق', [
    ('Keep fuel, paints and solvents in a ventilated store.', 'احفظ الوقود والدهانات والمذيبات في مخزن جيد التهوية.'),
    ('No smoking outside the marked area.', 'ممنوع التدخين خارج المنطقة المحددة.'),
    ('Know where the nearest extinguisher and exit are.', 'اعرف مكان أقرب طفاية ومخرج.'),
    ('Raise the alarm first, then fight small fires only if trained and safe.', 'أطلق الإنذار أولاً ثم كافح الحرائق الصغيرة فقط إن كنت مدرباً وآمناً.'),
  ]),
  Talk('Vehicles and plant', 'المركبات والمعدات', [
    ('Stay out of blind spots; make eye contact with the driver.', 'ابتعد عن النقاط العمياء وتواصل بالنظر مع السائق.'),
    ('Use marked pedestrian routes.', 'استخدم ممرات المشاة المحددة.'),
    ('Reversing vehicles need a banksman.', 'رجوع المركبات إلى الخلف يحتاج إلى مسؤول إشارة.'),
    ('Only trained, authorised people operate plant.', 'لا يشغل المعدات إلا المدربون والمصرح لهم.'),
  ]),
  Talk('Dust and silica', 'الغبار والسيليكا', [
    ('Cutting concrete, block and stone makes harmful dust.', 'قطع الخرسانة والبلوك والحجر ينتج غباراً ضاراً.'),
    ('Use water suppression or dust extraction on tools.', 'استخدم الرش بالماء أو شفط الغبار في الأدوات.'),
    ('Wear a fitted FFP3 or equivalent mask.', 'ارتدِ كمامة FFP3 أو ما يعادلها بمقاس مناسب.'),
    ('Do not dry sweep; vacuum or wet clean.', 'لا تكنس جافاً؛ استخدم الشفط أو التنظيف الرطب.'),
  ]),
  Talk('Report near misses', 'الإبلاغ عن الحوادث الوشيكة', [
    ('A near miss is a warning that the next time someone may be hurt.', 'الحادث الوشيك تحذير بأن شخصاً قد يُصاب في المرة القادمة.'),
    ('Report it the same day, with a photo if possible.', 'أبلغ عنه في نفس اليوم مع صورة إن أمكن.'),
    ('Reporting is about fixing the cause, not blaming people.', 'الإبلاغ لإصلاح السبب وليس لإلقاء اللوم.'),
    ('Share what was learned at the next toolbox talk.', 'شارك الدروس المستفادة في الاجتماع التالي.'),
  ]),
  Talk('Electrical safety', 'السلامة الكهربائية', [
    ('Treat every cable as live until proven dead.', 'تعامل مع كل كابل كأنه مكهرب حتى يثبت العكس.'),
    ('Only qualified electricians work on circuits.', 'لا يعمل على الدوائر إلا كهربائي مؤهل.'),
    ('Use RCD-protected supplies for portable tools.', 'استخدم تغذية محمية بقاطع تسرب للأدوات المحمولة.'),
    ('Keep cables away from water and sharp edges.', 'أبعد الكابلات عن الماء والحواف الحادة.'),
  ]),
  Talk('Housekeeping', 'النظافة والترتيب', [
    ('A tidy site is a safer and faster site.', 'الموقع المرتب أكثر أماناً وأسرع إنجازاً.'),
    ('Clear your area before the end of each shift.', 'نظف منطقتك قبل نهاية كل وردية.'),
    ('Put nails and sharp offcuts in the right bins.', 'ضع المسامير وبقايا القطع الحادة في الحاويات المخصصة.'),
    ('Store materials stable and away from edges.', 'خزّن المواد بثبات وبعيداً عن الحواف.'),
  ]),
];

/// Today's talk: rotates through the library one per day.
Talk talkFor(DateTime day) {
  final n = DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/ 86400000;
  return talks[n % talks.length];
}
