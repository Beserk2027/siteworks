import 'package:material_ui/material_ui.dart';

/// [fontsLoaded] counts the fonts a browser has fetched so far, see [SiteApp].
ThemeData buildTheme(int seed, Brightness brightness, {int fontsLoaded = 0}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: Color(seed),
    brightness: brightness,
  );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: 'packages/site_core/NotoSans',
    fontFamilyFallback: [
      'packages/site_core/NotoSansArabic',
      'packages/site_core/NotoSansDevanagari',
      'packages/site_core/NotoSansBengali',
      // No such font: a changed style makes every text measure itself again.
      if (fontsLoaded > 0) 'loaded$fontsLoaded',
    ],
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      isDense: true,
    ),
    cardTheme: const CardThemeData(margin: EdgeInsets.symmetric(vertical: 6)),
  );
}
