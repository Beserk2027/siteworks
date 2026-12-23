# Recipes. Each ingredient line is (ingredient id, grams, [quantity, unit]).
# Units shown to the user: tsp, tbsp, cup, piece, clove, pinch, can, ml, handful.
# Steps are (English, Arabic) pairs.

R = []

def rec(id, en, ar, cat, mins, serves, ing, steps, tip=None):
    R.append(dict(id=id, en=en, ar=ar, cat=cat, mins=mins, serves=serves,
                  ing=ing, steps=steps, tip=tip))

# ---------------- Breakfast ----------------
rec('overnight_oats', 'Overnight oats with berries and chia', 'شوفان منقوع مع التوت والشيا', 'breakfast', 5, 1, [
    ('oats', 40, 0.5, 'cup'), ('milk', 150, 150, 'ml'), ('greekyog', 50, 3, 'tbsp'),
    ('chia', 10, 1, 'tbsp'), ('blueberries', 70, 0.5, 'cup'), ('cinnamon', 1, 0.5, 'tsp')], [
    ('Mix the oats, milk, yoghurt, chia and cinnamon in a jar.', 'اخلط الشوفان والحليب والزبادي والشيا والقرفة في برطمان.'),
    ('Cover and leave in the fridge overnight, or at least 4 hours.', 'غطِّه واتركه في الثلاجة طوال الليل أو 4 ساعات على الأقل.'),
    ('Top with the berries in the morning. Add a splash of milk if too thick.', 'أضف التوت صباحاً، وقليلاً من الحليب إذا كان كثيفاً.')],
    ('Use almond milk and lactose-free yoghurt to make it dairy-free.', 'استخدم حليب اللوز وزبادي خالياً من اللاكتوز ليصبح خالياً من الألبان.'))

rec('shakshuka', 'Shakshuka (eggs in spiced tomato)', 'شكشوكة', 'breakfast', 25, 2, [
    ('oliveoil', 10, 2, 'tsp'), ('onion', 80, 1, 'piece'), ('pepper', 100, 1, 'piece'),
    ('garlic', 6, 2, 'clove'), ('cannedtomato', 400, 1, 'can'), ('spices', 3, 1, 'tsp'),
    ('eggs', 200, 4, 'piece'), ('parsley', 10, 1, 'handful'), ('salt', 0.8, 1, 'pinch')], [
    ('Soften the chopped onion and pepper in the oil for 6 minutes.', 'شوِّح البصل والفلفل المقطعين بالزيت 6 دقائق حتى يذبلا.'),
    ('Add garlic, cumin and paprika, then the tomatoes. Simmer 8 minutes.', 'أضف الثوم والكمون والبابريكا ثم الطماطم، واتركها تغلي بهدوء 8 دقائق.'),
    ('Make 4 hollows, crack in the eggs, cover and cook until the whites are set.', 'اصنع 4 فجوات واكسر فيها البيض، وغطِّ المقلاة حتى ينضج البياض.'),
    ('Season lightly and scatter with parsley.', 'تبّل قليلاً وزيّن بالبقدونس.')],
    ('Cook the yolks until firm if you are pregnant.', 'إذا كنتِ حاملاً فأنضجي الصفار جيداً.'))

rec('ful_medames', 'Ful medames with lemon and cumin', 'فول مدمس بالليمون والكمون', 'breakfast', 15, 2, [
    ('fava', 400, 2, 'cup'), ('lemon', 30, 2, 'tbsp'), ('garlic', 6, 2, 'clove'),
    ('oliveoil', 15, 1, 'tbsp'), ('spices', 2, 1, 'tsp'), ('tomato', 100, 1, 'piece'),
    ('parsley', 10, 1, 'handful'), ('salt', 0.8, 1, 'pinch')], [
    ('Warm the beans with a little water and mash half of them.', 'سخّن الفول مع قليل من الماء واهرس نصفه.'),
    ('Stir in crushed garlic, lemon juice, cumin and a pinch of salt.', 'أضف الثوم المهروس وعصير الليمون والكمون ورشة ملح.'),
    ('Serve topped with diced tomato, parsley and the olive oil.', 'قدّمه مع الطماطم المقطعة والبقدونس وزيت الزيتون.')],
    ('Rinse canned beans well: it removes about a third of the salt.', 'اغسل الفول المعلّب جيداً، فذلك يزيل نحو ثلث الملح.'))

rec('egg_white_omelette', 'Spinach and mushroom omelette on toast', 'أومليت السبانخ والفطر مع التوست', 'breakfast', 12, 1, [
    ('eggs', 50, 1, 'piece'), ('eggwhite', 99, 3, 'piece'), ('spinach', 40, 1, 'handful'),
    ('mushrooms', 60, 4, 'piece'), ('oliveoil', 5, 1, 'tsp'), ('salt', 0.3, 1, 'pinch'),
    ('wgbread', 35, 1, 'piece')], [
    ('Fry the sliced mushrooms in the oil for 3 minutes, add spinach until wilted.', 'اقلِ الفطر المقطع بالزيت 3 دقائق، ثم أضف السبانخ حتى تذبل.'),
    ('Beat the egg and whites with a pinch of salt and pour over.', 'اخفق البيضة والبياض مع رشة ملح واسكبه فوق الخضار.'),
    ('Cook until set, fold and serve with the toast.', 'اتركه حتى يتماسك، ثم اطوه وقدّمه مع التوست.')])

rec('yogurt_bowl', 'Greek yoghurt bowl with walnuts and pomegranate', 'زبادي يوناني بالجوز والرمان', 'breakfast', 5, 1, [
    ('greekyog', 170, 0.75, 'cup'), ('walnuts', 15, 1, 'handful'), ('pomegranate', 40, 3, 'tbsp'),
    ('cinnamon', 1, 0.5, 'tsp'), ('honey', 5, 1, 'tsp')], [
    ('Spoon the yoghurt into a bowl.', 'ضع الزبادي في وعاء.'),
    ('Top with walnuts, pomegranate, cinnamon and a little honey.', 'أضف الجوز والرمان والقرفة وقليلاً من العسل.')])

rec('egg_muffins', 'Vegetable egg muffins', 'مافن البيض بالخضار', 'breakfast', 30, 3, [
    ('eggs', 300, 6, 'piece'), ('pepper', 100, 1, 'piece'), ('spinach', 60, 2, 'handful'),
    ('onion', 50, 0.5, 'piece'), ('feta', 30, 2, 'tbsp'), ('spices', 2, 1, 'tsp')], [
    ('Heat the oven to 180°C and line a 6-hole muffin tin.', 'سخّن الفرن على 180°م وجهّز صينية مافن من 6 فتحات.'),
    ('Divide the chopped vegetables and crumbled feta between the holes.', 'وزّع الخضار المقطعة والفيتا المفتتة على الفتحات.'),
    ('Beat the eggs with the spices, pour over and bake 20 minutes until set.', 'اخفق البيض مع البهارات واسكبه فوقها، واخبز 20 دقيقة حتى يتماسك.')],
    ('They keep 3 days in the fridge: a ready breakfast.', 'تحفظ 3 أيام في الثلاجة: فطور جاهز.'))

rec('green_smoothie', 'Green smoothie with banana and flax', 'سموذي أخضر بالموز وبذور الكتان', 'breakfast', 5, 1, [
    ('spinach', 30, 1, 'handful'), ('banana', 100, 1, 'piece'), ('almondmilk', 200, 200, 'ml'),
    ('flax', 10, 1, 'tbsp'), ('greekyog', 100, 0.5, 'cup')], [
    ('Blend everything until smooth.', 'اخلط جميع المكونات في الخلاط حتى يصبح المزيج ناعماً.'),
    ('Drink straight away, or chill for 1 hour.', 'اشربه فوراً أو برّده ساعة.')])

# ---------------- Main meals ----------------
rec('lemon_chicken_quinoa', 'Lemon herb chicken with quinoa and broccoli', 'دجاج بالليمون والأعشاب مع الكينوا والبروكلي', 'main', 35, 2, [
    ('chicken', 240, 2, 'piece'), ('quinoa', 120, 0.66, 'cup'), ('lemon', 30, 2, 'tbsp'),
    ('oliveoil', 15, 1, 'tbsp'), ('garlic', 6, 2, 'clove'), ('spices', 3, 1, 'tsp'),
    ('broccoli', 200, 2, 'cup'), ('salt', 0.8, 1, 'pinch')], [
    ('Marinate the chicken in lemon, garlic, half the oil and spices for 15 minutes.', 'تبّل الدجاج بالليمون والثوم ونصف الزيت والبهارات 15 دقيقة.'),
    ('Rinse the quinoa and simmer in twice its volume of water for 15 minutes.', 'اغسل الكينوا واطبخها في ضعف حجمها من الماء 15 دقيقة.'),
    ('Grill or pan-fry the chicken 6 minutes each side until cooked through.', 'اشوِ الدجاج أو حمّره 6 دقائق لكل جانب حتى ينضج تماماً.'),
    ('Steam the broccoli 4 minutes and serve everything with the rest of the oil.', 'اطهُ البروكلي على البخار 4 دقائق وقدّم الجميع مع باقي الزيت.')])

rec('salmon_sweet_potato', 'Baked salmon with sweet potato and green beans', 'سلمون بالفرن مع البطاطا الحلوة والفاصولياء الخضراء', 'main', 35, 2, [
    ('salmon', 240, 2, 'piece'), ('sweetpotato', 300, 1, 'piece'), ('greenbeans', 200, 2, 'cup'),
    ('oliveoil', 10, 2, 'tsp'), ('lemon', 15, 1, 'tbsp'), ('garlic', 6, 2, 'clove'), ('salt', 0.8, 1, 'pinch')], [
    ('Heat the oven to 200°C. Toss sweet potato wedges in half the oil and roast 15 minutes.', 'سخّن الفرن على 200°م. قلّب أصابع البطاطا الحلوة بنصف الزيت واخبزها 15 دقيقة.'),
    ('Add the salmon and beans to the tray, brush with garlic, lemon and the rest of the oil.', 'أضف السلمون والفاصولياء إلى الصينية وادهنها بالثوم والليمون وباقي الزيت.'),
    ('Roast 12–15 minutes more until the fish flakes easily.', 'اخبز 12–15 دقيقة أخرى حتى يتفتت السمك بسهولة.')],
    ('Oily fish twice a week is recommended for heart health.', 'يُنصح بتناول السمك الدهني مرتين أسبوعياً لصحة القلب.'))

rec('mujaddara', 'Mujaddara (lentils and bulgur with onions)', 'مجدّرة (عدس وبرغل بالبصل)', 'main', 45, 4, [
    ('brownlentil', 150, 0.75, 'cup'), ('bulgur', 100, 0.5, 'cup'), ('onion', 300, 3, 'piece'),
    ('oliveoil', 20, 1.5, 'tbsp'), ('spices', 4, 1, 'tsp'), ('salt', 1.5, 2, 'pinch')], [
    ('Boil the lentils in plenty of water for 15 minutes.', 'اسلق العدس في ماء وفير 15 دقيقة.'),
    ('Meanwhile fry the sliced onions slowly in the oil until deep golden, about 20 minutes.', 'في الأثناء، حمّر البصل المقطع شرائح ببطء بالزيت حتى يصبح ذهبياً داكناً، نحو 20 دقيقة.'),
    ('Drain most of the water, add bulgur, cumin, salt and half the onions; cover and cook 15 minutes.', 'صفِّ معظم الماء وأضف البرغل والكمون والملح ونصف البصل، وغطِّه واطبخه 15 دقيقة.'),
    ('Serve topped with the remaining onions, with a salad or yoghurt.', 'قدّمها مع باقي البصل وسلطة أو زبادي.')])

rec('chicken_freekeh', 'Chicken and vegetable freekeh', 'فريكة بالدجاج والخضار', 'main', 50, 4, [
    ('chicken', 300, 2, 'piece'), ('freekeh', 160, 1, 'cup'), ('onion', 100, 1, 'piece'),
    ('carrot', 100, 1, 'piece'), ('stock', 600, 600, 'ml'), ('spices', 4, 1, 'tsp'),
    ('oliveoil', 10, 2, 'tsp'), ('almonds', 15, 1, 'tbsp'), ('salt', 1, 1, 'pinch')], [
    ('Brown the diced chicken and onion in the oil.', 'حمّر قطع الدجاج والبصل بالزيت.'),
    ('Add rinsed freekeh, diced carrot, spices and stock. Cover and simmer 30 minutes.', 'أضف الفريكة المغسولة والجزر المقطع والبهارات والمرق، وغطِّه واتركه 30 دقيقة على نار هادئة.'),
    ('Rest 5 minutes and serve with toasted almonds.', 'اتركه 5 دقائق وقدّمه مع اللوز المحمص.')])

rec('fish_sayadieh', 'Spiced white fish with brown rice', 'سمك أبيض متبّل مع الأرز البني (على طريقة الصيادية)', 'main', 50, 4, [
    ('whitefish', 480, 4, 'piece'), ('brownrice', 200, 1, 'cup'), ('onion', 150, 2, 'piece'),
    ('oliveoil', 15, 1, 'tbsp'), ('spices', 5, 2, 'tsp'), ('stock', 500, 500, 'ml'),
    ('lemon', 20, 1, 'tbsp'), ('salt', 1.2, 2, 'pinch')], [
    ('Fry the sliced onions in the oil until well browned.', 'حمّر البصل المقطع بالزيت حتى يتحمّر جيداً.'),
    ('Add rice, half the spices and the stock. Cover and simmer 35 minutes.', 'أضف الأرز ونصف البهارات والمرق، وغطِّه واتركه 35 دقيقة على نار هادئة.'),
    ('Rub the fish with lemon, the rest of the spices and salt; bake at 200°C for 12 minutes.', 'افرك السمك بالليمون وباقي البهارات والملح واخبزه على 200°م لمدة 12 دقيقة.'),
    ('Serve the fish on the rice.', 'قدّم السمك فوق الأرز.')])

rec('turkey_kofta', 'Turkey kofta with yoghurt-cucumber sauce', 'كفتة ديك رومي مع صلصة الخيار باللبن', 'main', 30, 4, [
    ('turkey', 400, 400, 'g'), ('onion', 60, 0.5, 'piece'), ('parsley', 20, 1, 'handful'),
    ('spices', 4, 1, 'tsp'), ('salt', 1, 1, 'pinch'), ('yogurt', 150, 0.66, 'cup'),
    ('cucumber', 100, 1, 'piece'), ('garlic', 3, 1, 'clove'), ('herbs', 5, 1, 'tbsp'),
    ('wwpita', 120, 2, 'piece')], [
    ('Mix the mince with grated onion, parsley, spices and salt; shape 12 fingers.', 'اخلط اللحم المفروم مع البصل المبشور والبقدونس والبهارات والملح، وشكّل 12 أصبعاً.'),
    ('Grill or bake at 220°C for 12–15 minutes until cooked through.', 'اشوِها أو اخبزها على 220°م لمدة 12–15 دقيقة حتى تنضج تماماً.'),
    ('Mix yoghurt, grated cucumber, garlic and mint for the sauce.', 'اخلط الزبادي مع الخيار المبشور والثوم والنعناع للصلصة.'),
    ('Serve with warm pita and the sauce.', 'قدّمها مع الخبز الدافئ والصلصة.')])

rec('beef_stirfry', 'Lean beef and vegetable stir-fry', 'لحم بقري مقلي سريعاً مع الخضار', 'main', 30, 3, [
    ('beef', 300, 300, 'g'), ('broccoli', 200, 2, 'cup'), ('pepper', 150, 1, 'piece'),
    ('carrot', 100, 1, 'piece'), ('garlic', 6, 2, 'clove'), ('ginger', 10, 1, 'tbsp'),
    ('soy', 15, 1, 'tbsp'), ('oliveoil', 10, 2, 'tsp'), ('brownrice', 150, 0.75, 'cup')], [
    ('Cook the rice.', 'اطبخ الأرز.'),
    ('Stir-fry thin beef strips in very hot oil for 2 minutes; remove.', 'اقلِ شرائح اللحم الرقيقة في زيت ساخن جداً دقيقتين ثم ارفعها.'),
    ('Stir-fry the vegetables, garlic and ginger 4 minutes, return the beef with the soy sauce.', 'اقلِ الخضار والثوم والزنجبيل 4 دقائق، وأعد اللحم مع صلصة الصويا.'),
    ('Serve over the rice.', 'قدّمه فوق الأرز.')])

rec('chickpea_spinach_curry', 'Chickpea and spinach curry', 'كاري الحمص والسبانخ', 'main', 35, 4, [
    ('chickpeas', 480, 2, 'can'), ('cannedtomato', 400, 1, 'can'), ('spinach', 150, 3, 'handful'),
    ('onion', 120, 1, 'piece'), ('garlic', 9, 3, 'clove'), ('ginger', 10, 1, 'tbsp'),
    ('spices', 8, 1, 'tbsp'), ('oliveoil', 15, 1, 'tbsp'), ('salt', 1, 1, 'pinch'),
    ('brownrice', 200, 1, 'cup')], [
    ('Cook the rice.', 'اطبخ الأرز.'),
    ('Soften onion, garlic and ginger in the oil, add curry spices for 1 minute.', 'شوِّح البصل والثوم والزنجبيل بالزيت وأضف بهارات الكاري دقيقة واحدة.'),
    ('Add tomatoes and chickpeas, simmer 15 minutes, then stir in the spinach.', 'أضف الطماطم والحمص واتركه 15 دقيقة على نار هادئة، ثم أضف السبانخ.'),
    ('Serve with the rice.', 'قدّمه مع الأرز.')])

rec('bamia', 'Okra stew with lean lamb (bamia)', 'بامية باللحم قليل الدهن', 'main', 70, 4, [
    ('lamb', 300, 300, 'g'), ('okra', 400, 400, 'g'), ('cannedtomato', 400, 1, 'can'),
    ('tomatopaste', 30, 2, 'tbsp'), ('onion', 100, 1, 'piece'), ('garlic', 9, 3, 'clove'),
    ('oliveoil', 10, 2, 'tsp'), ('spices', 4, 1, 'tsp'), ('salt', 1.2, 2, 'pinch')], [
    ('Brown the lamb cubes and onion in the oil.', 'حمّر مكعبات اللحم والبصل بالزيت.'),
    ('Add water to cover and simmer 40 minutes until tender.', 'أضف ماءً يغطيها واتركها 40 دقيقة حتى تطرى.'),
    ('Add tomatoes, paste, okra, garlic and spices; simmer 20 minutes more.', 'أضف الطماطم والمعجون والبامية والثوم والبهارات، واتركها 20 دقيقة أخرى.')],
    ('Serve with a small portion of rice, or with salad for fewer carbs.', 'قدّمها مع كمية صغيرة من الأرز، أو مع السلطة لكربوهيدرات أقل.'))

rec('kidney_herb_chicken', 'Herb chicken with rice and green beans (low potassium)', 'دجاج بالأعشاب مع الأرز والفاصولياء الخضراء (قليل البوتاسيوم)', 'main', 35, 3, [
    ('chicken', 270, 2, 'piece'), ('whiterice', 150, 0.75, 'cup'), ('greenbeans', 200, 2, 'cup'),
    ('oliveoil', 15, 1, 'tbsp'), ('garlic', 6, 2, 'clove'), ('lemon', 20, 1, 'tbsp'),
    ('herbs', 10, 2, 'tbsp')], [
    ('Season the chicken with garlic, lemon, herbs and oil. No salt needed.', 'تبّل الدجاج بالثوم والليمون والأعشاب والزيت، دون ملح.'),
    ('Cook the rice in plenty of water and drain.', 'اطبخ الأرز في ماء وفير ثم صفِّه.'),
    ('Pan-fry the chicken 6 minutes per side; boil the beans 5 minutes and drain.', 'حمّر الدجاج 6 دقائق لكل جانب، واسلق الفاصولياء 5 دقائق وصفِّها.')],
    ('Boiling vegetables and draining the water lowers their potassium.', 'سلق الخضار والتخلص من الماء يقلل البوتاسيوم فيها.'))

rec('egg_fried_rice', 'Egg fried rice with cabbage and peas', 'أرز مقلي بالبيض والملفوف والبازلاء', 'main', 25, 3, [
    ('whiterice', 150, 0.75, 'cup'), ('eggs', 150, 3, 'piece'), ('cabbage', 200, 2, 'cup'),
    ('onion', 60, 0.5, 'piece'), ('peas', 80, 0.5, 'cup'), ('oliveoil', 15, 1, 'tbsp'),
    ('garlic', 6, 2, 'clove'), ('ginger', 5, 1, 'tsp')], [
    ('Cook the rice and let it cool (day-old rice works best).', 'اطبخ الأرز واتركه يبرد (أرز اليوم السابق أفضل).'),
    ('Stir-fry onion, cabbage, garlic and ginger in the oil for 4 minutes; add peas.', 'اقلِ البصل والملفوف والثوم والزنجبيل بالزيت 4 دقائق، ثم أضف البازلاء.'),
    ('Push aside, scramble the eggs, then toss everything with the rice.', 'أزحها جانباً واخفق البيض في المقلاة، ثم قلّب الجميع مع الأرز.')])

rec('tuna_pasta', 'Wholewheat pasta with tuna, tomato and spinach', 'معكرونة قمح كامل بالتونة والطماطم والسبانخ', 'main', 25, 4, [
    ('wwpasta', 240, 2.5, 'cup'), ('tuna', 160, 1, 'can'), ('cannedtomato', 400, 1, 'can'),
    ('garlic', 6, 2, 'clove'), ('onion', 80, 1, 'piece'), ('oliveoil', 15, 1, 'tbsp'),
    ('parsley', 10, 1, 'handful'), ('spinach', 100, 2, 'handful')], [
    ('Cook the pasta in unsalted water.', 'اسلق المعكرونة في ماء دون ملح.'),
    ('Soften onion and garlic in the oil, add tomatoes and simmer 10 minutes.', 'شوِّح البصل والثوم بالزيت، وأضف الطماطم واتركها 10 دقائق.'),
    ('Stir in the tuna and spinach, then the drained pasta and parsley.', 'أضف التونة والسبانخ، ثم المعكرونة المصفاة والبقدونس.')])

rec('garlic_shrimp_quinoa', 'Garlic shrimp with courgette and quinoa', 'روبيان بالثوم مع الكوسا والكينوا', 'main', 25, 3, [
    ('shrimp', 300, 300, 'g'), ('zucchini', 300, 2, 'piece'), ('quinoa', 150, 0.75, 'cup'),
    ('garlic', 9, 3, 'clove'), ('lemon', 20, 1, 'tbsp'), ('oliveoil', 15, 1, 'tbsp'),
    ('spices', 2, 1, 'tsp'), ('salt', 0.8, 1, 'pinch')], [
    ('Cook the quinoa in twice its volume of water for 15 minutes.', 'اطبخ الكينوا في ضعف حجمها من الماء 15 دقيقة.'),
    ('Fry the courgette slices in half the oil until golden; remove.', 'حمّر شرائح الكوسا بنصف الزيت ثم ارفعها.'),
    ('Fry garlic and shrimp in the rest of the oil 3 minutes until pink; add lemon and paprika.', 'اقلِ الثوم والروبيان بباقي الزيت 3 دقائق حتى يتورّد، وأضف الليمون والبابريكا.'),
    ('Serve over quinoa with the courgette.', 'قدّمه فوق الكينوا مع الكوسا.')])

rec('tofu_stirfry', 'Tofu and vegetable stir-fry with sesame', 'توفو مقلي مع الخضار والسمسم', 'main', 30, 4, [
    ('tofu', 400, 400, 'g'), ('broccoli', 200, 2, 'cup'), ('pepper', 150, 1, 'piece'),
    ('mushrooms', 150, 10, 'piece'), ('garlic', 6, 2, 'clove'), ('ginger', 10, 1, 'tbsp'),
    ('soy', 20, 1.5, 'tbsp'), ('sesame', 10, 1, 'tbsp'), ('oliveoil', 10, 2, 'tsp'),
    ('brownrice', 200, 1, 'cup')], [
    ('Cook the rice. Press the tofu dry and cut into cubes.', 'اطبخ الأرز. اضغط التوفو لتجفيفه وقطّعه مكعبات.'),
    ('Fry the tofu in the oil until golden on all sides.', 'حمّر التوفو بالزيت من جميع الجهات.'),
    ('Add vegetables, garlic and ginger; stir-fry 5 minutes, then the soy sauce.', 'أضف الخضار والثوم والزنجبيل وقلّبها 5 دقائق، ثم صلصة الصويا.'),
    ('Sprinkle with sesame and serve with rice.', 'رشّ السمسم وقدّمه مع الأرز.')])

rec('liver_onions', 'Pan-fried liver with onions (iron-rich)', 'كبدة مقلية بالبصل (غنية بالحديد)', 'main', 20, 3, [
    ('liver', 300, 300, 'g'), ('onion', 150, 2, 'piece'), ('oliveoil', 10, 2, 'tsp'),
    ('garlic', 6, 2, 'clove'), ('spices', 3, 1, 'tsp'), ('lemon', 20, 1, 'tbsp'),
    ('salt', 0.8, 1, 'pinch')], [
    ('Fry the sliced onions in the oil until soft.', 'شوِّح البصل المقطع شرائح بالزيت حتى يذبل.'),
    ('Add the liver strips, garlic and spices; cook 4–5 minutes until no longer pink inside.', 'أضف شرائح الكبدة والثوم والبهارات واطبخها 4–5 دقائق حتى تنضج من الداخل.'),
    ('Finish with lemon juice. Serve with salad.', 'أضف عصير الليمون وقدّمها مع السلطة.')],
    ('Not suitable in pregnancy (very high vitamin A) or with gout (high purine).', 'غير مناسبة أثناء الحمل (فيتامين أ مرتفع جداً) ولا لمرضى النقرس (غنية بالبيورين).'))

rec('bean_chili', 'Two-bean vegetable chilli', 'تشيلي الخضار بنوعين من الفاصولياء', 'main', 45, 6, [
    ('kidneybeans', 300, 1.5, 'cup'), ('blackbeans', 300, 1.5, 'cup'), ('onion', 150, 1, 'piece'),
    ('pepper', 150, 1, 'piece'), ('cannedtomato', 800, 2, 'can'), ('garlic', 9, 3, 'clove'),
    ('spices', 10, 1, 'tbsp'), ('oliveoil', 15, 1, 'tbsp'), ('salt', 1, 1, 'pinch'),
    ('corntortilla', 180, 6, 'piece')], [
    ('Soften onion, pepper and garlic in the oil.', 'شوِّح البصل والفلفل والثوم بالزيت.'),
    ('Add cumin, paprika and chilli, then tomatoes and beans.', 'أضف الكمون والبابريكا والشطة، ثم الطماطم والفاصولياء.'),
    ('Simmer 30 minutes until thick. Serve with warm tortillas.', 'اتركه 30 دقيقة حتى يتكثف، وقدّمه مع التورتيلا الدافئة.')])

rec('cauliflower_traybake', 'Roasted cauliflower and chickpeas with tahini', 'قرنبيط وحمص بالفرن مع الطحينة', 'main', 40, 3, [
    ('cauliflower', 600, 1, 'piece'), ('chickpeas', 240, 1, 'can'), ('oliveoil', 20, 1.5, 'tbsp'),
    ('spices', 6, 2, 'tsp'), ('tahini', 30, 2, 'tbsp'), ('lemon', 20, 1, 'tbsp'),
    ('garlic', 3, 1, 'clove'), ('parsley', 10, 1, 'handful'), ('salt', 0.8, 1, 'pinch')], [
    ('Heat the oven to 220°C. Toss florets and chickpeas with oil and spices.', 'سخّن الفرن على 220°م. قلّب القرنبيط والحمص بالزيت والبهارات.'),
    ('Roast 25–30 minutes until golden.', 'اخبزه 25–30 دقيقة حتى يتحمر.'),
    ('Whisk tahini, lemon, garlic and water to a sauce; drizzle over with parsley.', 'اخفق الطحينة مع الليمون والثوم والماء، واسكبها فوقه مع البقدونس.')])

rec('shawarma_bowl', 'Chicken shawarma bowl', 'وعاء شاورما الدجاج', 'main', 40, 4, [
    ('chickenthigh', 450, 450, 'g'), ('spices', 8, 1, 'tbsp'), ('lemon', 30, 2, 'tbsp'),
    ('garlic', 9, 3, 'clove'), ('oliveoil', 15, 1, 'tbsp'), ('yogurt', 120, 0.5, 'cup'),
    ('lettuce', 150, 3, 'cup'), ('tomato', 200, 2, 'piece'), ('cucumber', 150, 1, 'piece'),
    ('brownrice', 150, 0.75, 'cup'), ('salt', 1.2, 2, 'pinch')], [
    ('Marinate the chicken in spices, lemon, garlic, oil and half the yoghurt for 20 minutes.', 'تبّل الدجاج بالبهارات والليمون والثوم والزيت ونصف الزبادي 20 دقيقة.'),
    ('Cook the rice. Roast the chicken at 220°C for 20 minutes, then slice.', 'اطبخ الأرز. اشوِ الدجاج في الفرن على 220°م لمدة 20 دقيقة ثم قطّعه.'),
    ('Build bowls with rice, salad, chicken and the remaining yoghurt with garlic.', 'رتّب الأوعية بالأرز والسلطة والدجاج وباقي الزبادي بالثوم.')])

rec('stuffed_peppers', 'Turkey and rice stuffed peppers', 'فلفل محشي بالديك الرومي والأرز', 'main', 55, 4, [
    ('pepper', 600, 4, 'piece'), ('turkey', 300, 300, 'g'), ('brownrice', 100, 0.5, 'cup'),
    ('onion', 80, 1, 'piece'), ('cannedtomato', 400, 1, 'can'), ('spices', 4, 1, 'tsp'),
    ('herbs', 10, 2, 'tbsp'), ('oliveoil', 10, 2, 'tsp'), ('salt', 0.8, 1, 'pinch')], [
    ('Par-cook the rice for 15 minutes and drain.', 'اسلق الأرز 15 دقيقة وصفِّه.'),
    ('Brown the turkey and onion in the oil, add spices, herbs, rice and half the tomatoes.', 'حمّر اللحم والبصل بالزيت، وأضف البهارات والأعشاب والأرز ونصف الطماطم.'),
    ('Fill the halved peppers, pour the rest of the tomatoes around and bake at 190°C for 30 minutes.', 'احشُ أنصاف الفلفل، واسكب باقي الطماطم حولها، واخبزها على 190°م لمدة 30 دقيقة.')])

rec('baked_fish_veg', 'Baked white fish with tomatoes and courgette', 'سمك أبيض بالفرن مع الطماطم والكوسا', 'main', 30, 2, [
    ('whitefish', 260, 2, 'piece'), ('tomato', 200, 2, 'piece'), ('zucchini', 200, 1, 'piece'),
    ('onion', 60, 0.5, 'piece'), ('oliveoil', 10, 2, 'tsp'), ('lemon', 15, 1, 'tbsp'),
    ('herbs', 10, 2, 'tbsp'), ('potato', 200, 1, 'piece')], [
    ('Heat the oven to 200°C. Slice potato thinly and roast with half the oil for 10 minutes.', 'سخّن الفرن على 200°م. قطّع البطاطس شرائح رقيقة واخبزها بنصف الزيت 10 دقائق.'),
    ('Add sliced tomato, courgette and onion, lay the fish on top.', 'أضف شرائح الطماطم والكوسا والبصل وضع السمك فوقها.'),
    ('Drizzle with lemon, herbs and the rest of the oil; bake 15 minutes.', 'رشّ الليمون والأعشاب وباقي الزيت واخبزه 15 دقيقة.')],
    ('For kidney diets, soak the sliced potato in water for 2 hours first to lower potassium.', 'لأنظمة الكلى، انقع شرائح البطاطس في الماء ساعتين قبل الطهي لتقليل البوتاسيوم.'))

# ---------------- Soups ----------------
rec('lentil_soup', 'Red lentil soup (shorbat adas)', 'شوربة العدس', 'soup', 35, 4, [
    ('redlentil', 200, 1, 'cup'), ('onion', 120, 1, 'piece'), ('carrot', 150, 2, 'piece'),
    ('garlic', 6, 2, 'clove'), ('spices', 5, 2, 'tsp'), ('oliveoil', 15, 1, 'tbsp'),
    ('stock', 1200, 1200, 'ml'), ('lemon', 30, 2, 'tbsp'), ('salt', 1, 1, 'pinch')], [
    ('Soften onion, carrot and garlic in the oil for 5 minutes.', 'شوِّح البصل والجزر والثوم بالزيت 5 دقائق.'),
    ('Add rinsed lentils, cumin and stock; simmer 20 minutes.', 'أضف العدس المغسول والكمون والمرق واتركه 20 دقيقة.'),
    ('Blend smooth and serve with lemon.', 'اخلطه حتى يصبح ناعماً وقدّمه مع الليمون.')])

rec('chicken_veg_soup', 'Chicken and vegetable soup', 'شوربة الدجاج والخضار', 'soup', 45, 5, [
    ('chicken', 250, 2, 'piece'), ('carrot', 150, 2, 'piece'), ('zucchini', 200, 1, 'piece'),
    ('onion', 100, 1, 'piece'), ('potato', 200, 1, 'piece'), ('stock', 1500, 1500, 'ml'),
    ('herbs', 10, 2, 'tbsp'), ('spices', 2, 1, 'tsp'), ('salt', 1, 1, 'pinch')], [
    ('Simmer the chicken in the stock with the onion for 20 minutes; lift out and shred.', 'اسلق الدجاج في المرق مع البصل 20 دقيقة، ثم أخرجه وقطّعه.'),
    ('Add diced vegetables and spices; simmer 15 minutes.', 'أضف الخضار المقطعة والبهارات واتركها 15 دقيقة.'),
    ('Return the chicken, season lightly and add herbs.', 'أعد الدجاج وتبّل قليلاً وأضف الأعشاب.')])

rec('pumpkin_soup', 'Pumpkin and ginger soup', 'شوربة اليقطين بالزنجبيل', 'soup', 35, 4, [
    ('pumpkin', 800, 800, 'g'), ('onion', 120, 1, 'piece'), ('garlic', 6, 2, 'clove'),
    ('ginger', 10, 1, 'tbsp'), ('stock', 800, 800, 'ml'), ('oliveoil', 15, 1, 'tbsp'),
    ('milk', 150, 150, 'ml'), ('spices', 3, 1, 'tsp'), ('salt', 0.8, 1, 'pinch')], [
    ('Soften onion, garlic and ginger in the oil.', 'شوِّح البصل والثوم والزنجبيل بالزيت.'),
    ('Add diced pumpkin, spices and stock; simmer 20 minutes until soft.', 'أضف مكعبات اليقطين والبهارات والمرق واتركها 20 دقيقة حتى تطرى.'),
    ('Blend with the milk until smooth.', 'اخلطها مع الحليب حتى تصبح ناعمة.')])

rec('tomato_white_bean_soup', 'Tomato, courgette and herb soup', 'شوربة الطماطم والكوسا بالأعشاب', 'soup', 30, 4, [
    ('cannedtomato', 800, 2, 'can'), ('zucchini', 300, 2, 'piece'), ('onion', 120, 1, 'piece'),
    ('garlic', 6, 2, 'clove'), ('oliveoil', 15, 1, 'tbsp'), ('stock', 500, 500, 'ml'),
    ('herbs', 10, 2, 'tbsp'), ('spices', 2, 1, 'tsp')], [
    ('Soften onion and garlic in the oil.', 'شوِّح البصل والثوم بالزيت.'),
    ('Add diced courgette, tomatoes, stock and spices; simmer 20 minutes.', 'أضف الكوسا المقطعة والطماطم والمرق والبهارات واتركها 20 دقيقة.'),
    ('Blend half for a thicker soup, finish with fresh herbs.', 'اخلط نصفها لقوام أكثف وزيّنها بالأعشاب.')])

# ---------------- Salads ----------------
rec('tabbouleh', 'Tabbouleh', 'تبولة', 'salad', 20, 4, [
    ('parsley', 150, 3, 'handful'), ('bulgur', 40, 3, 'tbsp'), ('tomato', 250, 3, 'piece'),
    ('springonion', 30, 3, 'piece'), ('herbs', 15, 1, 'handful'), ('lemon', 45, 3, 'tbsp'),
    ('oliveoil', 20, 1.5, 'tbsp'), ('salt', 0.8, 1, 'pinch')], [
    ('Soak the fine bulgur in the lemon juice for 10 minutes.', 'انقع البرغل الناعم في عصير الليمون 10 دقائق.'),
    ('Finely chop parsley, mint, tomato and spring onion.', 'افرم البقدونس والنعناع والطماطم والبصل الأخضر ناعماً.'),
    ('Mix everything with the oil and a pinch of salt.', 'اخلط الجميع مع الزيت ورشة ملح.')],
    ('For gluten-free, use cooked quinoa instead of bulgur.', 'لنسخة خالية من الغلوتين، استخدم الكينوا المطبوخة بدل البرغل.'))

rec('fattoush', 'Fattoush with toasted wholewheat pita', 'فتوش بالخبز الأسمر المحمص', 'salad', 20, 4, [
    ('lettuce', 200, 4, 'cup'), ('tomato', 200, 2, 'piece'), ('cucumber', 200, 2, 'piece'),
    ('pepper', 100, 1, 'piece'), ('springonion', 30, 3, 'piece'), ('parsley', 30, 1, 'handful'),
    ('herbs', 10, 2, 'tbsp'), ('pomegranate', 40, 3, 'tbsp'), ('spices', 3, 1, 'tsp'),
    ('oliveoil', 25, 2, 'tbsp'), ('lemon', 30, 2, 'tbsp'), ('wwpita', 60, 1, 'piece'),
    ('salt', 0.8, 1, 'pinch')], [
    ('Toast the pita in the oven until crisp (no frying) and break into pieces.', 'حمّص الخبز في الفرن حتى يقرمش (دون قلي) وكسّره قطعاً.'),
    ('Chop the vegetables and herbs.', 'قطّع الخضار والأعشاب.'),
    ('Dress with oil, lemon and sumac; add the pita and pomegranate just before serving.', 'تبّلها بالزيت والليمون والسماق، وأضف الخبز والرمان قبل التقديم مباشرة.')])

rec('quinoa_black_bean_salad', 'Quinoa, black bean and avocado salad', 'سلطة الكينوا والفاصولياء السوداء والأفوكادو', 'salad', 25, 4, [
    ('quinoa', 120, 0.66, 'cup'), ('blackbeans', 240, 1, 'can'), ('pepper', 150, 1, 'piece'),
    ('tomato', 150, 2, 'piece'), ('avocado', 150, 1, 'piece'), ('lemon', 30, 2, 'tbsp'),
    ('oliveoil', 15, 1, 'tbsp'), ('herbs', 15, 1, 'handful'), ('spices', 2, 1, 'tsp'),
    ('salt', 0.6, 1, 'pinch')], [
    ('Cook the quinoa and let it cool.', 'اطبخ الكينوا واتركها تبرد.'),
    ('Mix with beans, diced pepper, tomato and avocado.', 'اخلطها مع الفاصولياء والفلفل والطماطم والأفوكادو المقطعة.'),
    ('Dress with lime, oil, coriander and cumin.', 'تبّلها بالليمون والزيت والكزبرة والكمون.')])

rec('greek_chickpea_salad', 'Greek salad with chickpeas', 'سلطة يونانية بالحمص', 'salad', 15, 3, [
    ('cucumber', 200, 2, 'piece'), ('tomato', 200, 2, 'piece'), ('chickpeas', 160, 0.66, 'can'),
    ('feta', 60, 60, 'g'), ('onion', 40, 0.5, 'piece'), ('oliveoil', 20, 1.5, 'tbsp'),
    ('lemon', 15, 1, 'tbsp'), ('spices', 1, 1, 'pinch')], [
    ('Chop the vegetables into chunks and slice the onion thinly.', 'قطّع الخضار مكعبات كبيرة والبصل شرائح رقيقة.'),
    ('Add chickpeas and crumbled feta.', 'أضف الحمص والفيتا المفتتة.'),
    ('Dress with oil, lemon and oregano.', 'تبّلها بالزيت والليمون والزعتر البري.')])

rec('lentil_beet_salad', 'Lentil, beetroot and rocket salad', 'سلطة العدس والشمندر والجرجير', 'salad', 30, 4, [
    ('brownlentil', 120, 0.66, 'cup'), ('beetroot', 300, 3, 'piece'), ('rocket', 80, 2, 'handful'),
    ('walnuts', 30, 2, 'tbsp'), ('feta', 40, 40, 'g'), ('oliveoil', 20, 1.5, 'tbsp'),
    ('vinegar', 15, 1, 'tbsp')], [
    ('Boil the lentils 20 minutes until just tender; drain and cool.', 'اسلق العدس 20 دقيقة حتى يطرى، ثم صفّه واتركه يبرد.'),
    ('Dice the cooked beetroot.', 'قطّع الشمندر المطبوخ مكعبات.'),
    ('Toss with rocket, oil and vinegar; top with walnuts and feta.', 'قلّبها مع الجرجير والزيت والخل، وزيّنها بالجوز والفيتا.')])

rec('tuna_nicoise', 'Tuna, egg and potato salad', 'سلطة التونة والبيض والبطاطس', 'salad', 25, 3, [
    ('tuna', 160, 1, 'can'), ('potato', 300, 2, 'piece'), ('greenbeans', 200, 2, 'cup'),
    ('eggs', 100, 2, 'piece'), ('tomato', 150, 2, 'piece'), ('lettuce', 100, 2, 'cup'),
    ('oliveoil', 20, 1.5, 'tbsp'), ('lemon', 20, 1, 'tbsp')], [
    ('Boil the potatoes 15 minutes, adding the beans for the last 4.', 'اسلق البطاطس 15 دقيقة، وأضف الفاصولياء في آخر 4 دقائق.'),
    ('Hard-boil the eggs for 9 minutes.', 'اسلق البيض 9 دقائق حتى ينضج تماماً.'),
    ('Arrange with lettuce, tomatoes and tuna; dress with oil and lemon.', 'رتّبها مع الخس والطماطم والتونة، وتبّلها بالزيت والليمون.')])

# ---------------- Snacks ----------------
rec('hummus_veg', 'Hummus with vegetable sticks', 'حمص بالطحينة مع أصابع الخضار', 'snack', 15, 8, [
    ('chickpeas', 480, 2, 'can'), ('tahini', 60, 4, 'tbsp'), ('lemon', 45, 3, 'tbsp'),
    ('garlic', 6, 2, 'clove'), ('oliveoil', 15, 1, 'tbsp'), ('salt', 1, 1, 'pinch'),
    ('spices', 1, 1, 'pinch'), ('carrot', 300, 3, 'piece'), ('cucumber', 300, 3, 'piece')], [
    ('Blend chickpeas, tahini, lemon, garlic and a little cold water until very smooth.', 'اخلط الحمص والطحينة والليمون والثوم وقليلاً من الماء البارد حتى يصبح ناعماً جداً.'),
    ('Season with salt and cumin; drizzle with oil.', 'تبّله بالملح والكمون واسكب فوقه الزيت.'),
    ('Serve with carrot and cucumber sticks.', 'قدّمه مع أصابع الجزر والخيار.')])

rec('baba_ghanoush', 'Baba ghanoush', 'بابا غنوج', 'snack', 45, 6, [
    ('eggplant', 700, 2, 'piece'), ('tahini', 45, 3, 'tbsp'), ('lemon', 30, 2, 'tbsp'),
    ('garlic', 6, 2, 'clove'), ('oliveoil', 10, 2, 'tsp'), ('salt', 0.8, 1, 'pinch')], [
    ('Roast the aubergines whole at 220°C (or over a flame) for 35 minutes until collapsed.', 'اشوِ الباذنجان كاملاً على 220°م (أو على اللهب) 35 دقيقة حتى يذبل.'),
    ('Scoop out the flesh and mash with tahini, lemon, garlic and salt.', 'استخرج اللب واهرسه مع الطحينة والليمون والثوم والملح.'),
    ('Serve with the oil on top and vegetables to dip.', 'قدّمه مع الزيت وخضار للتغميس.')])

rec('roasted_chickpeas', 'Crunchy spiced roasted chickpeas', 'حمص محمص متبّل مقرمش', 'snack', 40, 6, [
    ('chickpeas', 480, 2, 'can'), ('oliveoil', 10, 2, 'tsp'), ('spices', 4, 1, 'tsp'),
    ('salt', 0.6, 1, 'pinch')], [
    ('Dry the chickpeas very well on a towel.', 'جفّف الحمص جيداً بمنشفة.'),
    ('Toss with oil and spices; roast at 200°C for 30–35 minutes, shaking once.', 'قلّبه بالزيت والبهارات واحمصه على 200°م لمدة 30–35 دقيقة، مع التقليب مرة.'),
    ('Cool before storing in a jar.', 'اتركه يبرد قبل حفظه في برطمان.')])

rec('apple_pb', 'Apple slices with peanut butter', 'شرائح تفاح بزبدة الفول السوداني', 'snack', 3, 1, [
    ('apple', 150, 1, 'piece'), ('peanutbutter', 16, 1, 'tbsp'), ('cinnamon', 0.5, 1, 'pinch')], [
    ('Slice the apple.', 'قطّع التفاحة شرائح.'),
    ('Serve with peanut butter and a pinch of cinnamon.', 'قدّمها مع زبدة الفول السوداني ورشة قرفة.')])

rec('date_bites', 'Date, almond and cocoa energy bites', 'كرات الطاقة بالتمر واللوز والكاكاو', 'snack', 15, 10, [
    ('dates', 150, 10, 'piece'), ('almonds', 80, 0.5, 'cup'), ('oats', 40, 0.5, 'cup'),
    ('cocoa', 10, 2, 'tbsp'), ('chia', 10, 1, 'tbsp')], [
    ('Blend the almonds and oats until coarse.', 'اطحن اللوز والشوفان طحناً خشناً.'),
    ('Add pitted dates, cocoa and chia; blend until it sticks together.', 'أضف التمر منزوع النوى والكاكاو والشيا واخلط حتى يتماسك.'),
    ('Roll into 20 balls; keep in the fridge. A serving is 2 bites.', 'شكّلها 20 كرة واحفظها في الثلاجة. الحصة كرتان.')],
    ('Dates are sweet: with diabetes keep to one serving.', 'التمر حلو: لمرضى السكري تكفي حصة واحدة.'))

rec('cucumber_yogurt', 'Cucumber and mint yoghurt (khiyar bi laban)', 'خيار باللبن والنعناع', 'snack', 10, 3, [
    ('yogurt', 300, 1.25, 'cup'), ('cucumber', 200, 2, 'piece'), ('garlic', 3, 1, 'clove'),
    ('herbs', 5, 1, 'tbsp'), ('salt', 0.4, 1, 'pinch')], [
    ('Dice or grate the cucumber.', 'قطّع الخيار مكعبات صغيرة أو ابشره.'),
    ('Stir into the yoghurt with crushed garlic, dried mint and a pinch of salt.', 'أضفه إلى اللبن مع الثوم المهروس والنعناع المجفف ورشة ملح.'),
    ('Chill and serve.', 'برّده وقدّمه.')])

# ---------------- Desserts ----------------
rec('baked_apples', 'Baked cinnamon apples with yoghurt', 'تفاح بالقرفة في الفرن مع الزبادي', 'dessert', 35, 4, [
    ('apple', 600, 4, 'piece'), ('cinnamon', 3, 1, 'tsp'), ('walnuts', 30, 2, 'tbsp'),
    ('greekyog', 200, 1, 'cup'), ('honey', 10, 2, 'tsp')], [
    ('Core the apples and fill with chopped walnuts and cinnamon.', 'انزع لب التفاح واحشه بالجوز المفروم والقرفة.'),
    ('Bake at 180°C for 25–30 minutes until soft.', 'اخبزه على 180°م لمدة 25–30 دقيقة حتى يطرى.'),
    ('Serve warm with yoghurt and a little honey.', 'قدّمه دافئاً مع الزبادي وقليل من العسل.')])

rec('chia_pudding', 'Mango chia pudding', 'بودنغ الشيا بالمانجو', 'dessert', 10, 2, [
    ('chia', 40, 3, 'tbsp'), ('almondmilk', 300, 300, 'ml'), ('mango', 150, 1, 'piece'),
    ('cinnamon', 1, 0.5, 'tsp')], [
    ('Stir chia into the almond milk; stir again after 5 minutes.', 'اخلط الشيا مع حليب اللوز، ثم قلّبها مرة أخرى بعد 5 دقائق.'),
    ('Chill at least 2 hours until set.', 'برّدها ساعتين على الأقل حتى تتماسك.'),
    ('Top with diced mango and cinnamon.', 'زيّنها بمكعبات المانجو والقرفة.')])

rec('choc_strawberries', 'Dark chocolate dipped strawberries', 'فراولة مغموسة بالشوكولاتة الداكنة', 'dessert', 20, 4, [
    ('strawberries', 300, 16, 'piece'), ('darkchoc', 40, 40, 'g')], [
    ('Melt the chocolate gently over hot water.', 'ذوّب الشوكولاتة على حمام مائي بلطف.'),
    ('Dip each strawberry halfway and set on baking paper.', 'اغمس نصف كل حبة فراولة وضعها على ورق الخبز.'),
    ('Chill 15 minutes to set.', 'برّدها 15 دقيقة حتى تتماسك.')])

rec('yogurt_bark', 'Frozen yoghurt bark with berries', 'رقائق الزبادي المجمد بالتوت', 'dessert', 10, 6, [
    ('greekyog', 400, 1.75, 'cup'), ('strawberries', 100, 6, 'piece'), ('blueberries', 50, 0.33, 'cup'),
    ('almonds', 20, 2, 'tbsp'), ('honey', 15, 1, 'tbsp')], [
    ('Mix yoghurt and honey; spread 1 cm thick on a lined tray.', 'اخلط الزبادي مع العسل وافرده بسماكة 1 سم على صينية مبطنة.'),
    ('Scatter with berries and chopped almonds.', 'وزّع عليه التوت واللوز المفروم.'),
    ('Freeze 3 hours and break into pieces.', 'جمّده 3 ساعات ثم كسّره قطعاً.')])

rec('oat_banana_cookies', 'Two-ingredient banana oat cookies', 'بسكويت الموز والشوفان', 'dessert', 25, 6, [
    ('banana', 200, 2, 'piece'), ('oats', 120, 1.25, 'cup'), ('cinnamon', 2, 1, 'tsp'),
    ('walnuts', 20, 2, 'tbsp')], [
    ('Mash the bananas and mix in oats, cinnamon and chopped walnuts.', 'اهرس الموز واخلطه مع الشوفان والقرفة والجوز المفروم.'),
    ('Shape 12 cookies on a lined tray.', 'شكّل 12 قطعة على صينية مبطنة.'),
    ('Bake at 180°C for 15 minutes. A serving is 2 cookies.', 'اخبزها على 180°م لمدة 15 دقيقة. الحصة قطعتان.')])
