# Recipes 49 to 100: pasta and noodles, sandwiches and toasts, and more
# Middle Eastern, European and Asian dishes. Same format as recipes.py.

from recipes import rec

# ---------------- Pasta and noodles ----------------
rec('spaghetti_pomodoro', 'Spaghetti with fresh tomato and basil', 'سباغيتي بالطماطم الطازجة والريحان', 'pasta', 20, 2, [
    ('spaghetti', 160, 160, 'g'), ('tomato', 400, 4, 'piece'), ('garlic', 6, 2, 'clove'),
    ('oliveoil', 15, 1, 'tbsp'), ('basil', 10, 1, 'handful'), ('parmesan', 10, 1, 'tbsp'), ('salt', 0.8, 1, 'pinch')], [
    ('Cook the spaghetti in a big pot of water until just tender (al dente).', 'اسلق السباغيتي في قدر كبير من الماء حتى تنضج مع بقاء قوامها متماسكاً.'),
    ('Meanwhile warm the oil and garlic gently, add the chopped tomatoes and cook 8 minutes.', 'في الأثناء سخّن الزيت مع الثوم على نار هادئة، وأضف الطماطم المقطعة واطبخها 8 دقائق.'),
    ('Toss the drained pasta in the sauce with torn basil, a pinch of salt and the parmesan.', 'قلّب المعكرونة المصفاة في الصلصة مع الريحان ورشة ملح والبارميزان.')],
    ('Use wholewheat spaghetti for twice the fibre.', 'استخدم سباغيتي القمح الكامل لتحصل على ضعف الألياف.'))

rec('penne_arrabbiata', 'Wholewheat penne arrabbiata', 'بيني أرابياتا بالقمح الكامل', 'pasta', 25, 2, [
    ('wwpasta', 160, 1.5, 'cup'), ('cannedtomato', 400, 1, 'can'), ('garlic', 9, 3, 'clove'),
    ('chilli', 3, 1, 'tsp'), ('oliveoil', 15, 1, 'tbsp'), ('parsley', 10, 1, 'handful'), ('salt', 0.8, 1, 'pinch')], [
    ('Cook the penne until al dente.', 'اسلق البيني حتى تنضج مع بقاء قوامها متماسكاً.'),
    ('Fry the sliced garlic and chilli in the oil for 1 minute, add the tomatoes and simmer 12 minutes.', 'شوِّح الثوم المقطع والفلفل الحار بالزيت دقيقة، ثم أضف الطماطم واتركها تغلي بهدوء 12 دقيقة.'),
    ('Mix in the pasta, season lightly and finish with parsley.', 'أضف المعكرونة وتبّل قليلاً وزيّن بالبقدونس.')],
    ('Leave out the chilli if spicy food gives you heartburn.', 'استغنِ عن الفلفل الحار إذا كان الطعام الحار يسبب لك الحموضة.'))

rec('spaghetti_bolognese', 'Lean beef bolognese with spaghetti', 'سباغيتي بولونيز باللحم قليل الدهن', 'pasta', 40, 4, [
    ('beef', 400, 400, 'g'), ('onion', 80, 1, 'piece'), ('carrot', 80, 1, 'piece'), ('celery', 50, 1, 'piece'),
    ('garlic', 6, 2, 'clove'), ('cannedtomato', 800, 2, 'can'), ('tomatopaste', 30, 2, 'tbsp'),
    ('oliveoil', 10, 2, 'tsp'), ('herbs', 5, 1, 'tsp'), ('spaghetti', 320, 320, 'g'), ('salt', 1.5, 2, 'pinch')], [
    ('Soften the finely chopped onion, carrot and celery in the oil for 8 minutes.', 'شوِّح البصل والجزر والكرفس المفروم ناعماً بالزيت 8 دقائق.'),
    ('Add the beef and garlic and brown, breaking up the mince.', 'أضف اللحم والثوم وقلّب حتى يتحمر، مع تفتيت اللحم المفروم.'),
    ('Stir in the paste, tomatoes and herbs. Simmer 25 minutes until thick.', 'أضف المعجون والطماطم والأعشاب، واتركها تغلي بهدوء 25 دقيقة حتى تتكاثف.'),
    ('Serve over the cooked spaghetti.', 'قدّمها فوق السباغيتي المسلوقة.')],
    ('Swap half the beef for brown lentils to add fibre and cut saturated fat.', 'استبدل نصف اللحم بالعدس البني لزيادة الألياف وتقليل الدهون المشبعة.'))

rec('pesto_pasta', 'Basil pesto pasta with green beans', 'معكرونة بصلصة البيستو والفاصولياء الخضراء', 'pasta', 20, 2, [
    ('wwpasta', 120, 1.25, 'cup'), ('greenbeans', 200, 2, 'cup'), ('basil', 30, 2, 'handful'),
    ('walnuts', 20, 2, 'tbsp'), ('parmesan', 15, 2, 'tbsp'), ('oliveoil', 20, 1.5, 'tbsp'),
    ('garlic', 3, 1, 'clove'), ('lemon', 15, 1, 'tbsp')], [
    ('Blend the basil, walnuts, parmesan, garlic, lemon and oil with 3 tablespoons of water into a pesto.', 'اخلط الريحان والجوز والبارميزان والثوم والليمون والزيت مع 3 ملاعق ماء حتى تصبح صلصة بيستو.'),
    ('Cook the pasta, adding the chopped beans for the last 4 minutes.', 'اسلق المعكرونة، وأضف الفاصولياء المقطعة في آخر 4 دقائق.'),
    ('Drain and toss with the pesto.', 'صفِّها وقلّبها مع البيستو.')])

rec('salmon_pea_pasta', 'Salmon, pea and lemon pasta', 'معكرونة بالسلمون والبازلاء والليمون', 'pasta', 20, 2, [
    ('wwpasta', 160, 1.5, 'cup'), ('salmon', 200, 2, 'piece'), ('peas', 120, 1, 'cup'),
    ('greekyog', 100, 0.5, 'cup'), ('lemon', 20, 1.5, 'tbsp'), ('herbs', 5, 1, 'handful'), ('salt', 0.8, 1, 'pinch')], [
    ('Cook the pasta, adding the peas for the last 3 minutes.', 'اسلق المعكرونة، وأضف البازلاء في آخر 3 دقائق.'),
    ('Pan-fry the salmon 4 minutes each side, then flake it.', 'حمّر السلمون في مقلاة 4 دقائق لكل جانب ثم فتّته.'),
    ('Mix the yoghurt with lemon and a splash of pasta water, then fold through the pasta, salmon and herbs.', 'اخلط الزبادي مع الليمون وقليل من ماء سلق المعكرونة، ثم قلّبه مع المعكرونة والسلمون والأعشاب.')])

rec('shrimp_linguine', 'Garlic shrimp linguine', 'لينغويني بالروبيان والثوم', 'pasta', 20, 2, [
    ('spaghetti', 120, 120, 'g'), ('shrimp', 200, 200, 'g'), ('zucchini', 150, 1, 'piece'), ('garlic', 9, 3, 'clove'),
    ('oliveoil', 15, 1, 'tbsp'), ('lemon', 15, 1, 'tbsp'), ('spinach', 60, 2, 'handful'),
    ('parsley', 10, 1, 'handful'), ('salt', 0.8, 1, 'pinch')], [
    ('Cook the linguine until al dente.', 'اسلق اللينغويني حتى تنضج مع بقاء قوامها متماسكاً.'),
    ('Fry the courgette ribbons and garlic in the oil for 2 minutes, add the shrimp and cook 3 minutes until pink.', 'شوِّح شرائح الكوسا والثوم بالزيت دقيقتين، ثم أضف الروبيان واطبخه 3 دقائق حتى يتورد.'),
    ('Add the spinach, lemon and pasta with a splash of its water. Toss and finish with parsley.', 'أضف السبانخ والليمون والمعكرونة مع قليل من مائها، وقلّب وزيّن بالبقدونس.')])

rec('lentil_ragu_pasta', 'Lentil ragu with wholewheat spaghetti', 'راغو العدس مع سباغيتي القمح الكامل', 'pasta', 40, 4, [
    ('brownlentil', 160, 0.75, 'cup'), ('onion', 80, 1, 'piece'), ('carrot', 80, 1, 'piece'),
    ('garlic', 6, 2, 'clove'), ('cannedtomato', 800, 2, 'can'), ('oliveoil', 15, 1, 'tbsp'),
    ('herbs', 5, 1, 'tsp'), ('wwpasta', 320, 3, 'cup'), ('salt', 1.5, 2, 'pinch')], [
    ('Soften the chopped onion, carrot and garlic in the oil for 6 minutes.', 'شوِّح البصل والجزر والثوم المقطع بالزيت 6 دقائق.'),
    ('Add the rinsed lentils, tomatoes, herbs and 400 ml water. Simmer 30 minutes until the lentils are soft.', 'أضف العدس المغسول والطماطم والأعشاب و400 مل ماء، واتركه يغلي بهدوء 30 دقيقة حتى يطرى العدس.'),
    ('Season and serve over the cooked spaghetti.', 'تبّل وقدّمه فوق السباغيتي المسلوقة.')])

rec('chicken_spinach_pasta', 'Creamy chicken and spinach pasta (no cream)', 'معكرونة كريمية بالدجاج والسبانخ (دون كريمة)', 'pasta', 25, 2, [
    ('wwpasta', 120, 1.25, 'cup'), ('chicken', 200, 2, 'piece'), ('spinach', 80, 3, 'handful'),
    ('mushrooms', 100, 6, 'piece'), ('garlic', 6, 2, 'clove'), ('greekyog', 120, 0.5, 'cup'),
    ('parmesan', 10, 1, 'tbsp'), ('oliveoil', 10, 2, 'tsp'), ('salt', 0.8, 1, 'pinch')], [
    ('Cook the pasta until al dente.', 'اسلق المعكرونة حتى تنضج مع بقاء قوامها متماسكاً.'),
    ('Fry the sliced chicken in the oil for 6 minutes, add mushrooms and garlic for 3 more.', 'حمّر شرائح الدجاج بالزيت 6 دقائق، ثم أضف الفطر والثوم 3 دقائق أخرى.'),
    ('Off the heat, stir in the spinach, yoghurt, parmesan and pasta with a splash of pasta water.', 'بعيداً عن النار، أضف السبانخ والزبادي والبارميزان والمعكرونة مع قليل من مائها.')],
    ('Adding yoghurt off the heat stops it from splitting.', 'إضافة الزبادي بعيداً عن النار تمنع تكتله.'))

rec('koshari', 'Egyptian koshari with lentils, rice and pasta', 'كشري مصري بالعدس والأرز والمعكرونة', 'pasta', 45, 4, [
    ('brownlentil', 150, 0.75, 'cup'), ('whiterice', 120, 0.66, 'cup'), ('wwpasta', 100, 1, 'cup'),
    ('chickpeas', 160, 1, 'cup'), ('onion', 240, 3, 'piece'), ('oliveoil', 25, 2, 'tbsp'),
    ('cannedtomato', 400, 1, 'can'), ('garlic', 9, 3, 'clove'), ('vinegar', 15, 1, 'tbsp'),
    ('spices', 4, 1, 'tsp'), ('salt', 1.5, 2, 'pinch')], [
    ('Boil the lentils 20 minutes until just tender. Cook the rice and pasta separately.', 'اسلق العدس 20 دقيقة حتى يطرى، واطبخ الأرز والمعكرونة كلاً على حدة.'),
    ('Slowly fry the sliced onions in the oil for 15 minutes until deep golden.', 'اقلِ البصل المقطع شرائح بالزيت على نار هادئة 15 دقيقة حتى يصبح ذهبياً داكناً.'),
    ('Simmer the tomatoes with garlic, cumin and vinegar for 10 minutes.', 'اطبخ الطماطم مع الثوم والكمون والخل 10 دقائق.'),
    ('Layer rice, lentils, pasta and chickpeas, then top with the sauce and crispy onions.', 'رتّب الأرز والعدس والمعكرونة والحمص طبقات، ثم أضف الصلصة والبصل المقرمش.')],
    ('Bake the onions at 200°C with a little oil instead of frying to save fat.', 'اخبز البصل على 200°م مع قليل من الزيت بدل قليه لتقليل الدهون.'))

rec('sesame_noodles', 'Sesame chicken noodles with vegetables', 'نودلز بالدجاج والسمسم والخضار', 'pasta', 20, 2, [
    ('eggnoodles', 120, 120, 'g'), ('chicken', 200, 2, 'piece'), ('broccoli', 150, 1.5, 'cup'),
    ('carrot', 80, 1, 'piece'), ('springonion', 30, 2, 'piece'), ('soy', 15, 1, 'tbsp'),
    ('sesameoil', 10, 2, 'tsp'), ('ginger', 10, 1, 'tbsp'), ('honey', 7, 1, 'tsp'), ('sesame', 5, 1, 'tsp')], [
    ('Cook the noodles, rinse in cold water and drain.', 'اسلق النودلز واشطفها بماء بارد وصفِّها.'),
    ('Stir-fry the sliced chicken in half the sesame oil for 5 minutes, add broccoli and carrot for 3 minutes.', 'قلّب شرائح الدجاج بنصف زيت السمسم على نار عالية 5 دقائق، ثم أضف البروكلي والجزر 3 دقائق.'),
    ('Mix soy, ginger, honey and the rest of the oil, toss everything with the noodles and top with spring onion and sesame.', 'اخلط الصويا والزنجبيل والعسل وباقي الزيت، وقلّب الجميع مع النودلز، وزيّنها بالبصل الأخضر والسمسم.')])

rec('pad_thai', 'Lighter shrimp pad thai', 'باد تاي بالروبيان (نسخة أخف)', 'pasta', 25, 2, [
    ('ricenoodles', 120, 120, 'g'), ('shrimp', 180, 180, 'g'), ('eggs', 100, 2, 'piece'),
    ('beansprouts', 100, 1, 'cup'), ('springonion', 30, 2, 'piece'), ('peanuts', 20, 2, 'tbsp'),
    ('fishsauce', 10, 2, 'tsp'), ('lemon', 20, 1.5, 'tbsp'), ('honey', 10, 1.5, 'tsp'),
    ('oliveoil', 10, 2, 'tsp'), ('garlic', 6, 2, 'clove')], [
    ('Soak the rice noodles in hot water for 8 minutes and drain.', 'انقع نودلز الأرز في ماء ساخن 8 دقائق وصفِّها.'),
    ('Stir-fry the garlic and shrimp in the oil for 2 minutes, push aside and scramble the eggs.', 'قلّب الثوم والروبيان بالزيت دقيقتين، ثم أزحهما جانباً واخفق البيض في المقلاة.'),
    ('Add the noodles, fish sauce, lime and honey and toss 2 minutes. Add sprouts and spring onion, top with crushed peanuts.', 'أضف النودلز وصلصة السمك والليمون والعسل وقلّب دقيقتين، ثم البراعم والبصل الأخضر، وزيّنها بالفول السوداني المجروش.')])

rec('pasta_primavera', 'Spring vegetable pasta primavera', 'معكرونة بريمافيرا بخضار الربيع', 'pasta', 25, 2, [
    ('wwpasta', 160, 1.5, 'cup'), ('zucchini', 150, 1, 'piece'), ('pepper', 100, 1, 'piece'),
    ('peas', 80, 0.66, 'cup'), ('tomato', 150, 10, 'piece'), ('garlic', 6, 2, 'clove'),
    ('oliveoil', 15, 1, 'tbsp'), ('lemon', 10, 2, 'tsp'), ('basil', 10, 1, 'handful'), ('parmesan', 10, 1, 'tbsp')], [
    ('Cook the pasta, adding the peas for the last 3 minutes.', 'اسلق المعكرونة، وأضف البازلاء في آخر 3 دقائق.'),
    ('Sauté the courgette, pepper and garlic in the oil for 5 minutes, add the halved cherry tomatoes for 2 more.', 'شوِّح الكوسا والفلفل والثوم بالزيت 5 دقائق، ثم أضف الطماطم الكرزية المقسومة دقيقتين.'),
    ('Toss with the pasta, lemon, basil and parmesan.', 'قلّبها مع المعكرونة والليمون والريحان والبارميزان.')])

# ---------------- Sandwiches and toasts ----------------
rec('bruschetta_tomato', 'Classic tomato and basil bruschetta', 'بروسكيتا الطماطم والريحان الكلاسيكية', 'sandwich', 15, 2, [
    ('baguette', 100, 4, 'piece'), ('tomato', 250, 3, 'piece'), ('basil', 10, 1, 'handful'),
    ('garlic', 3, 1, 'clove'), ('oliveoil', 15, 1, 'tbsp'), ('vinegar', 5, 1, 'tsp'), ('salt', 0.5, 1, 'pinch')], [
    ('Dice the tomatoes and mix with torn basil, half the oil, vinegar and salt. Leave 10 minutes.', 'قطّع الطماطم مكعبات واخلطها مع الريحان ونصف الزيت والخل والملح، واتركها 10 دقائق.'),
    ('Toast the bread slices, rub them with the cut garlic and brush with the rest of the oil.', 'حمّص شرائح الخبز وافركها بفص الثوم المقطوع وادهنها بباقي الزيت.'),
    ('Spoon the tomatoes on top just before eating.', 'ضع خليط الطماطم فوقها قبل الأكل مباشرة.')],
    ('Use wholegrain bread for more fibre and a slower rise in blood sugar.', 'استخدم خبز الحبوب الكاملة لمزيد من الألياف وارتفاع أبطأ في سكر الدم.'))

rec('bruschetta_mushroom', 'Garlic mushroom and spinach toast', 'توست بالفطر والثوم والسبانخ', 'sandwich', 15, 2, [
    ('wgbread', 140, 4, 'piece'), ('mushrooms', 250, 15, 'piece'), ('spinach', 60, 2, 'handful'),
    ('garlic', 6, 2, 'clove'), ('oliveoil', 15, 1, 'tbsp'), ('parsley', 5, 1, 'tbsp'),
    ('lemon', 5, 1, 'tsp'), ('salt', 0.5, 1, 'pinch')], [
    ('Fry the sliced mushrooms in the oil over high heat for 5 minutes until golden.', 'حمّر الفطر المقطع بالزيت على نار عالية 5 دقائق حتى يصبح ذهبياً.'),
    ('Add the garlic and spinach and cook until wilted. Season with lemon and salt.', 'أضف الثوم والسبانخ حتى تذبل، وتبّل بالليمون والملح.'),
    ('Pile onto the toasted bread and scatter with parsley.', 'ضعه فوق الخبز المحمص وزيّنه بالبقدونس.')])

rec('liver_pate_toast', 'Chicken liver pâté on toast (occasional treat)', 'باتيه كبدة الدجاج على التوست (للمناسبات)', 'sandwich', 25, 6, [
    ('chickenliver', 300, 300, 'g'), ('butter', 40, 3, 'tbsp'), ('onion', 80, 1, 'piece'),
    ('garlic', 6, 2, 'clove'), ('herbs', 3, 1, 'tsp'), ('salt', 1, 1, 'pinch'), ('wgbread', 210, 6, 'piece')], [
    ('Trim the livers. Soften the onion and garlic in half the butter for 5 minutes.', 'نظّف الكبدة. شوِّح البصل والثوم بنصف الزبدة 5 دقائق.'),
    ('Add the livers and cook 4 to 5 minutes until browned outside and no longer pink inside.', 'أضف الكبدة واطبخها 4 إلى 5 دقائق حتى تتحمر من الخارج ولا يبقى داخلها وردياً.'),
    ('Blend with the rest of the butter, herbs and salt until smooth. Chill 2 hours.', 'اخلطها في الخلاط مع باقي الزبدة والأعشاب والملح حتى تنعم، وبرّدها ساعتين.'),
    ('Spread thinly on toast. A serving is one slice.', 'افردها طبقة رقيقة على التوست. الحصة شريحة واحدة.')],
    ('Liver is very high in vitamin A and cholesterol. Do not eat it in pregnancy (NHS), and keep it to once a week at most otherwise. Not suitable for gout. Cook livers until no pink remains.',
     'الكبدة غنية جداً بفيتامين أ والكوليسترول. لا تأكليها أثناء الحمل (NHS)، ولا تتجاوز مرة واحدة في الأسبوع في غير ذلك. غير مناسبة للنقرس. اطبخ الكبدة حتى لا يبقى أي لون وردي.'))

rec('foie_gras_toast', 'Foie gras on toast with fresh figs (special occasion)', 'فوا غرا على التوست مع التين الطازج (للمناسبات الخاصة)', 'sandwich', 10, 4, [
    ('foiegras', 200, 200, 'g'), ('baguette', 120, 8, 'piece'), ('fig', 160, 4, 'piece'),
    ('rocket', 30, 1, 'handful'), ('honey', 5, 1, 'tsp')], [
    ('Chill the foie gras well, then slice it with a knife dipped in hot water.', 'برّد الفوا غرا جيداً ثم قطّعه بسكين مغموسة في ماء ساخن.'),
    ('Toast the thin baguette slices.', 'حمّص شرائح الباغيت الرقيقة.'),
    ('Top each with a little rocket, a slice of foie gras and fig, and a drop of honey. A serving is 2 small toasts.', 'ضع على كل شريحة قليلاً من الجرجير وشريحة فوا غرا وتين وقطرة عسل. الحصة قطعتان صغيرتان.')],
    ('Foie gras is very high in saturated fat, cholesterol and vitamin A. Avoid it in pregnancy (NHS) and with gout, and keep it for rare occasions if you have heart disease or high cholesterol.',
     'الفوا غرا غني جداً بالدهون المشبعة والكوليسترول وفيتامين أ. تجنّبيه أثناء الحمل (NHS) وتجنّبه مع النقرس، واجعله للمناسبات النادرة إذا كان لديك مرض في القلب أو ارتفاع في الكوليسترول.'))

rec('avocado_egg_toast', 'Avocado toast with a poached egg', 'توست الأفوكادو مع بيضة مسلوقة', 'sandwich', 10, 1, [
    ('wgbread', 70, 2, 'piece'), ('avocado', 70, 0.5, 'piece'), ('eggs', 50, 1, 'piece'),
    ('lemon', 5, 1, 'tsp'), ('tomato', 60, 5, 'piece'), ('spices', 1, 1, 'pinch'), ('salt', 0.3, 1, 'pinch')], [
    ('Poach the egg in barely simmering water for 3 to 4 minutes.', 'اسلق البيضة في ماء يغلي بهدوء 3 إلى 4 دقائق.'),
    ('Mash the avocado with lemon, salt and a pinch of chilli or paprika.', 'اهرس الأفوكادو مع الليمون والملح ورشة بابريكا.'),
    ('Spread on the toast, add the egg and the halved cherry tomatoes.', 'افرده على التوست وضع البيضة والطماطم الكرزية المقسومة.')],
    ('Cook the yolk until firm if you are pregnant.', 'إذا كنتِ حاملاً فأنضجي الصفار جيداً.'))

rec('chicken_avocado_wrap', 'Grilled chicken and avocado wrap', 'راب الدجاج المشوي والأفوكادو', 'sandwich', 20, 2, [
    ('wwwrap', 120, 2, 'piece'), ('chicken', 200, 2, 'piece'), ('avocado', 80, 0.5, 'piece'),
    ('lettuce', 60, 2, 'handful'), ('tomato', 100, 1, 'piece'), ('greekyog', 40, 2, 'tbsp'),
    ('lemon', 10, 2, 'tsp'), ('spices', 2, 1, 'tsp'), ('salt', 0.5, 1, 'pinch')], [
    ('Rub the chicken with spices and salt and grill 6 minutes each side, then slice.', 'تبّل الدجاج بالبهارات والملح واشوِه 6 دقائق لكل جانب، ثم قطّعه شرائح.'),
    ('Mash the avocado with lemon and yoghurt.', 'اهرس الأفوكادو مع الليمون والزبادي.'),
    ('Spread on the wraps, add lettuce, tomato and chicken, and roll up tightly.', 'افرده على خبز التورتيلا، وأضف الخس والطماطم والدجاج، ولفّه جيداً.')])

rec('falafel_wrap', 'Baked falafel pita with tahini', 'فلافل بالفرن في خبز عربي مع الطحينة', 'sandwich', 35, 3, [
    ('chickpeas', 300, 2, 'cup'), ('onion', 50, 0.5, 'piece'), ('garlic', 6, 2, 'clove'),
    ('parsley', 20, 1, 'handful'), ('herbs', 10, 1, 'handful'), ('spices', 4, 1, 'tsp'),
    ('oliveoil', 15, 1, 'tbsp'), ('wwpita', 180, 3, 'piece'), ('tahini', 30, 2, 'tbsp'),
    ('lemon', 15, 1, 'tbsp'), ('tomato', 100, 1, 'piece'), ('cucumber', 100, 1, 'piece'), ('salt', 0.8, 1, 'pinch')], [
    ('Pulse the chickpeas, onion, garlic, herbs, cumin and salt in a processor until coarse.', 'افرم الحمص والبصل والثوم والأعشاب والكمون والملح في محضرة الطعام حتى يصبح خشناً.'),
    ('Shape 12 small patties, brush with the oil and bake at 200°C for 20 minutes, turning once.', 'شكّل 12 قرصاً صغيراً وادهنها بالزيت واخبزها على 200°م لمدة 20 دقيقة مع قلبها مرة.'),
    ('Thin the tahini with lemon and water. Fill the pitas with falafel, salad and tahini sauce.', 'خفّف الطحينة بالليمون والماء، واحشُ الخبز بالفلافل والسلطة وصلصة الطحينة.')])

rec('labneh_zaatar_toast', 'Labneh, za\'atar and cucumber toast', 'توست باللبنة والزعتر والخيار', 'sandwich', 5, 1, [
    ('wgbread', 70, 2, 'piece'), ('labneh', 60, 3, 'tbsp'), ('cucumber', 80, 0.5, 'piece'),
    ('tomato', 60, 0.5, 'piece'), ('spices', 2, 1, 'tsp'), ('oliveoil', 5, 1, 'tsp'), ('herbs', 3, 1, 'tbsp')], [
    ('Toast the bread.', 'حمّص الخبز.'),
    ('Spread with labneh and top with sliced cucumber, tomato and mint.', 'افرد اللبنة وضع فوقها شرائح الخيار والطماطم والنعناع.'),
    ('Sprinkle with za\'atar and drizzle with the olive oil.', 'رشّ الزعتر وزيت الزيتون.')])

rec('tuna_sandwich', 'Tuna, yoghurt and cucumber sandwich', 'ساندويتش التونة بالزبادي والخيار', 'sandwich', 10, 2, [
    ('wgbread', 140, 4, 'piece'), ('tuna', 120, 1, 'can'), ('greekyog', 60, 3, 'tbsp'),
    ('lemon', 10, 2, 'tsp'), ('cucumber', 100, 1, 'piece'), ('springonion', 15, 1, 'piece'), ('lettuce', 40, 1, 'handful')], [
    ('Mix the drained tuna with yoghurt, lemon and chopped spring onion.', 'اخلط التونة المصفاة مع الزبادي والليمون والبصل الأخضر المفروم.'),
    ('Fill the bread with lettuce, cucumber slices and the tuna mix.', 'احشُ الخبز بالخس وشرائح الخيار وخليط التونة.')],
    ('Yoghurt instead of mayonnaise saves about 150 kcal per sandwich.', 'الزبادي بدل المايونيز يوفّر نحو 150 سعرة في كل ساندويتش.'))

rec('turkey_hummus_pita', 'Turkey kofta and hummus pita', 'خبز عربي بكفتة الديك الرومي والحمص', 'sandwich', 25, 2, [
    ('turkey', 200, 200, 'g'), ('onion', 40, 0.5, 'piece'), ('parsley', 10, 1, 'handful'),
    ('spices', 3, 1, 'tsp'), ('wwpita', 120, 2, 'piece'), ('hummus', 60, 4, 'tbsp'),
    ('lettuce', 40, 1, 'handful'), ('tomato', 100, 1, 'piece'), ('salt', 0.5, 1, 'pinch')], [
    ('Mix the turkey with grated onion, parsley, spices and salt. Shape 6 small fingers.', 'اخلط الديك الرومي مع البصل المبشور والبقدونس والبهارات والملح، وشكّل 6 أصابع صغيرة.'),
    ('Grill or pan-fry 8 to 10 minutes, turning, until cooked through.', 'اشوِها أو حمّرها 8 إلى 10 دقائق مع التقليب حتى تنضج تماماً.'),
    ('Spread the pitas with hummus and fill with salad and kofta.', 'افرد الحمص على الخبز واحشه بالسلطة والكفتة.')])

rec('banh_mi', 'Chicken bánh mì with quick pickles', 'ساندويتش بان مي بالدجاج والمخللات السريعة', 'sandwich', 25, 2, [
    ('baguette', 150, 1, 'piece'), ('chicken', 200, 2, 'piece'), ('carrot', 80, 1, 'piece'),
    ('cucumber', 80, 0.5, 'piece'), ('vinegar', 30, 2, 'tbsp'), ('honey', 7, 1, 'tsp'),
    ('herbs', 10, 1, 'handful'), ('soy', 10, 2, 'tsp'), ('garlic', 3, 1, 'clove'), ('greekyog', 30, 2, 'tbsp')], [
    ('Toss thin strips of carrot and cucumber with vinegar and half the honey. Leave 15 minutes.', 'اخلط شرائح الجزر والخيار الرفيعة مع الخل ونصف العسل، واتركها 15 دقيقة.'),
    ('Marinate the chicken in soy, garlic and the rest of the honey, then grill 6 minutes each side and slice.', 'تبّل الدجاج بالصويا والثوم وباقي العسل، ثم اشوِه 6 دقائق لكل جانب وقطّعه.'),
    ('Fill the split baguette with yoghurt, chicken, drained pickles and coriander.', 'احشُ الباغيت المفتوح بالزبادي والدجاج والمخللات المصفاة والكزبرة.')])

rec('caprese_sandwich', 'Tomato, mozzarella and basil ciabatta', 'تشاباتا بالطماطم والموزاريلا والريحان', 'sandwich', 10, 2, [
    ('baguette', 140, 2, 'piece'), ('mozzarella', 80, 80, 'g'), ('tomato', 200, 2, 'piece'),
    ('basil', 10, 1, 'handful'), ('rocket', 30, 1, 'handful'), ('oliveoil', 10, 2, 'tsp'), ('vinegar', 5, 1, 'tsp')], [
    ('Split the ciabatta and toast lightly.', 'افتح خبز التشاباتا وحمّصه قليلاً.'),
    ('Layer rocket, sliced tomato, mozzarella and basil.', 'رتّب الجرجير وشرائح الطماطم والموزاريلا والريحان.'),
    ('Drizzle with oil and a few drops of vinegar, then close.', 'رشّ الزيت وقطرات من الخل، ثم أغلق الساندويتش.')])

# ---------------- Middle Eastern ----------------
rec('chicken_machboos', 'Gulf chicken machboos with brown rice', 'مجبوس دجاج خليجي بالأرز البني', 'main', 60, 4, [
    ('chickenthigh', 500, 6, 'piece'), ('brownrice', 300, 1.5, 'cup'), ('onion', 160, 2, 'piece'),
    ('tomato', 200, 2, 'piece'), ('garlic', 9, 3, 'clove'), ('spices', 8, 2, 'tsp'),
    ('cinnamon', 2, 1, 'tsp'), ('oliveoil', 15, 1, 'tbsp'), ('stock', 800, 800, 'ml'),
    ('herbs', 10, 1, 'handful'), ('salt', 1.5, 2, 'pinch')], [
    ('Brown the onion in the oil, then the chicken with garlic and the baharat spices.', 'حمّر البصل بالزيت، ثم الدجاج مع الثوم والبهارات.'),
    ('Add the chopped tomato, a dried lime if you have one, and the stock. Simmer 25 minutes.', 'أضف الطماطم المقطعة ولومية إن وجدت والمرق، واتركه يغلي بهدوء 25 دقيقة.'),
    ('Lift out the chicken, add the rinsed rice to the broth and cook covered 30 minutes.', 'أخرج الدجاج وأضف الأرز المغسول إلى المرق واطبخه مغطى 30 دقيقة.'),
    ('Put the chicken back on top for the last 10 minutes and serve with coriander.', 'أعد الدجاج فوق الأرز في آخر 10 دقائق، وقدّمه مع الكزبرة.')],
    ('Use unsalted stock: ready stock cubes can add a day\'s salt.', 'استخدم مرقاً غير مملح، فمكعبات المرق الجاهزة قد تضيف ملح يوم كامل.'))

rec('shish_tawook', 'Shish tawook with garlic yoghurt and salad', 'شيش طاووق مع لبن بالثوم وسلطة', 'main', 30, 2, [
    ('chicken', 300, 3, 'piece'), ('yogurt', 100, 0.5, 'cup'), ('lemon', 20, 1.5, 'tbsp'),
    ('garlic', 9, 3, 'clove'), ('tomatopaste', 15, 1, 'tbsp'), ('spices', 3, 1, 'tsp'),
    ('oliveoil', 10, 2, 'tsp'), ('greekyog', 80, 4, 'tbsp'), ('lettuce', 100, 3, 'handful'),
    ('cucumber', 100, 1, 'piece'), ('wwpita', 60, 1, 'piece'), ('salt', 0.8, 1, 'pinch')], [
    ('Marinate the chicken cubes in yoghurt, lemon, 2 garlic cloves, paste, spices and oil for at least 30 minutes.', 'تبّل مكعبات الدجاج باللبن والليمون وفصّي ثوم والمعجون والبهارات والزيت 30 دقيقة على الأقل.'),
    ('Thread onto skewers and grill 10 to 12 minutes, turning, until cooked through.', 'اشبكها في أسياخ واشوِها 10 إلى 12 دقيقة مع التقليب حتى تنضج تماماً.'),
    ('Mix the Greek yoghurt with the last crushed garlic clove. Serve with salad and warm pita.', 'اخلط الزبادي اليوناني مع فص الثوم الأخير المهروس، وقدّمه مع السلطة والخبز الدافئ.')])

rec('molokhia', 'Molokhia with chicken', 'ملوخية بالدجاج', 'main', 45, 4, [
    ('molokhia', 400, 400, 'g'), ('chicken', 400, 4, 'piece'), ('stock', 1000, 1000, 'ml'),
    ('garlic', 15, 5, 'clove'), ('spices', 4, 1, 'tsp'), ('oliveoil', 15, 1, 'tbsp'),
    ('lemon', 20, 1.5, 'tbsp'), ('brownrice', 200, 1, 'cup'), ('salt', 1.5, 2, 'pinch')], [
    ('Simmer the chicken in the stock for 25 minutes, then lift it out. Cook the rice separately.', 'اسلق الدجاج في المرق 25 دقيقة ثم أخرجه، واطبخ الأرز على حدة.'),
    ('Add the molokhia to the broth and simmer 5 minutes without boiling hard.', 'أضف الملوخية إلى المرق واتركها على نار هادئة 5 دقائق دون غليان شديد.'),
    ('Fry the crushed garlic and coriander in the oil until fragrant, stir into the pot with the lemon.', 'شوِّح الثوم المهروس والكزبرة اليابسة بالزيت حتى تفوح رائحتهما، ثم أضفهما إلى القدر مع الليمون.'),
    ('Serve with the chicken and rice.', 'قدّمها مع الدجاج والأرز.')])

rec('kibbeh_tray', 'Baked kibbeh tray (lean)', 'كبة بالصينية (قليلة الدهن)', 'main', 60, 6, [
    ('beef', 500, 500, 'g'), ('bulgur', 250, 1.5, 'cup'), ('onion', 160, 2, 'piece'),
    ('spices', 6, 2, 'tsp'), ('walnuts', 30, 3, 'tbsp'), ('oliveoil', 25, 2, 'tbsp'),
    ('greekyog', 300, 1.5, 'cup'), ('cucumber', 200, 2, 'piece'), ('salt', 2, 2, 'pinch')], [
    ('Soak the fine bulgur 15 minutes and squeeze dry. Knead with two thirds of the beef, one onion, spices and salt.', 'انقع البرغل الناعم 15 دقيقة واعصره، ثم اعجنه مع ثلثي اللحم وبصلة والبهارات والملح.'),
    ('For the filling, fry the second onion with the rest of the beef and the walnuts.', 'للحشوة، حمّر البصلة الثانية مع باقي اللحم والجوز.'),
    ('Press half the kibbeh into an oiled tray, add the filling, then the rest of the kibbeh. Score into diamonds and brush with oil.', 'افرد نصف الكبة في صينية مدهونة، ثم الحشوة، ثم باقي الكبة. قطّعها معينات وادهنها بالزيت.'),
    ('Bake at 190°C for 35 minutes. Serve with yoghurt and cucumber.', 'اخبزها على 190°م لمدة 35 دقيقة، وقدّمها مع الزبادي والخيار.')])

rec('harira', 'Moroccan harira (lentil, chickpea and tomato soup)', 'حريرة مغربية (شوربة العدس والحمص والطماطم)', 'soup', 50, 6, [
    ('lamb', 200, 200, 'g'), ('redlentil', 150, 0.75, 'cup'), ('chickpeas', 240, 1.5, 'cup'),
    ('onion', 160, 2, 'piece'), ('celery', 100, 2, 'piece'), ('cannedtomato', 800, 2, 'can'),
    ('tomatopaste', 30, 2, 'tbsp'), ('spices', 8, 2, 'tsp'), ('herbs', 20, 1, 'handful'),
    ('parsley', 20, 1, 'handful'), ('oliveoil', 15, 1, 'tbsp'), ('lemon', 30, 2, 'tbsp'), ('salt', 2, 2, 'pinch')], [
    ('Brown the diced lamb, onion and celery in the oil with ginger, turmeric and cinnamon.', 'حمّر مكعبات اللحم والبصل والكرفس بالزيت مع الزنجبيل والكركم والقرفة.'),
    ('Add the tomatoes, paste, lentils and 1.5 litres of water. Simmer 35 minutes.', 'أضف الطماطم والمعجون والعدس و1.5 لتر ماء، واتركها تغلي بهدوء 35 دقيقة.'),
    ('Add the chickpeas and herbs for the last 10 minutes and serve with lemon.', 'أضف الحمص والأعشاب في آخر 10 دقائق، وقدّمها مع الليمون.')],
    ('A classic for breaking the fast in Ramadan: filling, warm and full of fibre.', 'طبق تقليدي للإفطار في رمضان: مُشبع ودافئ وغني بالألياف.'))

rec('muhammara', 'Muhammara (roasted pepper and walnut dip)', 'محمّرة (غموس الفلفل المشوي والجوز)', 'snack', 25, 6, [
    ('pepper', 400, 3, 'piece'), ('walnuts', 60, 0.5, 'cup'), ('wgbread', 30, 1, 'piece'),
    ('pommolasses', 15, 1, 'tbsp'), ('oliveoil', 15, 1, 'tbsp'), ('spices', 2, 1, 'tsp'),
    ('lemon', 10, 2, 'tsp'), ('garlic', 3, 1, 'clove'), ('carrot', 300, 3, 'piece'), ('salt', 0.8, 1, 'pinch')], [
    ('Roast the peppers at 220°C for 20 minutes until charred, then peel.', 'اشوِ الفلفل على 220°م لمدة 20 دقيقة حتى يتفحم، ثم قشّره.'),
    ('Blend with the walnuts, toasted bread, molasses, cumin, lemon, garlic and half the oil until thick.', 'اخلطه مع الجوز والخبز المحمص والدبس والكمون والليمون والثوم ونصف الزيت حتى يصبح كثيفاً.'),
    ('Drizzle with the rest of the oil and serve with carrot sticks.', 'رشّ باقي الزيت وقدّمه مع أصابع الجزر.')])

rec('menemen', 'Turkish menemen (eggs with peppers and tomato)', 'منمن تركي (بيض بالفلفل والطماطم)', 'breakfast', 15, 2, [
    ('eggs', 200, 4, 'piece'), ('pepper', 150, 2, 'piece'), ('tomato', 300, 3, 'piece'),
    ('onion', 50, 0.5, 'piece'), ('oliveoil', 10, 2, 'tsp'), ('spices', 1, 1, 'pinch'),
    ('parsley', 5, 1, 'tbsp'), ('wgbread', 70, 2, 'piece'), ('salt', 0.5, 1, 'pinch')], [
    ('Soften the onion and sliced green peppers in the oil for 5 minutes.', 'شوِّح البصل والفلفل الأخضر المقطع بالزيت 5 دقائق.'),
    ('Add the grated tomatoes and cook 5 minutes until jammy.', 'أضف الطماطم المبشورة واطبخها 5 دقائق حتى تتكاثف.'),
    ('Stir in the beaten eggs gently until softly set. Serve with parsley and bread.', 'أضف البيض المخفوق وقلّب برفق حتى يتماسك بقوام طري، وقدّمه مع البقدونس والخبز.')],
    ('Cook the eggs until firm if you are pregnant.', 'إذا كنتِ حاملاً فأنضجي البيض جيداً.'))

rec('fattet_hummus', 'Fatteh with chickpeas and yoghurt', 'فتة الحمص باللبن', 'breakfast', 20, 3, [
    ('wwpita', 120, 2, 'piece'), ('chickpeas', 320, 2, 'cup'), ('greekyog', 250, 1, 'cup'),
    ('tahini', 20, 1, 'tbsp'), ('garlic', 3, 1, 'clove'), ('lemon', 15, 1, 'tbsp'),
    ('almonds', 15, 1, 'tbsp'), ('spices', 1, 1, 'tsp'), ('parsley', 5, 1, 'tbsp'), ('salt', 0.5, 1, 'pinch')], [
    ('Toast the pita pieces in the oven at 200°C for 8 minutes until crisp.', 'حمّص قطع الخبز في الفرن على 200°م لمدة 8 دقائق حتى تقرمش.'),
    ('Warm the chickpeas with a little of their water.', 'سخّن الحمص مع قليل من مائه.'),
    ('Mix the yoghurt with tahini, crushed garlic, lemon and salt.', 'اخلط الزبادي مع الطحينة والثوم المهروس والليمون والملح.'),
    ('Layer bread, chickpeas and yoghurt. Top with toasted almonds, cumin and parsley.', 'رتّب الخبز ثم الحمص ثم اللبن، وزيّنها باللوز المحمص والكمون والبقدونس.')])

rec('umm_ali', 'Lighter umm ali (bread pudding with nuts)', 'أم علي (نسخة أخف)', 'dessert', 35, 6, [
    ('wgbread', 140, 4, 'piece'), ('milk', 600, 600, 'ml'), ('honey', 30, 2, 'tbsp'),
    ('almonds', 30, 3, 'tbsp'), ('walnuts', 20, 2, 'tbsp'), ('dates', 40, 4, 'piece'), ('cinnamon', 2, 1, 'tsp')], [
    ('Heat the oven to 200°C. Toast the bread pieces and spread them in a baking dish with the chopped nuts and dates.', 'سخّن الفرن على 200°م. حمّص قطع الخبز ورتّبها في صينية مع المكسرات المقطعة والتمر.'),
    ('Warm the milk with the honey and cinnamon and pour over.', 'سخّن الحليب مع العسل والقرفة واسكبه فوقها.'),
    ('Bake 15 to 20 minutes until golden on top. Serve warm.', 'اخبزها 15 إلى 20 دقيقة حتى يتحمر الوجه، وقدّمها دافئة.')],
    ('The classic uses puff pastry and cream: this version has about a third of the fat.', 'الوصفة التقليدية تستخدم عجينة البف والقشطة، وهذه النسخة فيها نحو ثلث الدهون.'))

# ---------------- European ----------------
rec('ratatouille', 'Ratatouille with white beans', 'راتاتوي بالفاصولياء البيضاء', 'main', 50, 4, [
    ('eggplant', 300, 1, 'piece'), ('zucchini', 300, 2, 'piece'), ('pepper', 200, 2, 'piece'),
    ('onion', 160, 2, 'piece'), ('garlic', 9, 3, 'clove'), ('cannedtomato', 400, 1, 'can'),
    ('whitebeans', 240, 1.5, 'cup'), ('oliveoil', 25, 2, 'tbsp'), ('herbs', 5, 1, 'tsp'),
    ('basil', 10, 1, 'handful'), ('salt', 1.5, 2, 'pinch')], [
    ('Cut all the vegetables into 2 cm pieces.', 'قطّع جميع الخضار قطعاً بحجم 2 سم.'),
    ('Soften the onion and garlic in the oil, add the aubergine and peppers and cook 10 minutes.', 'شوِّح البصل والثوم بالزيت، ثم أضف الباذنجان والفلفل واطبخها 10 دقائق.'),
    ('Add the courgettes, tomatoes and herbs. Cover and simmer 25 minutes.', 'أضف الكوسا والطماطم والأعشاب، وغطِّها واتركها تغلي بهدوء 25 دقيقة.'),
    ('Stir in the beans for 5 minutes and finish with basil.', 'أضف الفاصولياء 5 دقائق وزيّنها بالريحان.')])

rec('gazpacho', 'Spanish gazpacho (chilled tomato soup)', 'غازباتشو إسباني (شوربة الطماطم الباردة)', 'soup', 15, 4, [
    ('tomato', 800, 8, 'piece'), ('cucumber', 200, 1, 'piece'), ('pepper', 150, 1, 'piece'),
    ('onion', 40, 0.5, 'piece'), ('garlic', 3, 1, 'clove'), ('wgbread', 35, 1, 'piece'),
    ('oliveoil', 30, 2, 'tbsp'), ('vinegar', 15, 1, 'tbsp'), ('salt', 1.5, 2, 'pinch')], [
    ('Roughly chop the vegetables and bread.', 'قطّع الخضار والخبز قطعاً كبيرة.'),
    ('Blend everything with 150 ml cold water until very smooth.', 'اخلط الجميع مع 150 مل ماء بارد حتى يصبح ناعماً جداً.'),
    ('Chill at least 2 hours. Serve topped with diced cucumber.', 'برّدها ساعتين على الأقل، وقدّمها مع مكعبات الخيار.')],
    ('Perfect for a hot UAE summer: no cooking at all.', 'مثالية لصيف الإمارات الحار، فهي لا تحتاج إلى طبخ.'))

rec('minestrone', 'Italian minestrone with beans and pasta', 'مينستروني إيطالي بالفاصولياء والمعكرونة', 'soup', 40, 6, [
    ('onion', 80, 1, 'piece'), ('carrot', 160, 2, 'piece'), ('celery', 100, 2, 'piece'),
    ('zucchini', 200, 1, 'piece'), ('garlic', 6, 2, 'clove'), ('cannedtomato', 400, 1, 'can'),
    ('whitebeans', 240, 1.5, 'cup'), ('wwpasta', 80, 0.75, 'cup'), ('spinach', 60, 2, 'handful'),
    ('stock', 1500, 1500, 'ml'), ('oliveoil', 15, 1, 'tbsp'), ('parmesan', 20, 2, 'tbsp'), ('salt', 1.5, 2, 'pinch')], [
    ('Soften the chopped onion, carrot and celery in the oil for 8 minutes.', 'شوِّح البصل والجزر والكرفس المقطع بالزيت 8 دقائق.'),
    ('Add garlic, courgette, tomatoes and stock. Simmer 15 minutes.', 'أضف الثوم والكوسا والطماطم والمرق، واتركها تغلي بهدوء 15 دقيقة.'),
    ('Add the pasta and beans and cook 10 minutes, then the spinach.', 'أضف المعكرونة والفاصولياء واطبخها 10 دقائق، ثم السبانخ.'),
    ('Serve with a little grated parmesan.', 'قدّمها مع قليل من البارميزان المبشور.')])

rec('chicken_souvlaki', 'Greek chicken souvlaki with tzatziki', 'سوفلاكي الدجاج اليوناني مع التزاتزيكي', 'main', 30, 2, [
    ('chicken', 300, 3, 'piece'), ('lemon', 30, 2, 'tbsp'), ('oliveoil', 15, 1, 'tbsp'),
    ('garlic', 6, 2, 'clove'), ('herbs', 3, 1, 'tsp'), ('greekyog', 150, 0.66, 'cup'),
    ('cucumber', 150, 1, 'piece'), ('tomato', 150, 2, 'piece'), ('onion', 40, 0.5, 'piece'),
    ('wwpita', 120, 2, 'piece'), ('salt', 0.8, 1, 'pinch')], [
    ('Marinate the chicken cubes in lemon, oil, 1 garlic clove and oregano for 20 minutes.', 'تبّل مكعبات الدجاج بالليمون والزيت وفص ثوم والزعتر البري (أوريغانو) 20 دقيقة.'),
    ('Grate half the cucumber, squeeze it and mix with yoghurt and the other garlic clove for tzatziki.', 'ابشر نصف الخيار واعصره واخلطه مع الزبادي وفص الثوم الآخر لعمل التزاتزيكي.'),
    ('Grill the skewers 10 to 12 minutes. Serve in pita with tomato, onion, cucumber and tzatziki.', 'اشوِ الأسياخ 10 إلى 12 دقيقة، وقدّمها في الخبز مع الطماطم والبصل والخيار والتزاتزيكي.')])

rec('seafood_paella', 'Seafood paella with brown rice', 'باييا المأكولات البحرية بالأرز البني', 'main', 50, 4, [
    ('brownrice', 280, 1.5, 'cup'), ('shrimp', 250, 250, 'g'), ('whitefish', 250, 250, 'g'),
    ('onion', 80, 1, 'piece'), ('pepper', 150, 1, 'piece'), ('garlic', 9, 3, 'clove'),
    ('tomato', 200, 2, 'piece'), ('peas', 120, 1, 'cup'), ('spices', 4, 1, 'tsp'),
    ('stock', 900, 900, 'ml'), ('oliveoil', 20, 1.5, 'tbsp'), ('lemon', 30, 2, 'tbsp'), ('salt', 1.5, 2, 'pinch')], [
    ('Soften the onion, pepper and garlic in the oil in a wide pan. Add grated tomato, paprika and a pinch of saffron.', 'شوِّح البصل والفلفل والثوم بالزيت في مقلاة واسعة، ثم أضف الطماطم المبشورة والبابريكا ورشة زعفران.'),
    ('Stir in the rice, add the hot stock and simmer 30 minutes without stirring.', 'أضف الأرز ثم المرق الساخن، واتركه على نار هادئة 30 دقيقة دون تقليب.'),
    ('Push the fish pieces, shrimp and peas into the rice and cook 8 to 10 minutes more. Serve with lemon.', 'ادفع قطع السمك والروبيان والبازلاء داخل الأرز واطبخها 8 إلى 10 دقائق أخرى، وقدّمها مع الليمون.')])

rec('barley_risotto', 'Mushroom and barley risotto', 'ريزوتو الشعير بالفطر', 'main', 45, 3, [
    ('barley', 180, 1, 'cup'), ('mushrooms', 300, 18, 'piece'), ('onion', 80, 1, 'piece'),
    ('garlic', 6, 2, 'clove'), ('stock', 900, 900, 'ml'), ('spinach', 60, 2, 'handful'),
    ('parmesan', 25, 3, 'tbsp'), ('oliveoil', 15, 1, 'tbsp'), ('herbs', 3, 1, 'tsp'), ('salt', 0.8, 1, 'pinch')], [
    ('Soften the onion and garlic in the oil, add the sliced mushrooms and cook 6 minutes.', 'شوِّح البصل والثوم بالزيت، ثم أضف الفطر المقطع واطبخه 6 دقائق.'),
    ('Add the barley and thyme, then the hot stock a ladle at a time over 35 minutes, stirring often.', 'أضف الشعير والزعتر، ثم المرق الساخن مغرفة بعد مغرفة خلال 35 دقيقة مع التقليب المتكرر.'),
    ('When tender and creamy, stir in the spinach and parmesan.', 'عندما يطرى ويصبح كريمياً، أضف السبانخ والبارميزان.')],
    ('Barley has a low glycaemic index and plenty of soluble fibre, which helps cholesterol.', 'الشعير منخفض المؤشر الجلايسيمي وغني بالألياف الذائبة التي تساعد على خفض الكوليسترول.'))

rec('spanish_tortilla', 'Spanish tortilla (potato and onion omelette)', 'تورتيا إسبانية (عجة البطاطس والبصل)', 'breakfast', 35, 4, [
    ('potato', 400, 3, 'piece'), ('onion', 120, 1, 'piece'), ('eggs', 300, 6, 'piece'),
    ('oliveoil', 20, 1.5, 'tbsp'), ('pepper', 100, 1, 'piece'), ('salt', 1, 1, 'pinch')], [
    ('Slice the potatoes thinly and cook gently with the onion and pepper in the oil, covered, for 15 minutes.', 'قطّع البطاطس شرائح رقيقة واطبخها على نار هادئة مع البصل والفلفل بالزيت مغطاة 15 دقيقة.'),
    ('Mix the potatoes into the beaten eggs with the salt.', 'اخلط البطاطس مع البيض المخفوق والملح.'),
    ('Pour back into the pan and cook 6 minutes, flip with a plate and cook 4 minutes more.', 'أعد الخليط إلى المقلاة واطبخه 6 دقائق، ثم اقلبه بمساعدة طبق واطبخه 4 دقائق أخرى.')],
    ('Classic tortilla uses much more oil: baking the potatoes first also works.', 'التورتيا التقليدية تستخدم زيتاً أكثر بكثير، ويمكنك خبز البطاطس أولاً بدلاً من ذلك.'))

rec('cod_provencal', 'Baked white fish Provençal', 'سمك أبيض بالفرن على الطريقة البروفنسية', 'main', 30, 2, [
    ('whitefish', 300, 2, 'piece'), ('tomato', 300, 20, 'piece'), ('olives', 30, 10, 'piece'),
    ('onion', 50, 0.5, 'piece'), ('garlic', 6, 2, 'clove'), ('oliveoil', 15, 1, 'tbsp'),
    ('herbs', 3, 1, 'tsp'), ('potato', 300, 2, 'piece'), ('greenbeans', 150, 1.5, 'cup')], [
    ('Heat the oven to 200°C. Roast the halved cherry tomatoes, onion, garlic and olives with the oil for 10 minutes.', 'سخّن الفرن على 200°م. اخبز الطماطم الكرزية المقسومة والبصل والثوم والزيتون مع الزيت 10 دقائق.'),
    ('Nestle the fish in the tray, sprinkle with herbs and bake 12 minutes.', 'ضع السمك بينها ورشّ الأعشاب واخبزه 12 دقيقة.'),
    ('Serve with boiled potatoes and green beans.', 'قدّمه مع البطاطس المسلوقة والفاصولياء الخضراء.')])

rec('panzanella', 'Panzanella (Tuscan bread and tomato salad)', 'بانزانيلا (سلطة الخبز والطماطم التوسكانية)', 'salad', 20, 2, [
    ('wgbread', 100, 3, 'piece'), ('tomato', 400, 4, 'piece'), ('cucumber', 150, 1, 'piece'),
    ('onion', 40, 0.5, 'piece'), ('basil', 15, 1, 'handful'), ('whitebeans', 120, 0.75, 'cup'),
    ('oliveoil', 20, 1.5, 'tbsp'), ('vinegar', 15, 1, 'tbsp'), ('salt', 0.8, 1, 'pinch')], [
    ('Toast the bread cubes in the oven until crisp.', 'حمّص مكعبات الخبز في الفرن حتى تقرمش.'),
    ('Mix the chopped tomatoes, cucumber, onion and beans with oil, vinegar and salt.', 'اخلط الطماطم والخيار والبصل المقطع والفاصولياء مع الزيت والخل والملح.'),
    ('Fold in the bread and basil and leave 10 minutes so the bread soaks up the juices.', 'أضف الخبز والريحان واتركها 10 دقائق حتى يتشرب الخبز العصارة.')])

# ---------------- Asian ----------------
rec('teriyaki_chicken_bowl', 'Teriyaki chicken rice bowl', 'وعاء أرز بدجاج الترياكي', 'main', 30, 2, [
    ('chickenthigh', 250, 3, 'piece'), ('brownrice', 120, 0.66, 'cup'), ('soy', 20, 4, 'tsp'),
    ('honey', 15, 2, 'tsp'), ('ginger', 10, 1, 'tbsp'), ('garlic', 3, 1, 'clove'),
    ('broccoli', 150, 1.5, 'cup'), ('carrot', 80, 1, 'piece'), ('sesame', 5, 1, 'tsp'), ('oliveoil', 5, 1, 'tsp')], [
    ('Cook the rice. Steam the broccoli and carrot for 4 minutes.', 'اطبخ الأرز، واطهُ البروكلي والجزر على البخار 4 دقائق.'),
    ('Pan-fry the chicken in the oil for 6 minutes each side.', 'حمّر الدجاج بالزيت 6 دقائق لكل جانب.'),
    ('Add soy, honey, ginger, garlic and 3 tablespoons of water. Bubble until sticky, then slice.', 'أضف الصويا والعسل والزنجبيل والثوم و3 ملاعق ماء، واتركها تغلي حتى تتكاثف، ثم قطّع الدجاج.'),
    ('Serve over rice with the vegetables and sesame.', 'قدّمه فوق الأرز مع الخضار والسمسم.')])

rec('thai_green_curry', 'Thai green chicken curry', 'كاري الدجاج الأخضر التايلاندي', 'main', 30, 4, [
    ('chicken', 400, 4, 'piece'), ('currypaste', 40, 2, 'tbsp'), ('coconutmilk', 400, 1, 'can'),
    ('greenbeans', 150, 1.5, 'cup'), ('pepper', 150, 1, 'piece'), ('zucchini', 150, 1, 'piece'),
    ('fishsauce', 5, 1, 'tsp'), ('lemon', 15, 1, 'tbsp'), ('basil', 10, 1, 'handful'),
    ('brownrice', 240, 1.25, 'cup'), ('oliveoil', 5, 1, 'tsp')], [
    ('Cook the rice. Fry the curry paste in the oil for 1 minute.', 'اطبخ الأرز، وشوِّح معجون الكاري بالزيت دقيقة.'),
    ('Add the sliced chicken and cook 4 minutes, then the coconut milk and 100 ml water.', 'أضف شرائح الدجاج واطبخها 4 دقائق، ثم حليب جوز الهند و100 مل ماء.'),
    ('Add the vegetables and simmer 8 minutes. Season with fish sauce and lime, add basil and serve with rice.', 'أضف الخضار واتركها تغلي بهدوء 8 دقائق، وتبّل بصلصة السمك والليمون، وأضف الريحان وقدّمه مع الأرز.')],
    ('Light coconut milk has about a third of the fat of regular coconut milk.', 'حليب جوز الهند الخفيف فيه نحو ثلث دهون الحليب العادي.'))

rec('dal_tadka', 'Indian dal tadka with brown rice', 'دال تادكا هندي مع الأرز البني', 'main', 40, 4, [
    ('redlentil', 250, 1.25, 'cup'), ('onion', 80, 1, 'piece'), ('tomato', 200, 2, 'piece'),
    ('garlic', 9, 3, 'clove'), ('ginger', 10, 1, 'tbsp'), ('spices', 6, 2, 'tsp'),
    ('oliveoil', 15, 1, 'tbsp'), ('herbs', 10, 1, 'handful'), ('brownrice', 240, 1.25, 'cup'),
    ('spinach', 100, 3, 'handful'), ('salt', 1.5, 2, 'pinch')], [
    ('Simmer the rinsed lentils in 900 ml water with turmeric for 20 minutes until soft. Cook the rice.', 'اسلق العدس المغسول في 900 مل ماء مع الكركم 20 دقيقة حتى يطرى، واطبخ الأرز.'),
    ('For the tadka, fry cumin seeds, onion, garlic and ginger in the oil, then add the tomato for 5 minutes.', 'للتادكا، شوِّح بذور الكمون والبصل والثوم والزنجبيل بالزيت، ثم أضف الطماطم 5 دقائق.'),
    ('Stir the tadka and spinach into the dal, season and finish with coriander.', 'أضف التادكا والسبانخ إلى العدس وتبّل وزيّنه بالكزبرة.')])

rec('chicken_tikka', 'Yoghurt-marinated chicken tikka with salad', 'دجاج تكا متبل بالزبادي مع سلطة', 'main', 35, 2, [
    ('chicken', 300, 3, 'piece'), ('yogurt', 120, 0.5, 'cup'), ('lemon', 15, 1, 'tbsp'),
    ('garlic', 6, 2, 'clove'), ('ginger', 10, 1, 'tbsp'), ('spices', 6, 2, 'tsp'),
    ('onion', 80, 1, 'piece'), ('cucumber', 150, 1, 'piece'), ('tomato', 150, 1, 'piece'),
    ('herbs', 10, 1, 'handful'), ('wwpita', 60, 1, 'piece'), ('salt', 0.8, 1, 'pinch')], [
    ('Marinate the chicken cubes in yoghurt, lemon, garlic, ginger and garam masala for at least 1 hour.', 'تبّل مكعبات الدجاج بالزبادي والليمون والثوم والزنجبيل والغرام ماسالا ساعة على الأقل.'),
    ('Thread onto skewers and grill or bake at 220°C for 15 minutes, turning once.', 'اشبكها في أسياخ واشوِها أو اخبزها على 220°م لمدة 15 دقيقة مع قلبها مرة.'),
    ('Serve with a salad of onion, cucumber, tomato and coriander, and warm bread.', 'قدّمه مع سلطة البصل والخيار والطماطم والكزبرة، وخبز دافئ.')])

rec('miso_soup', 'Miso soup with tofu and greens', 'شوربة الميسو بالتوفو والخضار', 'soup', 15, 2, [
    ('miso', 30, 2, 'tbsp'), ('tofu', 150, 150, 'g'), ('spinach', 60, 2, 'handful'),
    ('mushrooms', 60, 4, 'piece'), ('springonion', 15, 1, 'piece'), ('ginger', 5, 1, 'tsp')], [
    ('Bring 700 ml water to a simmer with the ginger and sliced mushrooms for 5 minutes.', 'سخّن 700 مل ماء حتى يغلي بهدوء مع الزنجبيل والفطر المقطع 5 دقائق.'),
    ('Add the tofu cubes and spinach for 2 minutes.', 'أضف مكعبات التوفو والسبانخ دقيقتين.'),
    ('Off the heat, whisk the miso with a little broth and stir in. Top with spring onion.', 'بعيداً عن النار، اخفق الميسو مع قليل من المرق وأضفه، وزيّنها بالبصل الأخضر.')],
    ('Miso is salty: keep the rest of the day lower in salt.', 'الميسو مالح، فخفّف الملح في باقي اليوم.'))

rec('summer_rolls', 'Vietnamese shrimp summer rolls', 'لفائف الربيع الفيتنامية بالروبيان', 'snack', 25, 4, [
    ('ricepaper', 80, 8, 'piece'), ('shrimp', 200, 200, 'g'), ('ricenoodles', 60, 60, 'g'),
    ('lettuce', 80, 2, 'handful'), ('carrot', 80, 1, 'piece'), ('cucumber', 100, 1, 'piece'),
    ('herbs', 15, 1, 'handful'), ('peanutbutter', 30, 2, 'tbsp'), ('soy', 10, 2, 'tsp'), ('lemon', 10, 2, 'tsp')], [
    ('Cook the shrimp 2 minutes and halve lengthways. Soak the noodles and drain.', 'اسلق الروبيان دقيقتين واقسمه بالطول، وانقع النودلز وصفِّها.'),
    ('Dip each rice paper in warm water for 10 seconds and lay flat.', 'اغمس كل ورقة أرز في ماء دافئ 10 ثوانٍ وافردها.'),
    ('Fill with lettuce, noodles, vegetables, herbs and shrimp, fold in the sides and roll up.', 'احشها بالخس والنودلز والخضار والأعشاب والروبيان، واطوِ الجانبين ولفّها.'),
    ('Mix peanut butter, soy, lime and water into a dip. A serving is 2 rolls.', 'اخلط زبدة الفول السوداني والصويا والليمون والماء لعمل صلصة. الحصة لفافتان.')])

rec('bibimbap', 'Korean beef bibimbap', 'بيبيمباب كوري باللحم', 'main', 35, 2, [
    ('brownrice', 120, 0.66, 'cup'), ('beef', 150, 150, 'g'), ('eggs', 100, 2, 'piece'),
    ('spinach', 100, 3, 'handful'), ('carrot', 80, 1, 'piece'), ('mushrooms', 100, 6, 'piece'),
    ('beansprouts', 80, 1, 'cup'), ('soy', 15, 1, 'tbsp'), ('sesameoil', 10, 2, 'tsp'),
    ('garlic', 3, 1, 'clove'), ('chilli', 2, 1, 'tsp')], [
    ('Cook the rice. Stir-fry the thin beef strips with garlic and half the soy for 3 minutes.', 'اطبخ الأرز، وقلّب شرائح اللحم الرفيعة مع الثوم ونصف الصويا 3 دقائق.'),
    ('Quickly cook each vegetable separately in a little sesame oil.', 'اطبخ كل نوع من الخضار على حدة سريعاً بقليل من زيت السمسم.'),
    ('Fry the eggs. Arrange the beef and vegetables over the rice, top with the egg, rest of the soy and chilli.', 'اقلِ البيض. رتّب اللحم والخضار فوق الأرز، وضع البيضة وباقي الصويا والفلفل الحار.')])

rec('steamed_ginger_fish', 'Chinese steamed fish with ginger and spring onion', 'سمك مطهو على البخار بالزنجبيل والبصل الأخضر على الطريقة الصينية', 'main', 25, 2, [
    ('whitefish', 300, 2, 'piece'), ('ginger', 20, 2, 'tbsp'), ('springonion', 45, 3, 'piece'),
    ('soy', 15, 1, 'tbsp'), ('sesameoil', 5, 1, 'tsp'), ('brownrice', 120, 0.66, 'cup'),
    ('broccoli', 200, 2, 'cup'), ('herbs', 5, 1, 'handful')], [
    ('Cook the rice. Lay the fish on a plate with half the ginger strips.', 'اطبخ الأرز، وضع السمك في طبق مع نصف شرائح الزنجبيل.'),
    ('Steam 8 to 10 minutes until it flakes. Steam the broccoli alongside.', 'اطهُه على البخار 8 إلى 10 دقائق حتى يتفتت بسهولة، واطهُ البروكلي معه.'),
    ('Top with the rest of the ginger, spring onion and coriander. Drizzle with soy and hot sesame oil.', 'ضع فوقه باقي الزنجبيل والبصل الأخضر والكزبرة، ورشّ الصويا وزيت السمسم الساخن.')])

rec('asian_cucumber_salad', 'Asian smashed cucumber salad with chickpeas', 'سلطة الخيار المهروس على الطريقة الآسيوية مع الحمص', 'salad', 10, 2, [
    ('cucumber', 300, 2, 'piece'), ('chickpeas', 160, 1, 'cup'), ('vinegar', 15, 1, 'tbsp'),
    ('soy', 10, 2, 'tsp'), ('sesameoil', 10, 2, 'tsp'), ('garlic', 3, 1, 'clove'),
    ('honey', 5, 1, 'tsp'), ('sesame', 5, 1, 'tsp'), ('herbs', 5, 1, 'handful')], [
    ('Smash the cucumbers lightly with a rolling pin and cut into chunks.', 'اهرس الخيار برفق بالشوبك وقطّعه قطعاً.'),
    ('Whisk vinegar, soy, sesame oil, garlic and honey.', 'اخفق الخل والصويا وزيت السمسم والثوم والعسل.'),
    ('Toss with the cucumbers and chickpeas, and top with sesame and coriander.', 'قلّبها مع الخيار والحمص، وزيّنها بالسمسم والكزبرة.')])

rec('mango_lassi', 'Mango lassi with cardamom', 'لاسي المانجو بالهيل', 'snack', 5, 2, [
    ('mango', 200, 1, 'piece'), ('yogurt', 250, 1, 'cup'), ('milk', 100, 100, 'ml'),
    ('spices', 1, 1, 'pinch'), ('almonds', 10, 1, 'tbsp')], [
    ('Blend the mango, yoghurt, milk and a pinch of ground cardamom until smooth.', 'اخلط المانجو والزبادي والحليب ورشة هيل مطحون حتى يصبح ناعماً.'),
    ('Pour over ice and top with chopped almonds.', 'اسكبه فوق الثلج وزيّنه باللوز المقطع.')],
    ('No added sugar: ripe mango is sweet enough.', 'دون سكر مضاف، فالمانجو الناضجة حلوة بما يكفي.'))
