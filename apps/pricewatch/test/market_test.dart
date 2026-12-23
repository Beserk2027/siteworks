import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pricewatch/home.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:site_core/site_core.dart';

void main() {
  testWidgets('prices show as soon as they arrive, without changing tab', (t) async {
    SharedPreferences.setMockInitialValues({'lang': 'en'});
    await Settings.load();
    var feed = <String, dynamic>{'series': <String, dynamic>{}, 'source': ''};
    late StateSetter update;
    await t.pumpWidget(MaterialApp(
      home: Scaffold(body: StatefulBuilder(builder: (_, set) {
        update = set;
        return MarketView(feed: feed);
      })),
    ));
    expect(find.text('Copper'), findsNothing);
    update(() => feed = {
          'series': {
            'copper': {'en': 'Copper', 'ar': 'النحاس', 'unit': 'USD/t', 'points': [['2026-10', 9000], ['2026-11', 9100]]},
          },
          'source': 'World Bank',
        });
    await t.pump();
    expect(find.text('Copper'), findsOneWidget);
  });

  testWidgets('market prices are also shown in the chosen currency', (t) async {
    SharedPreferences.setMockInitialValues({
      'lang': 'en',
      'fx_cache': '{"result":"success","rates":{"USD":1,"KWD":0.3,"IDR":16000}}',
    });
    await Settings.load();
    Settings.instance.currency = 'KWD';
    await t.pumpWidget(MaterialApp(
      home: Scaffold(body: MarketView(feed: const {
        'series': {
          'copper': {'en': 'Copper', 'ar': 'النحاس', 'unit': 'USD/t', 'points': [['2026-11', 9000]]},
          'crude': {'en': 'Crude oil', 'ar': 'النفط الخام', 'unit': 'USD/bbl', 'points': [['2026-11', 90]]},
        },
        'source': 'World Bank',
      })),
    ));
    expect(find.text('≈ KWD 2,700/t'), findsOneWidget);
    expect(find.text('≈ KWD 27.000/bbl'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 30));
  });
}
