import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:site_core/site_core.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('every app has written steps in English and Arabic', () async {
    final apps = Directory('../../apps').listSync().whereType<Directory>().map((d) => d.uri.pathSegments.where((s) => s.isNotEmpty).last);
    expect(apps, isNotEmpty);
    for (final a in apps) {
      final steps = await HowToPage.steps(a);
      expect(steps.length, greaterThanOrEqualTo(3), reason: a);
      for (final (en, ar) in steps) {
        expect(en, isNotEmpty);
        expect(ar, matches(RegExp(r'[\u0600-\u06FF]')), reason: '$a: $en');
      }
    }
  });
}
