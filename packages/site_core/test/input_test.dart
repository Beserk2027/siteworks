import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:site_core/site_core.dart';

void main() {
  String type(TextInputFormatter f, String text) => f
      .formatEditUpdate(TextEditingValue.empty,
          TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length)))
      .text;

  test('Arabic and Persian digits become plain digits', () {
    expect(latinDigits('٠١٢٣٤٥٦٧٨٩'), '0123456789');
    expect(latinDigits('۰۱۲۳۴۵۶۷۸۹'), '0123456789');
    expect(type(const NumberInputFormatter(), '١٬٢٥٠٫٥'), '1250.5');
  });
  test('letters and signs are dropped unless allowed', () {
    expect(type(const NumberInputFormatter(), '-12a.5'), '12.5');
    expect(type(const NumberInputFormatter(signed: true), '-١٢'), '-12');
  });
  test('Arabic counted nouns', () {
    String c(int n) => arabicCount(n, one: 'مصدر واحد', two: 'مصدران', few: 'مصادر', many: 'مصدراً');
    expect([1, 2, 3, 10, 11, 100, 103].map(c),
        ['مصدر واحد', 'مصدران', '3 مصادر', '10 مصادر', '11 مصدراً', '100 مصدراً', '103 مصادر']);
  });
}
