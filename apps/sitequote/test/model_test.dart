import 'package:flutter_test/flutter_test.dart';
import 'package:site_core/site_core.dart';
import 'package:sitequote/model.dart';
import 'package:sitequote/templates.dart';

import '../../../packages/site_core/test/support/languages.dart';

void main() {
  test('totals with discount and VAT', () {
    final d = QuoteDoc(id: 'x', kind: DocKind.quote, number: 'Q-1', date: DateTime(2026), currency: 'USD',
        items: [LineItem(qty: 10, rate: 20), LineItem(qty: 2, rate: 50)], discountPct: 10, vatPct: 5);
    expect(d.subtotal, 300);
    expect(d.discount, 30);
    expect(d.vat, closeTo(13.5, 1e-9));
    expect(d.total, closeTo(283.5, 1e-9));
  });
  test('json round trip', () async {
    await useLanguage('en');
    final d = QuoteDoc(id: 'x', kind: DocKind.invoice, number: 'INV-1', date: DateTime(2026, 3, 4), currency: 'OMR',
        client: 'ACME', items: [LineItem(desc: 'Paint', unit: 'm²', qty: 3, rate: 4)]);
    final e = QuoteDoc.fromJson(d.toJson());
    expect(e.kind, DocKind.invoice);
    expect(e.currency, 'OMR');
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
    final items = applyLibraryRates([LineItem(desc: 'Screed / levelling')], [LibItem('screed / levelling', 'm²', 12, 'USD')], 'USD');
    expect(items.single.rate, 12);
    expect(applyLibraryRates([LineItem(desc: 'Screed / levelling')], [LibItem('screed / levelling', 'm²', 12, 'USD')], 'KWD').single.rate, 0);
  });
  test('printed amounts add up in a currency without decimals', () {
    final d = QuoteDoc(id: 'x', kind: DocKind.quote, number: 'Q-1', date: DateTime(2026), currency: 'JPY',
        items: [for (var i = 0; i < 3; i++) LineItem(qty: 1, rate: 100.4)], vatPct: 10);
    expect([d.subtotal, d.vat, d.total], [300, 30, 330]);
  });
  test('documents of an older version keep their currency', () async {
    await useLanguage('en');
    await const JsonStore('sq_company').saveObject({'n': 'ACME', 'c': 'KWD', 'v': 5});
    await const JsonStore('sq_docs').save([{'id': 'a', 'k': 'quote', 'dt': '2026-01-01', 'i': [{'q': 1, 'r': 2.125}]}]);
    await const JsonStore('sq_library').save([{'d': 'Screed', 'u': 'm²', 'r': 12}]);
    await Repo.migrate();
    expect(Settings.instance.currency, 'KWD');
    Settings.instance.currency = 'EUR';
    await Repo.saveCompany(Repo.company()..name = 'New name');
    await Repo.migrate();
    expect(Settings.instance.currency, 'EUR');
    expect(Repo.docs().single.currency, 'KWD');
    expect(Repo.docs().single.total, 2.125);
    expect(Repo.library().single.currency, 'KWD');
    expect(Repo.company().vatPct, 5);
  });
}
