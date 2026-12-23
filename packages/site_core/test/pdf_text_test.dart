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
  test('Arabic lines keep numbers and brackets in place and break at spaces', () {
    double width(String s) => s.length.toDouble();
    // Shown right to left, so the last words of the sentence are on the left.
    expect(pdfWrap('الطبقات: 2', 99, width).single, startsWith('2 :'));
    final paint = pdfWrap('مواد (30 لتر)', 99, width).single;
    expect(paint, startsWith('('));
    expect(paint, contains('30)'));
    final lines = pdfWrap('واحد اثنان ثلاثة', 11, width);
    expect(lines.length, 2);
    expect(lines.every((l) => l.length <= 11), isTrue);
  });
  test('an English line in Arabic text and the reverse both keep their side', () {
    double width(String s) => s.length.toDouble();
    expect(pdfWrap('Paint / دهان: 5 L', 99, width).single, startsWith('Paint / '));
  });
  test('square and cube signs and a bracketed grade stay as written', () {
    double width(String s) => s.length.toDouble();
    expect(pdfWrap('الحجم: 7.50 م³', 99, width).single, startsWith('³'));
    expect(pdfWrap('الخلطة: \u200EC20 (1:1.5:3)\u200E', 99, width).single, startsWith('C20 (1:1.5:3) :'));
  });
  test('an Arabic value after an Arabic label reads right to left', () {
    final line = pdfLine('Checklist: Ladders / قائمة فحص: السلالم');
    expect(line.indexOf(':', 12), greaterThan(line.indexOf('/')));
    expect(pdfLine('قائمة: سلم'), endsWith(pdfLine('قائمة')));
  });
}
