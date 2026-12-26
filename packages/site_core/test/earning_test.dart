import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:site_core/site_core.dart';

const paid = AppConfig(appId: 'sitequote', appName: 'Test', appNameAr: 'Test', seedColor: 0xFF1565C0, proProductId: 'x', buyUrl: 'https://payhip.com/b/x');

Future<void> start([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues({'lang': 'en', ...values});
  await Settings.load();
}

void offersFrom(Map<String, dynamic> data) => Offers.remote = RemoteConfig(null, data);

void main() {
  setUp(() => offersFrom({}));
  tearDown(() => Rewarded.debugReady = false);

  test('offers: own apps, never the app itself', () async {
    await start();
    expect(Offers.forApp('sitequote', play: false).map((o) => o.id), ['crewclock', 'punchpro', 'sitebook', 'siteask']);
    expect(Offers.forApp('globeline', play: false).map((o) => o.id), ['siteask', 'healthkitchen']);
  });

  test('Google Play builds link only to Google Play and allowed partners', () async {
    await start();
    expect(Offers.forApp('buildcalc', play: true), isEmpty);
    offersFrom({
      'partners': [
        {'title_en': 'A', 'url': 'https://a.example', 'apps': ['buildcalc'], 'play': true},
        {'title_en': 'B', 'url': 'https://b.example', 'apps': ['buildcalc']},
        {'title_en': 'C', 'url': '', 'apps': ['buildcalc'], 'play': true},
      ],
      'play_links': {'sitequote': 'https://play.google.com/store/apps/details?id=x', 'crewclock': 'https://payhip.com/b/x'},
    });
    expect(Offers.forApp('buildcalc', play: true).map((o) => o.url),
        ['https://a.example', 'https://play.google.com/store/apps/details?id=x']);
    expect(Offers.forApp('buildcalc', play: false).where((o) => o.partner).map((o) => o.en), ['A', 'B']);
  });

  testWidgets('the offer shows to free users, closes for a week and is gone after buying', (t) async {
    await start();
    final partner = {'title_en': 'Partner', 'text_en': 'Text', 'url': 'https://a.example', 'apps': ['sitequote']};
    offersFrom({'partners': [partner]});
    const app = MaterialApp(home: SiteScaffold(config: paid, body: SizedBox()));
    await t.pumpWidget(app);
    expect(find.text('Partner'), findsOneWidget);
    expect(find.text('Sponsored · Text'), findsOneWidget);
    Settings.instance.proUnlocked = true;
    await t.pump();
    expect(find.text('Partner'), findsNothing);
    Settings.instance.proUnlocked = false;
    await t.pump();
    await t.tap(find.descendant(of: find.byType(OfferCard), matching: find.byIcon(Icons.close)));
    await t.pumpAndSettle();
    expect(find.text('Partner'), findsNothing);
    expect(Offers.hidden, isTrue);
  });

  testWidgets('the ad is offered at a free limit only when one is loaded and some are left', (t) async {
    await start();
    const bonus = AdBonus('t', max: 1);
    await t.pumpWidget(MaterialApp(
      home: Builder(builder: (c) => TextButton(onPressed: () => requirePro(c, paid, bonus: bonus), child: const Text('open'))),
    ));
    final offer = find.text('Watch a short ad and continue for free');
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(offer, findsNothing);
    Rewarded.debugReady = true;
    await t.pump();
    expect(offer, findsOneWidget);
    await t.tapAt(const Offset(10, 10));
    await t.pumpAndSettle();
    await bonus.add();
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(offer, findsNothing);
  });

  test('watching an ad raises the monthly limit', () async {
    await start();
    const q = MonthlyQuota('docs', 1, bonus: AdBonus('docs', max: 2, monthly: true));
    await q.use();
    expect(q.available, isFalse);
    await q.bonus!.add();
    expect(q.available, isTrue);
    await q.use();
    expect(q.available, isFalse);
  });

  // A real unit with the test App ID, or the other way round, earns nothing.
  test('every app has its own AdMob codes, or none', () {
    final units = <String>{};
    for (final dir in Directory('../../apps').listSync().whereType<Directory>()) {
      final main = File('${dir.path}/lib/main.dart').readAsStringSync();
      final manifest = File('${dir.path}/android/app/src/main/AndroidManifest.xml').readAsStringSync();
      final own = RegExp(r'ca-app-pub-\d+/\d+').allMatches(main).map((m) => m[0]!).toList();
      expect(main, isNot(contains('3940256099942544')), reason: dir.path);
      expect(manifest.contains('ca-app-pub-1635442727740491~'), own.isNotEmpty, reason: dir.path);
      for (final u in own) {
        expect(units.add(u), isTrue, reason: 'used twice: $u');
      }
    }
  });

  test('the offers file on the website is valid', () {
    final j = jsonDecode(File('../../site/config/offers.json').readAsStringSync()) as Map;
    for (final p in j['partners'] as List) {
      expect(p['apps'], isNotEmpty);
      expect('${p['url']}', anyOf(isEmpty, startsWith('https://')));
    }
  });
}
