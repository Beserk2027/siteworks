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
}
