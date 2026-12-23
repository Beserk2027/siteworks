import 'dart:io';


import 'package:flutter_test/flutter_test.dart';
import 'package:sitequote/model.dart';
import 'package:sitequote/pdf.dart';

import '../../../packages/site_core/test/support/languages.dart';

void main() {
  setUpAll(() => useLanguage('en'));
  test('builds a PDF', () async {
    final d = QuoteDoc(id: 'x', kind: DocKind.quote, number: 'Q-2026-0001', date: DateTime(2026, 12, 19),
        client: 'Al Noor Trading', project: 'Villa 12 fit-out', vatPct: 5,
        items: [LineItem(desc: 'Emulsion paint, 2 coats', unit: 'm²', qty: 120, rate: 2.5), LineItem(desc: 'Tile skirting', unit: 'm', qty: 30, rate: 4)]);
    final c = Company(name: 'Sample Contracting Co.', phone: '+000 0000 0000', currency: 'KWD', terms: 'Payment 50% advance.');
    final bytes = await buildPdf(d, c, watermark: true);
    expect(bytes.length, greaterThan(1000));
    File('/tmp/sample_quote.pdf').writeAsBytesSync(bytes);
  });
}
