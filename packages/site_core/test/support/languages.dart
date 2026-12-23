import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences/shared_preferences.dart';
import 'package:site_core/site_core.dart';

/// Starts a test in [lang], with its texts loaded.
Future<void> useLanguage(String lang) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({'lang': lang});
  await Settings.load();
}

/// Tests draw every letter as a square unless the real fonts are loaded, and
/// then nothing can be said about what fits on a phone.
Future<void> loadAppFonts() async {
  for (final script in ['', 'Arabic', 'Devanagari', 'Bengali']) {
    final loader = FontLoader('packages/site_core/NotoSans$script');
    for (final weight in ['Regular', 'Bold']) {
      loader.addFont(rootBundle.load('packages/site_core/assets/fonts/NotoSans$script-$weight.ttf'));
    }
    await loader.load();
  }
}

/// Builds a PDF in every language. [name] is the file it is kept under when
/// the environment names a folder for them in PDF_SAMPLES.
void testPdfInEveryLanguage(String name, Future<List<int>> Function() build) {
  setUpAll(loadAppFonts);
  for (final (lang, _, english) in appLanguages) {
    testWidgets('$name PDF in $english', (t) async {
      await t.runAsync(() async {
        await useLanguage(lang);
        final bytes = await build();
        expect(bytes.length, greaterThan(1000));
        final folder = Platform.environment['PDF_SAMPLES'];
        if (folder != null) File('$folder/$name-$lang.pdf').writeAsBytesSync(bytes);
      });
    });
  }
}

/// Opens an app on a 360 px wide phone in every language, and there every tab
/// and the pages behind the first items of each. Fails when something does
/// not fit.
///
/// [prepare] fills the app with something to show.
void testEveryLanguage(AppConfig config, Widget home, {Future<void> Function()? prepare}) {
  setUpAll(loadAppFonts);
  for (final (lang, _, name) in appLanguages) {
    testWidgets('every page fits a small phone in $name', (t) async {
      await t.runAsync(() async {
        await useLanguage(lang);
        await prepare?.call();
      });
      t.view.physicalSize = const Size(360, 720);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);

      final problems = <String>{};
      final latin = <String>{};
      var where = 'home';
      final before = FlutterError.onError;
      FlutterError.onError = (d) {
        final text = d.exceptionAsString();
        // Links, files and shops do not open in a test.
        if (text.contains('overflowed') || text.contains('Null check') || text.contains('RangeError')) {
          problems.add('$where: ${text.split('\n').first} ${_owner(d)}');
        }
      };
      Future<void> settle() async {
        for (var i = 0; i < 6; i++) {
          await t.pump(const Duration(milliseconds: 120));
        }
        for (final text in t.widgetList<Text>(find.byType(Text))) {
          final s = text.data ?? '';
          if (RegExp('[A-Za-z]{3}').hasMatch(s) && !RegExp('[^\u0000-\u024F\u2000-\u2BFF]').hasMatch(s)) latin.add(s);
        }
      }

      final navigator = find.byType(Navigator);
      Future<void> back() async {
        for (var i = 0; i < 4 && t.state<NavigatorState>(navigator.first).canPop(); i++) {
          t.state<NavigatorState>(navigator.first).pop();
          await settle();
        }
      }

      await t.pumpWidget(SiteApp(config: config, home: (_) => home));
      await settle();
      final tabs = find.byWidgetPredicate((w) => w is NavigationDestination || w is Tab);
      final tabCount = t.widgetList(tabs).length;
      for (var tab = 0; tab < (tabCount == 0 ? 1 : tabCount); tab++) {
        if (tabCount > 0) {
          where = 'tab $tab';
          await t.tap(tabs.at(tab), warnIfMissed: false);
          await settle();
        }
        final items = find
            .byWidgetPredicate((w) =>
                w is FloatingActionButton ||
                w is IconButton && w.onPressed != null ||
                w is ListTile && w.onTap != null ||
                w is Card && w.child is InkWell)
            .hitTestable();
        final count = t.widgetList(items).length;
        for (var i = 0; i < count && i < 14; i++) {
          if (i >= t.widgetList(items).length) break;
          where = 'tab $tab, item $i';
          await t.tap(items.at(i), warnIfMissed: false);
          await settle();
          final list = find.byType(Scrollable).hitTestable();
          if (t.state<NavigatorState>(navigator.first).canPop() && t.widgetList(list).isNotEmpty) {
            for (var page = 0; page < 3; page++) {
              await t.drag(list.last, const Offset(0, -500), warnIfMissed: false);
              await settle();
            }
          }
          await back();
        }
      }
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 30));
      FlutterError.onError = before;
      if (Platform.environment['SHOW_LATIN'] == lang) debugPrint('LATIN ${config.appId} $lang: ${latin.join(' ¦ ')}');
      expect(problems, isEmpty);
    });
  }
}

/// The place in our own code that made the widget that does not fit.
String _owner(FlutterErrorDetails d) =>
    RegExp(r'(\w+:file://\S+/lib/\S+)').firstMatch(d.toString())?.group(1)?.split('/').skip(4).join('/') ?? '';
