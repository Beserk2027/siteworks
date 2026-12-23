import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:site_core/site_core.dart';

const config = AppConfig(appId: 'buildcalc', appName: 'Test', appNameAr: 'اختبار', seedColor: 0xFF336699);

void main() {
  for (final width in [360.0, 1366.0]) {
    testWidgets('the video box shows on the first screen until it is closed ($width)', (t) async {
      SharedPreferences.setMockInitialValues({'lang': 'en'});
      await Settings.load();
      t.view.physicalSize = Size(width, 720);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final app = MaterialApp(home: SiteScaffold(config: config, body: ListView(children: const [Text('content')])));
      await t.pumpWidget(app);
      expect(find.text('Watch how this app works'), findsOneWidget);
      expect(find.text('content'), findsOneWidget);
      await t.tap(find.byIcon(Icons.close));
      await t.pumpAndSettle();
      expect(find.text('Watch how this app works'), findsNothing);
      expect(find.byIcon(Icons.play_circle_outline), findsOneWidget); // still reachable
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(app);
      expect(find.text('Watch how this app works'), findsNothing); // remembered
    });
  }
}
