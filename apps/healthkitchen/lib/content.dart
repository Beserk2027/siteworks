import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:site_core/site_core.dart';

/// Nutrients tracked per 100 g of each ingredient.
const nutrientKeys = ['kcal', 'carb', 'sugar', 'fiber', 'protein', 'fat', 'sat', 'na', 'k', 'p', 'fe'];

/// Units shown for each nutrient.
const nutrientUnit = {
  'kcal': '', 'carb': 'g', 'sugar': 'g', 'fiber': 'g', 'protein': 'g', 'fat': 'g',
  'sat': 'g', 'na': 'mg', 'k': 'mg', 'p': 'mg', 'fe': 'mg',
};

class Ingredient {
  Ingredient(this.id, Map<String, dynamic> j)
      : en = j['en'] as String,
        ar = j['ar'] as String,
        per100 = (j['n'] as Map).map((k, v) => MapEntry(k as String, (v as num).toDouble())),
        flags = ((j['f'] as List?) ?? const []).cast<String>().toSet();
  final String id, en, ar;
  final Map<String, double> per100;
  final Set<String> flags;
  String get name => Strings.isArabic ? ar : en;
}

class Line {
  Line(Map<String, dynamic> j)
      : id = j['i'] as String,
        grams = (j['g'] as num).toDouble(),
        qty = (j['q'] as num?)?.toDouble(),
        unit = j['u'] as String?;
  final String id;
  final double grams;
  final double? qty;
  final String? unit;
}

class Recipe {
  Recipe(Map<String, dynamic> j)
      : id = j['id'] as String,
        en = j['en'] as String,
        ar = j['ar'] as String,
        cat = j['cat'] as String,
        mins = (j['mins'] as num).toInt(),
        serves = (j['serves'] as num).toInt(),
        lines = (j['ing'] as List).map((e) => Line((e as Map).cast())).toList(),
        stepsEn = (j['steps_en'] as List).cast<String>(),
        stepsAr = (j['steps_ar'] as List).cast<String>(),
        tipEn = j['tip_en'] as String?,
        tipAr = j['tip_ar'] as String?,
        sponsor = j['sponsor'] as String?,
        sponsorUrl = j['sponsor_url'] as String?,
        video = j['video'] as String?;
  final String id, en, ar, cat;
  final int mins, serves;
  final List<Line> lines;
  final List<String> stepsEn, stepsAr;
  final String? tipEn, tipAr, sponsor, sponsorUrl;

  /// A chosen how-to video (YouTube link) for this recipe, if any.
  final String? video;

  /// The chosen video, or a YouTube search for the dish in the user's language.
  String get videoUrl {
    if (video != null && video!.isNotEmpty) return video!;
    final q = Strings.isArabic ? 'طريقة عمل $ar' : '$en recipe';
    return 'https://www.youtube.com/results?search_query=${Uri.encodeQueryComponent(q)}';
  }

  String get photo => 'assets/photos/$id.jpg';

  String get name => Strings.isArabic ? ar : en;
  List<String> get steps => Strings.isArabic ? stepsAr : stepsEn;
  String? get tip => Strings.isArabic ? tipAr : tipEn;
}

class Rule {
  Rule(Map<String, dynamic> j)
      : nutrient = j['n'] as String?,
        max = (j['max'] as num?)?.toDouble(),
        min = (j['min'] as num?)?.toDouble(),
        flag = j['flag'] as String?,
        meatMax = (j['meat_max'] as num?)?.toDouble(),
        soft = j['soft'] == true;
  final String? nutrient, flag;
  final double? max, min, meatMax;

  /// A soft rule is a "nice to have": shown, but does not make a recipe unsuitable.
  final bool soft;
}

class Condition {
  Condition(Map<String, dynamic> j)
      : id = j['id'] as String,
        icon = j['icon'] as String? ?? '',
        en = j['en'] as String,
        ar = j['ar'] as String,
        rules = (j['rules'] as List).map((e) => Rule((e as Map).cast())).toList(),
        tipsEn = (j['tips_en'] as List).cast<String>(),
        tipsAr = (j['tips_ar'] as List).cast<String>(),
        sources = (j['sources'] as List).map((e) => (e as List).cast<String>()).toList();
  final String id, icon, en, ar;
  final List<Rule> rules;
  final List<String> tipsEn, tipsAr;
  final List<List<String>> sources;
  String get name => Strings.isArabic ? ar : en;
  List<String> get tips => Strings.isArabic ? tipsAr : tipsEn;
}

/// One rule checked against one recipe.
class Check {
  Check(this.rule, this.pass, this.value, this.culprits);
  final Rule rule;
  final bool pass;
  final double? value;

  /// Ingredients that broke a flag or portion rule.
  final List<Ingredient> culprits;
}

class Content {
  Content(Map<String, dynamic> j)
      : version = (j['version'] as num?)?.toInt() ?? 0,
        ingredients = (j['ingredients'] as Map).map(
            (k, v) => MapEntry(k as String, Ingredient(k, (v as Map).cast()))),
        recipes = [],
        conditions = (j['conditions'] as List).map((e) => Condition((e as Map).cast())).toList() {
    for (final r in (j['recipes'] as List)) {
      final recipe = Recipe((r as Map).cast());
      // Skip a remote recipe that names an ingredient this version doesn't know.
      if (recipe.lines.every((l) => ingredients.containsKey(l.id))) recipes.add(recipe);
    }
  }

  final int version;
  final Map<String, Ingredient> ingredients;
  final List<Recipe> recipes;
  final List<Condition> conditions;

  static late Content instance;

  /// The website copy (refreshed in the background) wins over the bundled
  /// one when it is at least as new, so recipes and limits can be updated
  /// without publishing a new app version.
  static final remote = RemoteConfig(configUrl('healthkitchen.json'), {});

  /// Author and licence of each bundled photo, by recipe id.
  static Map<String, dynamic> photoCredits = {};

  static Future<void> load() async {
    try {
      photoCredits = jsonDecode(await rootBundle.loadString('assets/photos/credits.json')) as Map<String, dynamic>;
    } catch (_) {}
    final bundled = Content(jsonDecode(await rootBundle.loadString('assets/content.json')) as Map<String, dynamic>);
    instance = bundled;
    try {
      final d = remote.data;
      if (d['recipes'] != null && ((d['version'] as num?) ?? 0) >= bundled.version) {
        instance = Content(d);
      }
    } catch (_) {
      instance = bundled;
    }
    remote.refresh();
  }

  Recipe? recipe(String id) {
    for (final r in recipes) {
      if (r.id == id) return r;
    }
    return null;
  }

  Condition? condition(String id) {
    for (final c in conditions) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Nutrition for one serving.
  Map<String, double> perServing(Recipe r) {
    final t = {for (final k in nutrientKeys) k: 0.0};
    for (final l in r.lines) {
      final ing = ingredients[l.id]!;
      for (final k in nutrientKeys) {
        t[k] = t[k]! + (ing.per100[k] ?? 0) * l.grams / 100;
      }
    }
    return t.map((k, v) => MapEntry(k, v / r.serves));
  }

  List<Check> check(Recipe r, Condition c) {
    final n = perServing(r);
    return [
      for (final rule in c.rules)
        if (rule.nutrient != null)
          Check(rule,
              (rule.max == null || n[rule.nutrient]! <= rule.max!) &&
                  (rule.min == null || n[rule.nutrient]! >= rule.min!),
              n[rule.nutrient], const [])
        else if (rule.flag != null)
          _flagCheck(r, rule)
        else if (rule.meatMax != null)
          _meatCheck(r, rule),
    ];
  }

  Check _flagCheck(Recipe r, Rule rule) {
    final bad = <Ingredient>[];
    for (final l in r.lines) {
      final ing = ingredients[l.id]!;
      if (ing.flags.contains(rule.flag) && !bad.contains(ing)) bad.add(ing);
    }
    return Check(rule, bad.isEmpty, null, bad);
  }

  Check _meatCheck(Recipe r, Rule rule) {
    var g = 0.0;
    final which = <Ingredient>[];
    for (final l in r.lines) {
      final ing = ingredients[l.id]!;
      if (ing.flags.contains('m')) {
        g += l.grams;
        which.add(ing);
      }
    }
    g /= r.serves;
    return Check(rule, g <= rule.meatMax!, g, which);
  }

  bool fits(Recipe r, Condition c) => check(r, c).every((x) => x.pass || x.rule.soft);

  /// Conditions from [selected] that this recipe does not fit.
  List<Condition> misfits(Recipe r, Iterable<String> selected) => [
        for (final id in selected)
          if (condition(id) case final c? when !fits(r, c)) c,
      ];
}

/// The user's health profile, favourites and plan, kept on the device.
class Profile {
  static List<String> _list(String key) {
    final raw = Settings.instance.getString(key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).cast<String>();
    } catch (_) {
      return [];
    }
  }

  static Future<void> _setList(String key, List<String> v) =>
      Settings.instance.setString(key, jsonEncode(v));

  static List<String> get conditions => _list('conditions');
  static Future<void> setConditions(List<String> v) => _setList('conditions', v);

  static List<String> get favourites => _list('favourites');
  static Future<void> toggleFavourite(String id) {
    final f = favourites;
    f.contains(id) ? f.remove(id) : f.add(id);
    return _setList('favourites', f);
  }

  static int get people => Settings.instance.getInt('people', 2);
  static Future<void> setPeople(int v) async {
    await Settings.instance.setInt('people', v);
    await Settings.instance.setString('people_changed', '$v'); // notifies listeners
  }

  static bool get disclaimerAccepted => Settings.instance.getString('disclaimer') == 'yes';
  static Future<void> acceptDisclaimer() => Settings.instance.setString('disclaimer', 'yes');

  /// Plan slots: "day_meal" (day 0–6, meal b/l/d) -> recipe id.
  static Map<String, String> get plan {
    final o = const JsonStore('plan').loadObject() ?? {};
    return o.map((k, v) => MapEntry(k, v as String));
  }

  static Future<void> setPlan(Map<String, String> p) => const JsonStore('plan').saveObject(p);

  static List<String> get ticked => _list('ticked');
  static Future<void> setTicked(List<String> v) => _setList('ticked', v);
}
