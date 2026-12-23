import 'package:sitequote/home.dart';
import 'package:sitequote/main.dart';
import 'package:sitequote/model.dart';
import 'package:sitequote/pdf.dart';

import '../../../packages/site_core/test/support/languages.dart';

void main() {
  final quote = QuoteDoc(
    id: 'x', kind: DocKind.quote, number: 'Q-2026-0001', currency: 'IDR', date: DateTime(2026, 12, 19), client: 'Al Noor Trading',
    project: 'Villa 12', vatPct: 5, discountPct: 10, notes: 'Work in normal hours.',
    items: [LineItem(desc: 'Emulsion paint, 2 coats', unit: 'm²', qty: 120, rate: 1250000.5)],
  );
  final company = Company(name: 'Sample Contracting Co.', phone: '+000 0000 0000', terms: 'Payment 50% advance.');
  testEveryLanguage(config, const HomePage(), prepare: () async {
    await Repo.saveCompany(company);
    await Repo.saveDoc(quote);
    await Repo.saveLibrary([LibItem('Screed', 'm²', 12, 'KWD')]);
  });
  testPdfInEveryLanguage('quote', () => buildPdf(quote, company, watermark: true));
}
