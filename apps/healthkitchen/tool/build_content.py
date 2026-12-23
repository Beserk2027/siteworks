"""Builds assets/content.json (bundled in the app) and site/config/healthkitchen.json
(the same content, served from the website so recipes, thresholds and tips can be
updated without a new app release).

Usage: python3 tool/build_content.py
"""
import json
import os
import sys

here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
from ingredients import ING  # noqa: E402
from recipes import R  # noqa: E402
import recipes_more  # noqa: E402,F401  (adds recipes 49 to 100 to R)

NUTRIENTS = ['kcal', 'carb', 'sugar', 'fiber', 'protein', 'fat', 'sat', 'na', 'k', 'p', 'fe']

# Rules are checked per serving. Limits are per main meal, derived from daily
# guidance divided over three meals and a snack. Sources are shown in the app.
CONDITIONS = [
 dict(id='diabetes', icon='bloodtype', en='Type 2 diabetes / prediabetes', ar='السكري من النوع الثاني / ما قبل السكري',
   rules=[dict(n='carb', max=55), dict(n='sugar', max=12), dict(n='fiber', min=3, soft=True)],
   tips_en=['Fill half the plate with non-starchy vegetables, a quarter with lean protein and a quarter with whole grains or other carbs (the Diabetes Plate).',
            'Keep carbohydrate portions steady from meal to meal; many adults aim for about 45–60 g of carbs per meal, but your target is personal.',
            'Choose whole grains, beans and lentils over white bread and white rice; fibre slows the rise in blood sugar.',
            'Drink water instead of juice or sugary drinks, and keep sweets and dates to small portions.',
            'If you use insulin or tablets that can cause low blood sugar, ask your care team before changing how much carbohydrate you eat.'],
   tips_ar=['املأ نصف الطبق بالخضار غير النشوية، وربعه بالبروتين قليل الدهن، وربعه بالحبوب الكاملة أو النشويات (طبق السكري).',
            'حافظ على كمية ثابتة من الكربوهيدرات في كل وجبة؛ يستهدف كثير من البالغين نحو 45–60 غ في الوجبة، لكن هدفك شخصي.',
            'اختر الحبوب الكاملة والبقول والعدس بدل الخبز الأبيض والأرز الأبيض؛ فالألياف تبطئ ارتفاع السكر.',
            'اشرب الماء بدل العصير والمشروبات المحلاة، واجعل الحلويات والتمر بكميات صغيرة.',
            'إذا كنت تستخدم الإنسولين أو أدوية قد تسبب هبوط السكر، استشر فريقك الطبي قبل تغيير كمية الكربوهيدرات.'],
   sources=[['CDC – Diabetes meal planning', 'https://www.cdc.gov/diabetes/healthy-eating/diabetes-meal-planning.html'],
            ['American Diabetes Association – Standards of Care', 'https://diabetesjournals.org/care'],
            ['NHS – Type 2 diabetes: food and keeping active', 'https://www.nhs.uk/conditions/type-2-diabetes/food-and-keeping-active/']]),
 dict(id='bp', icon='favorite', en='High blood pressure', ar='ارتفاع ضغط الدم',
   rules=[dict(n='na', max=600), dict(n='sat', max=6), dict(n='k', min=300, soft=True)],
   tips_en=['Follow the DASH pattern: vegetables, fruit, whole grains, beans, nuts, low-fat dairy, fish and poultry.',
            'Aim for less than 2,300 mg of sodium a day, and ideally about 1,500 mg. Most salt comes from bread, cheese, pickles, stock cubes and takeaways.',
            'Flavour food with lemon, garlic, herbs and spices instead of salt.',
            'Potassium-rich foods (vegetables, fruit, beans) help, unless your doctor has told you to limit potassium.',
            'Limit alcohol and keep a healthy weight.'],
   tips_ar=['اتبع نظام داش: خضار وفواكه وحبوب كاملة وبقول ومكسرات وألبان قليلة الدسم وسمك ودواجن.',
            'استهدف أقل من 2300 ملغ صوديوم يومياً، والأفضل نحو 1500 ملغ. معظم الملح يأتي من الخبز والجبن والمخللات ومكعبات المرق والوجبات الجاهزة.',
            'نكّه الطعام بالليمون والثوم والأعشاب والبهارات بدل الملح.',
            'الأطعمة الغنية بالبوتاسيوم (الخضار والفواكه والبقول) مفيدة، إلا إذا طلب منك طبيبك تقليل البوتاسيوم.',
            'حافظ على وزن صحي وتجنب الكحول.'],
   sources=[['NHLBI – DASH eating plan', 'https://www.nhlbi.nih.gov/education/dash-eating-plan'],
            ['American Heart Association – Sodium', 'https://www.heart.org/en/healthy-living/healthy-eating/eat-smart/sodium']]),
 dict(id='heart', icon='monitor_heart', en='Heart health / high cholesterol', ar='صحة القلب / ارتفاع الكوليسترول',
   rules=[dict(n='sat', max=5), dict(n='na', max=700), dict(flag='c'), dict(n='fiber', min=3, soft=True)],
   tips_en=['Keep saturated fat low: about 6% of daily calories (around 13 g a day on 2,000 kcal).',
            'Swap butter and ghee for olive oil; choose lean meat, skinless poultry, fish and beans.',
            'Eat oily fish such as salmon twice a week.',
            'Oats, beans, lentils, fruit and vegetables add soluble fibre, which helps lower LDL cholesterol.',
            'Limit fried food, processed meats, pastries and full-fat cheese.'],
   tips_ar=['قلّل الدهون المشبعة: نحو 6٪ من السعرات اليومية (قرابة 13 غ يومياً لنظام 2000 سعرة).',
            'استبدل الزبدة والسمن بزيت الزيتون، واختر اللحم قليل الدهن والدجاج بدون جلد والسمك والبقول.',
            'تناول السمك الدهني مثل السلمون مرتين أسبوعياً.',
            'الشوفان والبقول والعدس والفواكه والخضار تضيف أليافاً ذائبة تساعد على خفض الكوليسترول الضار.',
            'قلّل المقليات واللحوم المصنعة والمعجنات والأجبان كاملة الدسم.'],
   sources=[['American Heart Association – Saturated fat', 'https://www.heart.org/en/healthy-living/healthy-eating/eat-smart/fats/saturated-fats'],
            ['NHS – High cholesterol', 'https://www.nhs.uk/conditions/high-cholesterol/']]),
 dict(id='kidney', icon='water_drop', en='Chronic kidney disease (not on dialysis)', ar='مرض الكلى المزمن (دون غسيل كلوي)',
   rules=[dict(n='na', max=600), dict(n='k', max=600), dict(n='p', max=300), dict(n='protein', max=25)],
   tips_en=['Kidney diets are very individual: follow the limits your nephrologist or renal dietitian gives you. Dialysis diets are different.',
            'Keep sodium low and avoid salt substitutes, which are often made of potassium.',
            'If your potassium is high, choose lower-potassium vegetables (cabbage, green beans, cauliflower, peppers) and boil starchy vegetables in plenty of water.',
            'Limit phosphorus: avoid processed foods with phosphate additives, cola drinks and large portions of dairy, nuts and seeds.',
            'Moderate protein portions are usually advised before dialysis.'],
   tips_ar=['أنظمة الكلى فردية جداً: اتبع الحدود التي يحددها طبيب الكلى أو أخصائي التغذية. نظام غسيل الكلى مختلف.',
            'قلّل الصوديوم وتجنب بدائل الملح لأنها غالباً مصنوعة من البوتاسيوم.',
            'إذا كان البوتاسيوم مرتفعاً، اختر خضاراً قليلة البوتاسيوم (الملفوف والفاصولياء الخضراء والقرنبيط والفلفل) واسلق الخضار النشوية في ماء وفير.',
            'قلّل الفوسفور: تجنب الأطعمة المصنعة التي تحتوي على إضافات الفوسفات والمشروبات الغازية الداكنة والكميات الكبيرة من الألبان والمكسرات والبذور.',
            'يُنصح عادة بكميات بروتين معتدلة قبل مرحلة الغسيل.'],
   sources=[['NIDDK – Eating right for chronic kidney disease', 'https://www.niddk.nih.gov/health-information/kidney-disease/chronic-kidney-disease-ckd/eating-nutrition'],
            ['National Kidney Foundation', 'https://www.kidney.org/']]),
 dict(id='gout', icon='healing', en='Gout / high uric acid', ar='النقرس / ارتفاع حمض اليوريك',
   rules=[dict(flag='p2'), dict(meat_max=130)],
   tips_en=['Avoid high-purine foods: organ meats such as liver and kidney, anchovies, sardines, mackerel and shellfish.',
            'Keep meat, poultry and fish to modest portions.',
            'Avoid sugary drinks and juices sweetened with fructose, and limit alcohol, especially beer.',
            'Low-fat dairy, vegetables, whole grains and plenty of water are good choices.'],
   tips_ar=['تجنب الأطعمة الغنية بالبيورين: الأحشاء مثل الكبدة والكلاوي، والأنشوجة والسردين والماكريل والمأكولات البحرية القشرية.',
            'تناول اللحوم والدواجن والأسماك بكميات معتدلة.',
            'تجنب المشروبات والعصائر المحلاة بالفركتوز، وقلّل الكحول خاصة البيرة.',
            'الألبان قليلة الدسم والخضار والحبوب الكاملة والماء الوفير خيارات جيدة.'],
   sources=[['NHS – Gout', 'https://www.nhs.uk/conditions/gout/'],
            ['Arthritis Foundation – Gout', 'https://www.arthritis.org/diseases/gout']]),
 dict(id='celiac', icon='grass', en='Coeliac disease / gluten-free', ar='الداء البطني (السيلياك) / خالٍ من الغلوتين',
   rules=[dict(flag='g')],
   tips_en=['Avoid wheat, barley, rye and anything made from them: bread, pasta, bulgur, freekeh, couscous and most soy sauce.',
            'Oats are only safe if labelled gluten-free.',
            'Naturally gluten-free: rice, quinoa, corn, potatoes, beans, lentils, meat, fish, eggs, fruit and vegetables.',
            'Check labels for hidden gluten in stock cubes, sauces and spice mixes, and avoid cross-contact in the kitchen.'],
   tips_ar=['تجنب القمح والشعير والجاودار وكل ما يُصنع منها: الخبز والمعكرونة والبرغل والفريكة والكسكس ومعظم صلصات الصويا.',
            'الشوفان آمن فقط إذا كُتب عليه خالٍ من الغلوتين.',
            'خالية طبيعياً من الغلوتين: الأرز والكينوا والذرة والبطاطس والبقول والعدس واللحوم والسمك والبيض والفواكه والخضار.',
            'اقرأ الملصقات لاكتشاف الغلوتين المخفي في مكعبات المرق والصلصات وخلطات البهارات، وتجنب التلوث في المطبخ.'],
   sources=[['NHS – Coeliac disease', 'https://www.nhs.uk/conditions/coeliac-disease/'],
            ['Coeliac UK', 'https://www.coeliac.org.uk/']]),
 dict(id='weight', icon='monitor_weight', en='Weight management', ar='إدارة الوزن',
   rules=[dict(n='kcal', max=500), dict(n='sugar', max=15), dict(n='fiber', min=4, soft=True)],
   tips_en=['Base meals on vegetables, lean protein and whole grains; protein and fibre keep you full.',
            'Watch portions of oil, nuts, cheese and rice: they are healthy but calorie-dense.',
            'Keep free sugars below 10% of calories (WHO), ideally below 5%.',
            'Drink water, eat slowly and plan meals ahead to avoid snacking on the go.'],
   tips_ar=['اجعل وجباتك من الخضار والبروتين قليل الدهن والحبوب الكاملة؛ فالبروتين والألياف تمنح الشبع.',
            'انتبه لكميات الزيت والمكسرات والجبن والأرز: صحية لكنها غنية بالسعرات.',
            'اجعل السكريات الحرة أقل من 10٪ من السعرات (منظمة الصحة العالمية)، والأفضل أقل من 5٪.',
            'اشرب الماء وكل ببطء وخطط وجباتك مسبقاً لتجنب الوجبات العشوائية.'],
   sources=[['WHO – Healthy diet', 'https://www.who.int/news-room/fact-sheets/detail/healthy-diet'],
            ['NHS – The Eatwell Guide', 'https://www.nhs.uk/live-well/eat-well/food-guidelines-and-food-labels/the-eatwell-guide/']]),
 dict(id='liver', icon='spa', en='Fatty liver (MASLD / NAFLD)', ar='الكبد الدهني',
   rules=[dict(n='kcal', max=550), dict(n='sugar', max=10), dict(n='sat', max=5)],
   tips_en=['Gradual weight loss of 7–10% is the most effective treatment for most people with fatty liver.',
            'A Mediterranean-style diet (vegetables, olive oil, fish, beans, whole grains, nuts) is recommended.',
            'Cut down on added sugar and sweet drinks, especially fructose and soft drinks.',
            'Limit saturated fat and avoid alcohol.'],
   tips_ar=['خسارة الوزن التدريجية بنسبة 7–10٪ هي العلاج الأكثر فعالية لمعظم مرضى الكبد الدهني.',
            'يُنصح بنظام البحر المتوسط (خضار وزيت زيتون وسمك وبقول وحبوب كاملة ومكسرات).',
            'قلّل السكر المضاف والمشروبات المحلاة، خاصة الفركتوز والمشروبات الغازية.',
            'قلّل الدهون المشبعة وتجنب الكحول.'],
   sources=[['NIDDK – Eating, diet and nutrition for NAFLD', 'https://www.niddk.nih.gov/health-information/liver-disease/nafld-nash/eating-diet-nutrition'],
            ['British Liver Trust', 'https://britishlivertrust.org.uk/']]),
 dict(id='pregnancy', icon='pregnant_woman', en='Pregnancy', ar='الحمل',
   rules=[dict(flag='x'), dict(n='fe', min=2, soft=True)],
   tips_en=['Avoid liver and liver products (too much vitamin A), unpasteurised milk and soft cheeses, raw or undercooked meat, and pâté.',
            'Cook eggs, meat, poultry and fish thoroughly. Avoid swordfish, shark and marlin, and limit tuna.',
            'Take folic acid as your doctor advises, and eat iron-rich foods such as beans, lentils, lean meat and leafy greens.',
            'Limit caffeine to 200 mg a day (about two cups of instant coffee).'],
   tips_ar=['تجنبي الكبدة ومنتجاتها (فيتامين أ زائد)، والحليب والأجبان الطرية غير المبسترة، واللحوم النيئة أو غير المطهوة جيداً، والباتيه.',
            'أنضجي البيض واللحوم والدواجن والأسماك جيداً. تجنبي سمك أبو سيف والقرش والمرلين، وقلّلي التونة.',
            'تناولي حمض الفوليك حسب توجيه طبيبك، وأكثري من الأطعمة الغنية بالحديد مثل البقول والعدس واللحم قليل الدهن والخضار الورقية.',
            'لا تتجاوزي 200 ملغ كافيين يومياً (نحو كوبين من القهوة سريعة التحضير).'],
   sources=[['NHS – Foods to avoid in pregnancy', 'https://www.nhs.uk/pregnancy/keeping-well/foods-to-avoid/'],
            ['NHS – Have a healthy diet in pregnancy', 'https://www.nhs.uk/pregnancy/keeping-well/have-a-healthy-diet/']]),
 dict(id='anemia', icon='bolt', en='Iron-deficiency anaemia', ar='فقر الدم بنقص الحديد',
   rules=[dict(n='fe', min=3)],
   tips_en=['Good iron sources: red meat, liver (not in pregnancy), lentils, beans, chickpeas, tofu, spinach, pumpkin seeds and fortified cereals.',
            'Eat vitamin C (lemon, tomatoes, peppers, oranges) with plant iron to absorb more of it.',
            'Tea and coffee reduce iron absorption: drink them between meals, not with them.',
            'Take iron tablets only as your doctor prescribes.'],
   tips_ar=['مصادر جيدة للحديد: اللحم الأحمر والكبدة (ليس أثناء الحمل) والعدس والفاصولياء والحمص والتوفو والسبانخ وبذور اليقطين والحبوب المدعمة.',
            'تناول فيتامين ج (الليمون والطماطم والفلفل والبرتقال) مع مصادر الحديد النباتية لامتصاص أفضل.',
            'الشاي والقهوة يقللان امتصاص الحديد: اشربهما بين الوجبات وليس معها.',
            'تناول أقراص الحديد فقط حسب وصفة الطبيب.'],
   sources=[['NHS – Iron deficiency anaemia', 'https://www.nhs.uk/conditions/iron-deficiency-anaemia/'],
            ['NIH Office of Dietary Supplements – Iron', 'https://ods.od.nih.gov/factsheets/Iron-Consumer/']]),
 dict(id='lactose', icon='no_drinks', en='Lactose intolerance', ar='عدم تحمل اللاكتوز',
   rules=[dict(flag='l')],
   tips_en=['Use lactose-free milk and yoghurt, or fortified plant milks such as almond or soy.',
            'Hard cheeses such as parmesan have almost no lactose; many people tolerate small amounts of yoghurt.',
            'Make sure you still get enough calcium from fortified drinks, tofu, sesame, leafy greens and canned fish with bones.'],
   tips_ar=['استخدم الحليب والزبادي الخالي من اللاكتوز، أو الحليب النباتي المدعم مثل حليب اللوز أو الصويا.',
            'الأجبان الصلبة مثل البارميزان شبه خالية من اللاكتوز، ويتحمل كثيرون كميات صغيرة من الزبادي.',
            'احرص على الكالسيوم من المشروبات المدعمة والتوفو والسمسم والخضار الورقية والأسماك المعلبة بعظامها.'],
   sources=[['NHS – Lactose intolerance', 'https://www.nhs.uk/conditions/lactose-intolerance/'],
            ['NIDDK – Lactose intolerance: eating and diet', 'https://www.niddk.nih.gov/health-information/digestive-diseases/lactose-intolerance/eating-diet-nutrition']]),
 dict(id='reflux', icon='local_fire_department', en='Acid reflux / heartburn (GERD)', ar='ارتجاع المريء / الحموضة',
   rules=[dict(flag='r'), dict(n='fat', max=20)],
   tips_en=['Common triggers are fatty or greasy food, spicy food, tomato sauces, chocolate, peppermint, coffee, fizzy drinks and alcohol. Triggers differ: keep a note of yours.',
            'Eat smaller meals, and finish eating 3 hours before you lie down or go to bed.',
            'Losing weight if you are overweight, stopping smoking and raising the head of your bed can all help.',
            'See a doctor if heartburn happens most days, lasts 3 weeks, or comes with trouble swallowing, weight loss or vomiting.'],
   tips_ar=['من المحفزات الشائعة: الطعام الدهني أو المقلي، والطعام الحار، وصلصات الطماطم، والشوكولاتة، والنعناع، والقهوة، والمشروبات الغازية والكحول. تختلف المحفزات من شخص لآخر، فدوّن ما يزعجك.',
            'تناول وجبات أصغر، وأنهِ طعامك قبل 3 ساعات من الاستلقاء أو النوم.',
            'يساعد إنقاص الوزن عند زيادته، والإقلاع عن التدخين، ورفع رأس السرير.',
            'راجع الطبيب إذا تكررت الحموضة معظم الأيام، أو استمرت 3 أسابيع، أو صاحبتها صعوبة في البلع أو فقدان وزن أو قيء.'],
   sources=[['NIDDK – Eating, diet and nutrition for GER and GERD', 'https://www.niddk.nih.gov/health-information/digestive-diseases/acid-reflux-ger-gerd-adults/eating-diet-nutrition'],
            ['NHS – Heartburn and acid reflux', 'https://www.nhs.uk/conditions/heartburn-and-acid-reflux/']]),
 dict(id='vegetarian', icon='eco', en='Vegetarian (no meat or fish)', ar='نباتي (دون لحوم أو أسماك)',
   rules=[dict(flag='m')],
   tips_en=['Get protein from beans, lentils, chickpeas, tofu, eggs, dairy, nuts and seeds.',
            'Pair iron-rich beans, lentils and greens with vitamin C (lemon, tomato, peppers) to absorb more iron.',
            'Vitamin B12 comes only from animal foods: eat eggs and dairy, or fortified foods, or take a supplement.',
            'Use vegetable stock instead of chicken stock in these recipes.'],
   tips_ar=['احصل على البروتين من الفاصولياء والعدس والحمص والتوفو والبيض والألبان والمكسرات والبذور.',
            'تناول البقوليات والخضار الورقية الغنية بالحديد مع فيتامين ج (الليمون والطماطم والفلفل) لامتصاص حديد أكثر.',
            'فيتامين ب12 يأتي من الأطعمة الحيوانية فقط: تناول البيض والألبان أو الأطعمة المدعمة، أو خذ مكملاً.',
            'استخدم مرق الخضار بدل مرق الدجاج في هذه الوصفات.'],
   sources=[['NHS – The vegetarian diet', 'https://www.nhs.uk/live-well/eat-well/how-to-eat-a-balanced-diet/the-vegetarian-diet/']]),
]

ingredients = {}
for k, v in ING.items():
    en, ar, *vals, flags = v
    assert len(vals) == 11, k
    ingredients[k] = dict(en=en, ar=ar, n=dict(zip(NUTRIENTS, vals)), f=flags.split())

# The cooking video of each dish: a YouTube id, opened when the photo is tapped.
with open(os.path.join(here, 'videos.json'), encoding='utf-8') as f:
    VIDEOS = json.load(f)

recipes = []
ids = set()
for r in R:
    assert r['id'] not in ids, r['id']
    ids.add(r['id'])
    lines = []
    for line in r['ing']:
        assert line[0] in ING, (r['id'], line[0])
        d = dict(i=line[0], g=line[1])
        if len(line) == 4:
            d['q'], d['u'] = line[2], line[3]
        lines.append(d)
    out = dict(id=r['id'], en=r['en'], ar=r['ar'], cat=r['cat'], mins=r['mins'], serves=r['serves'],
               ing=lines, steps_en=[s[0] for s in r['steps']], steps_ar=[s[1] for s in r['steps']])
    if r['tip']:
        out['tip_en'], out['tip_ar'] = r['tip']
    out['video'] = 'https://www.youtube.com/watch?v=' + VIDEOS[r['id']]
    recipes.append(out)

content = dict(version=1, ingredients=ingredients, recipes=recipes, conditions=CONDITIONS)
root = os.path.dirname(here)
repo = os.path.dirname(os.path.dirname(root))
for path in [os.path.join(root, 'assets', 'content.json'), os.path.join(repo, 'site', 'config', 'healthkitchen.json')]:
    with open(path, 'w', encoding='utf-8') as f:
        json.dump(content, f, ensure_ascii=False, separators=(',', ':'))
print(f'{len(recipes)} recipes, {len(ingredients)} ingredients, {len(CONDITIONS)} conditions')

# Quick report: how many recipes suit each condition.
def nutr(r):
    tot = dict.fromkeys(NUTRIENTS, 0.0)
    for l in r['ing']:
        for n in NUTRIENTS:
            tot[n] += ingredients[l['i']]['n'][n] * l['g'] / 100
    return {n: v / r['serves'] for n, v in tot.items()}

if '--report' in sys.argv:
    for c in CONDITIONS:
        ok = []
        for r in recipes:
            n = nutr(r)
            good = True
            for rule in c['rules']:
                if rule.get('soft'):
                    continue
                if 'n' in rule:
                    v = n[rule['n']]
                    if 'max' in rule and v > rule['max']: good = False
                    if 'min' in rule and v < rule['min']: good = False
                elif 'flag' in rule:
                    if any(rule['flag'] in ingredients[l['i']]['f'] for l in r['ing']): good = False
                elif 'meat_max' in rule:
                    m = sum(l['g'] for l in r['ing'] if 'm' in ingredients[l['i']]['f']) / r['serves']
                    if m > rule['meat_max']: good = False
            if good: ok.append(r['id'])
        print(c['id'], len(ok))
