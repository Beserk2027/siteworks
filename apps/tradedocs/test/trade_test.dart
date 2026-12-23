import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:site_core/site_core.dart';
import 'package:tradedocs/docs.dart';
import 'package:tradedocs/hs.dart';

import '../../../packages/site_core/test/support/languages.dart';

void main() {
  setUpAll(() => useLanguage('en'));
  test('HS search in English and Arabic', () {
    expect(searchHs('rebar').first.code, '7214');
    expect(searchHs('بلاط سيراميك').first.code, '6907');
    expect(searchHs('copper pipe').first.code, '7411');
  });
  test('landed cost', () {
    final r = landedCost(goods: 10000, freight: 1000, insurancePct: 1, dutyPct: 5, vatPct: 5, otherFees: 200, units: 100, marginPct: 10);
    expect(r.cif, closeTo(11110, 1e-6));
    expect(r.duty, closeTo(555.5, 1e-6));
    expect(r.vat, closeTo(583.275, 1e-6));
    expect(r.landed, closeTo(12448.775, 1e-6));
    expect(r.sellPrice, closeTo(136.936525, 1e-6));
  });
  test('amounts follow the currency of the document', () {
    final d = TradeDoc(id: 'a', type: DocType.proforma, number: 'PI-1', date: DateTime(2026), f: {'currency': 'JPY'},
        lines: [for (var i = 0; i < 3; i++) Line(qty: 1, price: 100.4)]);
    expect(d.total, 300);
    Settings.instance.currency = 'KWD';
    expect(TradeDoc.fromJson(d.toJson()).currency, 'JPY');
    expect(TradeDoc(id: 'b', type: DocType.proforma, number: 'PI-2', date: DateTime(2026)).currency, 'KWD');
  });
  test('copy proforma to packing list keeps lines', () async {
    final d = TradeDoc(id: 'a', type: DocType.proforma, number: 'PI-1', date: DateTime(2026), lines: [Line(desc: 'Rebar 12mm', hs: '7214', qty: 20, unit: 't', price: 600, netKg: 20000, grossKg: 20100, packages: 10)]);
    final p = d.copyAs(DocType.packing, 'b', 'PL-1');
    expect(p.type, DocType.packing);
    expect(p.lines.single.grossKg, 20100);
    expect((await buildDocPdf(p, {'name': 'Seller'})).length, greaterThan(1000));
    final bytes = await buildDocPdf(d, {'name': 'Sample Trading Co.', 'address': 'Street 1, City', 'bank': 'IBAN XX00 0000'});
    expect(bytes.length, greaterThan(1000));
    File('/tmp/sample_pi.pdf').writeAsBytesSync(bytes);
  });
}
