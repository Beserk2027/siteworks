import 'package:material_ui/material_ui.dart';

ThemeData buildTheme(int seed, Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: Color(seed),
    brightness: brightness,
  );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: 'packages/site_core/NotoSans',
    fontFamilyFallback: const ['packages/site_core/NotoSansArabic'],
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      isDense: true,
    ),
    cardTheme: const CardThemeData(margin: EdgeInsets.symmetric(vertical: 6)),
  );
}
