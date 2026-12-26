import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:site_core/site_core.dart';

AppConfig config({required bool play}) => AppConfig(
      appId: 'test',
      appName: 'Test',
      appNameAr: 'Test',
      seedColor: 0xFF1565C0,
      proProductId: 'test_pro',
      buyUrl: 'https://payhip.com/b/x',
      usePlayBilling: play,
    );

Future<void> openSheet(WidgetTester t, AppConfig c) async {
  SharedPreferences.setMockInitialValues({});
  await Settings.load();
  await t.pumpWidget(MaterialApp(
    home: Builder(builder: (ctx) => TextButton(onPressed: () => showUnlockSheet(ctx, c), child: const Text('open'))),
  ));
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
}

void main() {
  test('normal builds do not use Play billing', () => expect(playBuild, isFalse));

  testWidgets('normal build sells with a licence key', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await openSheet(t, config(play: false));
    expect(find.byType(TextField), findsOneWidget);
    expect(t.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNotNull);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('Play build shows no licence key and no dead buy button', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await openSheet(t, config(play: true));
    expect(find.byType(TextField), findsNothing);
    expect(find.text(tr('activate')), findsNothing);
    expect(t.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('Play build hides an offer that Play does not have', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    SharedPreferences.setMockInitialValues({});
    await Settings.load();
    await t.pumpWidget(MaterialApp(home: SettingsPage(config: config(play: true))));
    await t.pumpAndSettle();
    expect(find.text(tr('full_version')), findsNothing);
    expect(find.text(tr('restore')), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });
}
