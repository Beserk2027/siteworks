import 'package:flutter_test/flutter_test.dart';
import 'package:sitesafe/content.dart';

void main() {
  test('content is complete in both languages', () {
    for (final c in checklists) {
      expect(c.items.length, greaterThanOrEqualTo(6));
      for (final i in c.items) {
        expect(i.$1.isNotEmpty && i.$2.isNotEmpty, isTrue);
      }
    }
    expect(talks.length, greaterThanOrEqualTo(12));
  });
  test('talk rotates daily', () {
    expect(identical(talkFor(DateTime(2026, 1, 1)), talkFor(DateTime(2026, 1, 2))), isFalse);
  });
}
