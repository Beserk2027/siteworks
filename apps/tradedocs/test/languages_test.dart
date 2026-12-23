import 'package:site_core/site_core.dart';
import 'package:tradedocs/docs.dart';
import 'package:tradedocs/home.dart';
import 'package:tradedocs/main.dart';

import '../../../packages/site_core/test/support/languages.dart';

void main() {
  TradeDoc doc(DocType type) => TradeDoc(id: type.name, type: type, number: 'PI-1', date: DateTime(2026, 12, 19), f: {'currency': 'IDR', 'buyer': 'Coral Bay Hardware'},
      lines: [Line(desc: 'Rebar 12 mm', hs: '7214', qty: 20, unit: 't', price: 9500000.5, packages: 10, netKg: 20000, grossKg: 20100)]);
  final seller = {'name': 'Sample Trading Co.', 'address': 'Street 1, City', 'bank': 'IBAN XX00 0000'};
  testEveryLanguage(config, const HomePage(), prepare: () async {
    await const JsonStore('td_docs').save([for (final type in DocType.values) doc(type).toJson()]);
    await const JsonStore('td_seller').saveObject(seller);
  });
  for (final type in DocType.values) {
    testPdfInEveryLanguage(type.name, () => buildDocPdf(doc(type), seller));
  }
}
