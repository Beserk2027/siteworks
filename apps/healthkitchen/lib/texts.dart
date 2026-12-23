import 'package:site_core/site_core.dart';

const _t = {
  'en': {
    'recipes': 'Recipes', 'my_health': 'My health', 'planner': 'Meal plan', 'shopping': 'Shopping',
    'all': 'All', 'breakfast': 'Breakfast', 'main': 'Main meals', 'soup': 'Soups', 'salad': 'Salads',
    'pasta': 'Pasta & noodles', 'sandwich': 'Sandwiches & toasts',
    'snack': 'Snacks', 'dessert': 'Desserts',
    'fits_me': 'Fits my health', 'favourites': 'Favourites', 'search_recipes': 'Search recipes or ingredients',
    'no_results': 'No recipes match. Try another category or turn off a filter.',
    'fits_all': 'Fits your health profile', 'not_for': 'Not ideal for: ',
    'pick_conditions': 'Choose your health conditions in "My health" and the recipes will be checked for you.',
    'mins': 'min', 'serves': 'Serves', 'servings': 'Servings', 'per_serving': 'Nutrition per serving (estimate)',
    'ingredients': 'Ingredients', 'method': 'Method', 'tip': 'Tip', 'health_check': 'Health check',
    'kcal': 'Calories', 'carb': 'Carbohydrate', 'sugar': 'Sugars', 'fiber': 'Fibre', 'protein': 'Protein',
    'fat': 'Fat', 'sat': 'Saturated fat', 'na': 'Sodium', 'k': 'Potassium', 'p': 'Phosphorus', 'fe': 'Iron',
    'max': 'max', 'min_': 'at least', 'bonus': 'nice to have',
    'flag_g': 'Gluten-free', 'flag_l': 'Lactose-free', 'flag_p2': 'No high-purine foods',
    'flag_r': 'No common reflux triggers (tomato sauce, chilli, chocolate)', 'flag_m': 'No meat, fish or seafood',
    'flag_c': 'No organ meats (very high in cholesterol)',
    'flag_x': 'No foods to avoid in pregnancy', 'meat': 'Meat or fish portion',
    'contains': 'Contains: ',
    'add_to_plan': 'Add to meal plan', 'added': 'Added to the plan', 'share_recipe': 'Share',
    'health_intro': 'Tick the conditions that apply to you or the people you cook for. Recipes are checked against simple per-serving limits based on public health guidance.',
    'guidelines': 'Guidelines', 'limits_used': 'Limits used in this app (per serving)', 'sources': 'Sources',
    'disclaimer_title': 'Important', 'disclaimer':
        'Health Kitchen gives general healthy-eating information and recipes based on public guidance (such as the NHS, CDC, WHO, NIH and American Heart Association). It is not medical advice and does not replace your doctor or dietitian. Nutrition figures are estimates. Always follow the advice of your own care team, especially for kidney disease, pregnancy, food allergies, or if you take medicines such as insulin or blood thinners.',
    'i_understand': 'I understand', 'about_info': 'About this information',
    'week': 'This week', 'day0': 'Day 1', 'day1': 'Day 2', 'day2': 'Day 3', 'day3': 'Day 4', 'day4': 'Day 5', 'day5': 'Day 6', 'day6': 'Day 7',
    'meal_b': 'Breakfast', 'meal_l': 'Lunch', 'meal_d': 'Dinner', 'empty_slot': 'Tap to choose',
    'auto_plan': 'Plan my week', 'clear_plan': 'Clear plan', 'people': 'People eating',
    'pro_planner': 'Day 1 is free. Unlock the full version to plan all 7 days, fill the week automatically and remove ads.',
    'choose_recipe': 'Choose a recipe', 'remove': 'Remove',
    'shopping_empty': 'Your shopping list comes from the meal plan. Add some meals first.',
    'share_list': 'Share list', 'uncheck_all': 'Untick all',
    'shop_partners': 'Shop healthy staples', 'day_total': 'Day total',
    'pro_name': 'Health Kitchen Pro', 'sponsored': 'Sponsored',
    'watch_video': 'Watch how to cook it on YouTube',
    'video_note': 'A video cook may use different amounts, or more salt, oil or sugar. The health check and nutrition are for the written recipe, so follow the amounts written here.',
    'w1_title': 'Delicious food that fits your health',
    'w1_body': 'Recipes for diabetes, blood pressure, heart, kidney, gout, coeliac, weight, pregnancy and more. Real food the whole family will enjoy.',
    'w2_title': 'Know why every dish fits',
    'w2_body': 'Tick your conditions once. Each recipe shows its sugar, salt, fat, potassium and more, with a clear tick or warning based on NHS, CDC and WHO guidance.',
    'w3_title': 'Watch it, cook it, plan your week',
    'w3_body': 'Watch how to cook each dish or follow the written steps. Plan the week in one tap and get the shopping list ready.',
    'next': 'Next', 'get_started': 'Get started', 'skip': 'Skip',
    'photo': 'Photo', 'photo_note': 'Serving suggestion. The photo may differ slightly from this recipe.',
  },
  'ar': {
    'recipes': 'الوصفات', 'my_health': 'صحتي', 'planner': 'خطة الوجبات', 'shopping': 'التسوق',
    'all': 'الكل', 'breakfast': 'الفطور', 'main': 'الأطباق الرئيسية', 'soup': 'الشوربات', 'salad': 'السلطات',
    'pasta': 'المعكرونة والنودلز', 'sandwich': 'الساندويتشات والتوست',
    'snack': 'الوجبات الخفيفة', 'dessert': 'الحلويات',
    'fits_me': 'مناسبة لصحتي', 'favourites': 'المفضلة', 'search_recipes': 'ابحث عن وصفة أو مكوّن',
    'no_results': 'لا توجد وصفات مطابقة. جرّب فئة أخرى أو أوقف أحد المرشحات.',
    'fits_all': 'مناسبة لملفك الصحي', 'not_for': 'غير مثالية لـ: ',
    'pick_conditions': 'اختر حالاتك الصحية من «صحتي» وسنفحص الوصفات لك.',
    'mins': 'دقيقة', 'serves': 'تكفي', 'servings': 'الحصص', 'per_serving': 'القيم الغذائية للحصة (تقديرية)',
    'ingredients': 'المكونات', 'method': 'طريقة التحضير', 'tip': 'نصيحة', 'health_check': 'الفحص الصحي',
    'kcal': 'السعرات', 'carb': 'الكربوهيدرات', 'sugar': 'السكريات', 'fiber': 'الألياف', 'protein': 'البروتين',
    'fat': 'الدهون', 'sat': 'الدهون المشبعة', 'na': 'الصوديوم', 'k': 'البوتاسيوم', 'p': 'الفوسفور', 'fe': 'الحديد',
    'max': 'حد أقصى', 'min_': 'على الأقل', 'bonus': 'يُفضّل',
    'flag_g': 'خالٍ من الغلوتين', 'flag_l': 'خالٍ من اللاكتوز', 'flag_p2': 'دون أطعمة غنية بالبيورين',
    'flag_r': 'دون محفزات الحموضة الشائعة (صلصة الطماطم، الفلفل الحار، الشوكولاتة)', 'flag_m': 'دون لحوم أو أسماك أو مأكولات بحرية',
    'flag_c': 'دون أحشاء (غنية جداً بالكوليسترول)',
    'flag_x': 'دون أطعمة يجب تجنبها في الحمل', 'meat': 'حصة اللحم أو السمك',
    'contains': 'يحتوي على: ',
    'add_to_plan': 'أضف إلى خطة الوجبات', 'added': 'أُضيفت إلى الخطة', 'share_recipe': 'مشاركة',
    'health_intro': 'اختر الحالات التي تنطبق عليك أو على من تطبخ لهم. تُفحص الوصفات وفق حدود بسيطة لكل حصة مبنية على الإرشادات الصحية العامة.',
    'guidelines': 'الإرشادات', 'limits_used': 'الحدود المستخدمة في التطبيق (لكل حصة)', 'sources': 'المصادر',
    'disclaimer_title': 'تنبيه مهم', 'disclaimer':
        'يقدم مطبخ الصحة معلومات عامة عن التغذية الصحية ووصفات مبنية على إرشادات عامة (مثل NHS وCDC ومنظمة الصحة العالمية والمعاهد الوطنية للصحة وجمعية القلب الأمريكية). وهو ليس نصيحة طبية ولا يغني عن طبيبك أو أخصائي التغذية. القيم الغذائية تقديرية. اتبع دائماً نصائح فريقك الطبي، خاصة في أمراض الكلى والحمل وحساسية الطعام، أو إذا كنت تتناول أدوية مثل الإنسولين أو مميعات الدم.',
    'i_understand': 'فهمت', 'about_info': 'عن هذه المعلومات',
    'week': 'هذا الأسبوع', 'day0': 'اليوم 1', 'day1': 'اليوم 2', 'day2': 'اليوم 3', 'day3': 'اليوم 4', 'day4': 'اليوم 5', 'day5': 'اليوم 6', 'day6': 'اليوم 7',
    'meal_b': 'الفطور', 'meal_l': 'الغداء', 'meal_d': 'العشاء', 'empty_slot': 'اضغط للاختيار',
    'auto_plan': 'خطط أسبوعي', 'clear_plan': 'مسح الخطة', 'people': 'عدد الأشخاص',
    'pro_planner': 'اليوم الأول مجاني. افتح النسخة الكاملة لتخطيط 7 أيام وملء الأسبوع تلقائياً وإزالة الإعلانات.',
    'choose_recipe': 'اختر وصفة', 'remove': 'إزالة',
    'shopping_empty': 'قائمة التسوق تُبنى من خطة الوجبات. أضف بعض الوجبات أولاً.',
    'share_list': 'مشاركة القائمة', 'uncheck_all': 'إلغاء كل العلامات',
    'shop_partners': 'تسوّق المنتجات الصحية', 'day_total': 'إجمالي اليوم',
    'pro_name': 'مطبخ الصحة برو', 'sponsored': 'برعاية',
    'watch_video': 'شاهد طريقة التحضير على يوتيوب',
    'video_note': 'قد يستخدم الطاهي في الفيديو كميات مختلفة أو ملحاً أو زيتاً أو سكراً أكثر. الفحص الصحي والقيم الغذائية خاصة بالوصفة المكتوبة، لذا اتبع الكميات المكتوبة هنا.',
    'w1_title': 'طعام لذيذ يناسب صحتك',
    'w1_body': 'وصفات لمرضى السكري والضغط والقلب والكلى والنقرس والسيلياك والوزن والحمل وغيرها. طعام حقيقي تحبه العائلة كلها.',
    'w2_title': 'اعرف لماذا يناسبك كل طبق',
    'w2_body': 'اختر حالاتك مرة واحدة. تعرض كل وصفة السكر والملح والدهون والبوتاسيوم وغيرها، مع علامة واضحة أو تنبيه وفق إرشادات NHS وCDC ومنظمة الصحة العالمية.',
    'w3_title': 'شاهد، اطبخ، وخطط أسبوعك',
    'w3_body': 'شاهد طريقة تحضير كل طبق أو اتبع الخطوات المكتوبة. خطط أسبوعك بلمسة واحدة واحصل على قائمة التسوق جاهزة.',
    'next': 'التالي', 'get_started': 'ابدأ الآن', 'skip': 'تخطي',
    'photo': 'صورة', 'photo_note': 'اقتراح للتقديم. قد تختلف الصورة قليلاً عن هذه الوصفة.',
  },
};

void registerTexts() => Strings.register(_t);

/// Shows 0.5 as ½ and so on.
String fmtQty(double q) {
  final whole = q.floor();
  final frac = q - whole;
  final map = {0.25: '¼', 0.33: '⅓', 0.5: '½', 0.66: '⅔', 0.75: '¾'};
  for (final e in map.entries) {
    if ((frac - e.key).abs() < 0.04) return whole == 0 ? e.value : '$whole${e.value}';
  }
  if ((q - q.round()).abs() < 0.05) return '${q.round()}';
  return q.toStringAsFixed(1);
}

const _units = {
  'en': {'tsp': 'tsp', 'tbsp': 'tbsp', 'cup': 'cup|cups', 'piece': '×', 'clove': 'clove|cloves', 'pinch': 'pinch|pinches',
         'can': 'can|cans', 'handful': 'handful|handfuls', 'g': 'g', 'ml': 'ml'},
  'ar': {'tsp': 'ملعقة صغيرة', 'tbsp': 'ملعقة كبيرة', 'cup': 'كوب', 'piece': '×', 'clove': 'فص', 'pinch': 'رشة',
         'can': 'علبة', 'handful': 'حفنة', 'g': 'غ', 'ml': 'مل'},
};

/// One, two and three to ten of each kitchen measure in Arabic.
const unitCounts = {
  'tsp': ('ملعقة صغيرة', 'ملعقتان صغيرتان', 'ملاعق صغيرة'),
  'tbsp': ('ملعقة كبيرة', 'ملعقتان كبيرتان', 'ملاعق كبيرة'),
  'cup': ('كوباً', 'كوبان', 'أكواب'),
  'clove': ('فصاً', 'فصّان', 'فصوص'),
  'pinch': ('رشة', 'رشتان', 'رشات'),
  'can': ('علبة', 'علبتان', 'علب'),
  'handful': ('حفنة', 'حفنتان', 'حفنات'),
};

String unitName(String u) => pick(_units['en']![u] ?? u, _units['ar']![u] ?? '');
