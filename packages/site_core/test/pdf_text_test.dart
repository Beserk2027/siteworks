import 'package:flutter_test/flutter_test.dart';
import 'package:site_core/site_core.dart';

void main() {
  test('Arabic in an English line is joined and in display order', () {
    // "Price / سعر": seen initial, ain medial, reh final, shown right to left.
    expect(pdfLine('Price / سعر'), 'Price / \uFEAE\uFECC\uFEB3');
    expect(pdfLine('No. / الرقم: Q-1'), startsWith('No. / '));
    expect(pdfLine('No. / الرقم: Q-1'), endsWith(': Q-1'));
  });
  test('a number after an Arabic label stays on its right', () {
    expect(pdfLine('Date / التاريخ: 22/12/2026'), endsWith(': 22/12/2026'));
    expect(pdfLine('Progress / نسبة الإنجاز: 42%'), endsWith(': 42%'));
  });
  test('each line of a two-line heading is handled on its own', () {
    expect(pdfLine('Rate\nسعر'), 'Rate\n\uFEAE\uFECC\uFEB3');
  });
  test('English is left alone', () => expect(pdfLine('Rate (AED) 5%'), 'Rate (AED) 5%'));
}
