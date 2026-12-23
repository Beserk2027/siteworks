import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:healthkitchen/content.dart';
import 'package:healthkitchen/home.dart';
import 'package:healthkitchen/recipe.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:site_core/site_core.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Settings.load();
    Content.instance = Content(jsonDecode(File('assets/content.json').readAsStringSync()) as Map<String, dynamic>);
  });

  test('Arabic amounts use the right counted form', () {
    Line cups(num q) => Line({'i': 'oats', 'g': 100, 'q': q, 'u': 'cup'});
    Settings.instance.languageCode = 'ar';
    expect([for (final n in [1, 2, 3, 0.5]) lineAmount(cups(n), 1)], ['1 كوب', 'كوبان', '3 أكواب', '½ كوب']);
    Settings.instance.languageCode = 'en';
    expect(lineAmount(cups(2), 1), '2 cups');
  });

  test('every recipe has steps in both languages and known ingredients', () {
    final c = Content.instance;
    expect(c.recipes.length, greaterThanOrEqualTo(40));
    for (final r in c.recipes) {
      expect(r.stepsEn.length, r.stepsAr.length, reason: r.id);
      for (final k in nutrientKeys) {
        expect(c.perServing(r)[k]!.isFinite, isTrue, reason: '${r.id} $k');
      }
    }
  });

  test('every condition has suitable recipes and sources', () {
    final c = Content.instance;
    for (final cond in c.conditions) {
      expect(c.recipes.where((r) => c.fits(r, cond)).length, greaterThanOrEqualTo(10), reason: cond.id);
      expect(cond.sources, isNotEmpty);
      expect(cond.tipsEn.length, cond.tipsAr.length);
    }
  });

  test('liver is flagged for pregnancy and gout, bulgur for coeliac', () {
    final c = Content.instance;
    final liver = c.recipe('liver_onions')!;
    expect(c.fits(liver, c.condition('pregnancy')!), isFalse);
    expect(c.fits(liver, c.condition('gout')!), isFalse);
    expect(c.fits(liver, c.condition('anemia')!), isTrue);
    expect(c.fits(c.recipe('tabbouleh')!, c.condition('celiac')!), isFalse);
    expect(c.fits(c.recipe('chia_pudding')!, c.condition('lactose')!), isTrue);
  });

  test('overnight oats nutrition is close to hand calculation', () {
    final n = Content.instance.perServing(Content.instance.recipe('overnight_oats')!);
    // 40 g oats (27.2 g carbs) + 150 ml milk (7.5) + 50 g yoghurt (2) + chia (4.2) + 70 g blueberries (10.2) + cinnamon (0.8)
    expect(n['carb']!, closeTo(51.9, 0.5));
  });

  test('every recipe has a photo with a credit and a video link', () {
    final credits = jsonDecode(File('assets/photos/credits.json').readAsStringSync()) as Map<String, dynamic>;
    for (final r in Content.instance.recipes) {
      expect(File(r.photo).existsSync(), isTrue, reason: r.id);
      expect(credits[r.id]?['licence'], isNotNull, reason: r.id);
      expect(r.video, matches(RegExp(r'^[\w-]{11}$')), reason: r.id);
    }
  });

  test('auto plan fills a week with suitable recipes and builds a shopping list', () async {
    await Profile.setConditions(['diabetes', 'bp']);
    final plan = autoPlan({}, rnd: Random(1));
    expect(plan.length, 21);
    final c = Content.instance;
    for (final id in plan.values) {
      expect(c.misfits(c.recipe(id)!, ['diabetes', 'bp']), isEmpty);
    }
    final totals = shoppingTotals(plan, 2);
    expect(totals, isNotEmpty);
    expect(autoPlan({}, days: 1).length, 3);
  });
}
