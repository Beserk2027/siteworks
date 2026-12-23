import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:site_core/site_core.dart';

enum DocType {
  proforma('PROFORMA INVOICE', 'فاتورة مبدئية', 'PI'),
  commercial('COMMERCIAL INVOICE', 'فاتورة تجارية', 'CI'),
  packing('PACKING LIST', 'قائمة التعبئة', 'PL'),
  quotation('QUOTATION', 'عرض سعر', 'QT');

  const DocType(this.en, this.ar, this.prefix);
  final String en, ar, prefix;
}

class Line {
  Line({this.desc = '', this.hs = '', this.qty = 1, this.unit = 'pcs', this.price = 0, this.netKg = 0, this.grossKg = 0, this.packages = 0});
  String desc, hs, unit;
  double qty, price, netKg, grossKg;
  int packages;
  double get amount => qty * price;
  Map<String, dynamic> toJson() => {'d': desc, 'h': hs, 'q': qty, 'u': unit, 'p': price, 'n': netKg, 'g': grossKg, 'k': packages};
  static Line fromJson(Map<String, dynamic> j) => Line(
        desc: j['d'] as String? ?? '', hs: j['h'] as String? ?? '', qty: (j['q'] as num?)?.toDouble() ?? 0, unit: j['u'] as String? ?? '',
        price: (j['p'] as num?)?.toDouble() ?? 0, netKg: (j['n'] as num?)?.toDouble() ?? 0, grossKg: (j['g'] as num?)?.toDouble() ?? 0,
        packages: (j['k'] as num?)?.toInt() ?? 0);
}

/// Text fields of a trade document, in display order.
const docFields = ['buyer', 'consignee', 'incoterm', 'port_loading', 'port_discharge', 'origin', 'payment', 'currency', 'marks', 'notes'];

class TradeDoc {
  TradeDoc({required this.id, required this.type, required this.number, required this.date, Map<String, String>? f, List<Line>? lines})
      : f = f ?? {'currency': Settings.instance.currency, 'incoterm': 'FOB'},
        lines = lines ?? [];
  final String id;
  DocType type;
  String number;
  DateTime date;
  Map<String, String> f;
  List<Line> lines;

  /// Kept with the document. Empty in a few old ones, where it was left out.
  String get currency => f['currency'] ?? '';

  /// Amounts are rounded to the currency, so the printed ones add up.
  double amountOf(Line l) => roundMoney(l.amount, currency);
  double get total => lines.fold(0, (a, l) => a + amountOf(l));
  double get net => lines.fold(0, (a, l) => a + l.netKg);
  double get gross => lines.fold(0, (a, l) => a + l.grossKg);
  int get packages => lines.fold(0, (a, l) => a + l.packages);

  Map<String, dynamic> toJson() => {'id': id, 't': type.name, 'n': number, 'd': date.toIso8601String(), 'f': f, 'l': lines.map((e) => e.toJson()).toList()};
  static TradeDoc fromJson(Map<String, dynamic> j) => TradeDoc(
        id: j['id'] as String,
        type: DocType.values.firstWhere((t) => t.name == j['t'], orElse: () => DocType.proforma),
        number: j['n'] as String? ?? '',
        date: DateTime.tryParse(j['d'] as String? ?? '') ?? DateTime.now(),
        f: ((j['f'] as Map?) ?? {}).map((k, v) => MapEntry(k as String, v as String)),
        lines: ((j['l'] as List?) ?? []).map((e) => Line.fromJson(e as Map<String, dynamic>)).toList(),
      );

  /// A copy as another document type (for example proforma to packing list).
  TradeDoc copyAs(DocType t, String newId, String newNumber) =>
      TradeDoc.fromJson({...toJson(), 'id': newId, 't': t.name, 'n': newNumber, 'd': DateTime.now().toIso8601String()});
}

const fieldLabels = {
  'buyer': ('Buyer', 'المشتري'), 'consignee': ('Consignee / notify', 'المرسل إليه'), 'incoterm': ('Incoterm and place', 'شرط التسليم والمكان'),
  'port_loading': ('Port of loading', 'ميناء الشحن'), 'port_discharge': ('Port of discharge', 'ميناء الوصول'), 'origin': ('Country of origin', 'بلد المنشأ'),
  'payment': ('Payment terms', 'شروط الدفع'), 'currency': ('Currency', 'العملة'), 'marks': ('Marks and numbers', 'العلامات والأرقام'), 'notes': ('Notes', 'ملاحظات'),
};

Future<Uint8List> buildDocPdf(TradeDoc d, Map<String, String> seller) async {
  final theme = await PdfFonts.theme();
  final n = NumberFormat('#,##0.##');
  final cur = d.currency;
  final packing = d.type == DocType.packing;
  pw.Widget box(String en, String ar, String v) => pw.Container(
        padding: const pw.EdgeInsets.all(4),
        decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400, width: 0.5)),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pdfText(pdfPair(en, ar), style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey700)),
          pdfText(v.isEmpty ? '-' : v, style: const pw.TextStyle(fontSize: 9)),
        ]),
      );
  final headers = packing
      ? [('#', '#'), ('Description', 'الوصف'), ('HS', 'HS'), ('Qty', 'الكمية'), ('Pkgs', 'الطرود'), ('Net kg', 'الصافي'), ('Gross kg', 'القائم')]
      : [('#', '#'), ('Description', 'الوصف'), ('HS', 'HS'), ('Qty', 'الكمية'), ('Unit price', 'سعر الوحدة'), ('Amount', 'المبلغ')];
  final rows = [
    for (var i = 0; i < d.lines.length; i++)
      packing
          ? ['${i + 1}', pdfText(d.lines[i].desc, style: const pw.TextStyle(fontSize: 8)), d.lines[i].hs, pdfText('${n.format(d.lines[i].qty)} ${d.lines[i].unit}', style: const pw.TextStyle(fontSize: 8)), '${d.lines[i].packages}', n.format(d.lines[i].netKg), n.format(d.lines[i].grossKg)]
          : ['${i + 1}', pdfText(d.lines[i].desc, style: const pw.TextStyle(fontSize: 8)), d.lines[i].hs, pdfText('${n.format(d.lines[i].qty)} ${d.lines[i].unit}', style: const pw.TextStyle(fontSize: 8)), formatMoney(d.lines[i].price, cur, rate: true), formatMoney(d.amountOf(d.lines[i]), cur)],
  ];
  return buildPdfBytes(() => pw.Document(theme: theme)..addPage(pw.MultiPage(
    margin: const pw.EdgeInsets.all(28),
    build: (_) => [
      pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Expanded(
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pdfText(seller['name'] ?? '', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pdfText(seller['address'] ?? '', style: const pw.TextStyle(fontSize: 9)),
            pdfText([seller['phone'], seller['email']].whereType<String>().where((s) => s.isNotEmpty).join('  ·  '), style: const pw.TextStyle(fontSize: 9)),
            if ((seller['tax'] ?? '').isNotEmpty) pdfText('${pdfPair('Tax no.', 'الرقم الضريبي')}: ${seller['tax']}', style: const pw.TextStyle(fontSize: 9)),
          ]),
        ),
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
          pdfText(pdfPair(d.type.en, d.type.ar, separator: '  ·  '), style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
          pdfText('${pdfPair('No.', 'الرقم')}: ${d.number}', style: const pw.TextStyle(fontSize: 9)),
          pdfText('${pdfPair('Date', 'التاريخ')}: ${DateFormat('dd/MM/yyyy').format(d.date)}', style: const pw.TextStyle(fontSize: 9)),
        ]),
      ]),
      pw.SizedBox(height: 10),
      ...() {
        final keys = docFields.where((k) => k != 'notes' && k != 'currency').toList();
        return [
          for (var i = 0; i < keys.length; i += 2)
            pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Expanded(child: box(fieldLabels[keys[i]]!.$1, fieldLabels[keys[i]]!.$2, d.f[keys[i]] ?? '')),
              pw.Expanded(child: i + 1 < keys.length ? box(fieldLabels[keys[i + 1]]!.$1, fieldLabels[keys[i + 1]]!.$2, d.f[keys[i + 1]] ?? '') : pw.SizedBox()),
            ]),
        ];
      }(),
      pw.SizedBox(height: 10),
      pw.TableHelper.fromTextArray(
        headers: [for (final (en, ar) in headers) pdfText(pdfPair(en, ar, separator: '\n'), style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold))],
        data: rows,
        cellStyle: const pw.TextStyle(fontSize: 8),
        headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
        cellAlignments: {for (var i = 3; i < headers.length; i++) i: pw.Alignment.centerRight},
      ),
      pw.SizedBox(height: 6),
      pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
          if (!packing) pdfText('${pdfPair('Total', 'الإجمالي')}: ${moneyText(d.total, cur)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pdfText('${pdfPair('Packages', 'الطرود')}: ${d.packages}   ${pdfPair('Net', 'الصافي')}: ${n.format(d.net)} kg   ${pdfPair('Gross', 'القائم')}: ${n.format(d.gross)} kg', style: const pw.TextStyle(fontSize: 9)),
        ]),
      ),
      if ((d.f['notes'] ?? '').isNotEmpty) ...[pw.SizedBox(height: 8), pdfText(d.f['notes']!, style: const pw.TextStyle(fontSize: 9))],
      if (!packing && (seller['bank'] ?? '').isNotEmpty) ...[pw.SizedBox(height: 8), box('Bank details', 'البيانات البنكية', seller['bank']!)],
      pw.SizedBox(height: 30),
      pdfText(pdfPair('We certify that the above particulars are true and correct.', 'نقر بأن البيانات أعلاه صحيحة.', separator: '  ·  '), style: const pw.TextStyle(fontSize: 8)),
      pw.SizedBox(height: 24),
      pw.SizedBox(width: 180, child: pw.Divider()),
      pdfText(pdfPair('Authorised signature', 'التوقيع المعتمد'), style: const pw.TextStyle(fontSize: 8)),
    ],
  )));
}
