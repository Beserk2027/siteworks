import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:site_core/site_core.dart';

import 'support/languages.dart';

const _config = AppConfig(appId: 'x', appName: 'Test', appNameAr: 'تجربة', seedColor: 0xFF1E5AA8, showCurrency: true);

void main() {
  setUpAll(loadAppFonts);

  test('decimals follow the currency', () {
    expect(moneyText(1250.5, 'KWD'), 'KWD 1,250.500');
    expect(moneyText(1250.5, 'USD'), 'USD 1,250.50');
    expect(moneyText(1250.5, 'JPY'), 'JPY 1,251');
    expect(moneyText(-0.001, 'USD'), 'USD 0.00');
    expect(moneyText(12, 'KD'), 'KD 12.00');
    expect(moneyText(12, ''), '12.00');
    expect(roundMoney(1.005, 'USD'), 1.01);
    expect(roundMoney(-1.005, 'USD'), -1.01);
  });

  test('unit prices keep more decimals', () {
    expect(formatMoney(0.125, 'USD', rate: true), '0.125');
    expect(formatMoney(12.5, 'JPY', rate: true), '12.5');
    expect(formatMoney(12, 'KWD', rate: true), '12.000');
    expect(editNumber(2.125), '2.125');
    expect(editNumber(1500), '1500');
  });

  test('every currency has a name in every language', () {
    final names = jsonDecode(File('assets/currencies.json').readAsStringSync()) as Map;
    for (final (lang, _, _) in appLanguages) {
      expect((names[lang] as Map).keys.toSet(), currencyDecimals.keys.toSet(), reason: lang);
    }
  });

  test('a choice in one app does not change another', () async {
    await useLanguage('en');
    final s = Settings.instance;
    s.appId = 'a';
    s.currency = 'KWD';
    s.appId = 'b';
    expect(s.chosenCurrency, isNull);
  });

  for (final (lang, _, name) in appLanguages) {
    testWidgets('the list of currencies works in $name', (t) async {
      await t.runAsync(() => useLanguage(lang));
      t.view.physicalSize = const Size(360, 720);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(SiteApp(
        config: _config,
        home: (_) => Scaffold(
          body: Column(children: [
            Builder(builder: (c) => Text('now ${appCurrency(c)}')),
            CurrencyField(value: Settings.instance.currency, onChanged: (v) => Settings.instance.currency = v),
          ]),
        ),
      ));
      Future<void> choose(String search, Key key) async {
        await t.tap(find.byType(CurrencyField));
        await t.pumpAndSettle();
        await t.enterText(find.byType(TextField), search);
        await t.pumpAndSettle();
        await t.tap(find.byKey(key));
        await t.pumpAndSettle();
      }

      await choose('kuwaiti', const ValueKey('currency-KWD'));
      expect(find.text('now KWD'), findsOneWidget);
      await choose(currencyName('JPY')!, const ValueKey('currency-JPY'));
      expect(find.text('now JPY'), findsOneWidget);
      await choose('₿', const ValueKey('currency-own'));
      expect(find.text('now ₿'), findsOneWidget);
    });
  }
}
