import 'package:flutter_test/flutter_test.dart';
import 'package:sitequote/model.dart';
import 'package:sitequote/templates.dart';

import '../../../packages/site_core/test/support/languages.dart';

void main() {
  test('totals with discount and VAT', () {
    final d = QuoteDoc(id: 'x', kind: DocKind.quote, number: 'Q-1', date: DateTime(2026),
        items: [LineItem(qty: 10, rate: 20), LineItem(qty: 2, rate: 50)], discountPct: 10, vatPct: 5);
    expect(d.subtotal, 300);
    expect(d.discount, 30);
    expect(d.vat, closeTo(13.5, 1e-9));
    expect(d.total, closeTo(283.5, 1e-9));
  });
  test('json round trip', () {
    final d = QuoteDoc(id: 'x', kind: DocKind.invoice, number: 'INV-1', date: DateTime(2026, 3, 4),
        client: 'ACME', items: [LineItem(desc: 'Paint', unit: 'm²', qty: 3, rate: 4)]);
    final e = QuoteDoc.fromJson(d.toJson());
    expect(e.kind, DocKind.invoice);
    expect(e.items.single.desc, 'Paint');
    expect(e.total, 12);
  });
  test('every quick estimate builds items', () async {
    await useLanguage('ar');
    for (final b in builders) {
      final v = {for (final i in b.inputs) i.$1: i.$4};
      expect(b.build(v), isNotEmpty, reason: b.en);
      for (final i in b.build(v)) {
        expect('${i.desc} ${i.unit}', isNot(matches(RegExp('[A-Za-z]'))));
      }
    }
  });
  test('library rates are applied by description', () {
    final items = applyLibraryRates([LineItem(desc: 'Screed / levelling')], [LibItem('screed / levelling', 'm²', 12)]);
    expect(items.single.rate, 12);
  });
}
