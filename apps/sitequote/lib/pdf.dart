import 'dart:convert';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:site_core/site_core.dart';

import 'model.dart';

String money(double v) => NumberFormat('#,##0.00').format(v);

/// Builds a quotation or invoice PDF with labels in English and the chosen
/// language (Arabic when that is English).
Future<Uint8List> buildPdf(QuoteDoc d, Company c, {bool watermark = false}) async {
  final theme = await PdfFonts.theme();
  final isQuote = d.kind == DocKind.quote;
  final title = isQuote ? pdfPair('QUOTATION', 'عرض سعر', separator: '  ·  ') : pdfPair('INVOICE', 'فاتورة', separator: '  ·  ');
  final accent = PdfColor.fromInt(0xFF1E5AA8);
  pw.ImageProvider? logo;
  if (c.logoB64 != null) {
    try {
      logo = pw.MemoryImage(base64Decode(c.logoB64!));
    } catch (_) {}
  }
  pw.Widget label(String en, String ar) => pdfText(pdfPair(en, ar),
      style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700));
  pw.Widget cell(String t, {bool right = false, bool bold = false}) => pw.Padding(
        padding: const pw.EdgeInsets.all(4),
        child: pdfText(t,
            textAlign: right ? pw.TextAlign.right : pw.TextAlign.left,
            style: pw.TextStyle(fontSize: 9, fontWeight: bold ? pw.FontWeight.bold : null)),
      );
  pw.Widget totalRow(String en, String ar, double v, {bool bold = false, String after = ''}) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.end,
        children: [
          pw.SizedBox(width: 160, child: pdfText('${pdfPair(en, ar)}$after', style: pw.TextStyle(fontSize: 9, fontWeight: bold ? pw.FontWeight.bold : null))),
          pw.SizedBox(
              width: 90,
              child: pdfText('${c.currency} ${money(v)}',
                  textAlign: pw.TextAlign.right,
                  style: pw.TextStyle(fontSize: bold ? 11 : 9, fontWeight: bold ? pw.FontWeight.bold : null))),
        ],
      );

  return buildPdfBytes(() => pw.Document(theme: theme)..addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(32),
    footer: (ctx) => pw.Column(children: [
      if (watermark)
        pdfText(pick('Made with SiteQuote · free version', 'أُنشئ بواسطة SiteQuote · النسخة المجانية'), style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey)),
      pdfText('${ctx.pageNumber} / ${ctx.pagesCount}', style: const pw.TextStyle(fontSize: 8)),
    ]),
    build: (ctx) => [
      pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        if (logo != null) pw.Container(width: 70, height: 70, child: pw.Image(logo, fit: pw.BoxFit.contain)),
        if (logo != null) pw.SizedBox(width: 12),
        pw.Expanded(
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pdfText(c.name.isEmpty ? pick('Your Company', 'شركتك') : c.name, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            if (c.address.isNotEmpty) pdfText(c.address, style: const pw.TextStyle(fontSize: 9)),
            pdfText([c.phone, c.email].where((s) => s.isNotEmpty).join('  ·  '), style: const pw.TextStyle(fontSize: 9)),
            if (c.taxNo.isNotEmpty) pdfText('${pdfPair('Tax no.', 'الرقم الضريبي')}: ${c.taxNo}', style: const pw.TextStyle(fontSize: 9)),
          ]),
        ),
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
          pdfText(title, style: pw.TextStyle(fontSize: 14, color: accent, fontWeight: pw.FontWeight.bold)),
          pdfText('${pdfPair('No.', 'الرقم')}: ${d.number}', style: const pw.TextStyle(fontSize: 9)),
          pdfText('${pdfPair('Date', 'التاريخ')}: ${DateFormat('dd/MM/yyyy').format(d.date)}', style: const pw.TextStyle(fontSize: 9)),
          if (isQuote)
            pdfText('${pdfPair('Valid until', 'صالح حتى')}: ${DateFormat('dd/MM/yyyy').format(d.date.add(Duration(days: d.validDays)))}',
                style: const pw.TextStyle(fontSize: 9)),
        ]),
      ]),
      pw.SizedBox(height: 16),
      pw.Container(
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400)),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          label('To', 'إلى'),
          pdfText(d.client.isEmpty ? '-' : d.client, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          if (d.clientPhone.isNotEmpty) pdfText(d.clientPhone, style: const pw.TextStyle(fontSize: 9)),
          if (d.project.isNotEmpty) ...[pw.SizedBox(height: 4), label('Project', 'المشروع'), pdfText(d.project)],
        ]),
      ),
      pw.SizedBox(height: 12),
      pw.Table(
        border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
        columnWidths: const {
          0: pw.FixedColumnWidth(24),
          1: pw.FlexColumnWidth(),
          2: pw.FixedColumnWidth(52),
          3: pw.FixedColumnWidth(50),
          4: pw.FixedColumnWidth(65),
          5: pw.FixedColumnWidth(75),
        },
        children: [
          pw.TableRow(
            decoration: pw.BoxDecoration(color: PdfColor.fromInt(0xFFE8EEF7)),
            children: [
              cell('#', bold: true), cell(pdfPair('Description', 'الوصف', separator: '\n'), bold: true), cell(pdfPair('Unit', 'الوحدة', separator: '\n'), bold: true),
              cell(pdfPair('Qty', 'الكمية', separator: '\n'), right: true, bold: true), cell(pdfPair('Rate', 'السعر', separator: '\n'), right: true, bold: true), cell(pdfPair('Amount', 'المبلغ', separator: '\n'), right: true, bold: true),
            ],
          ),
          for (var i = 0; i < d.items.length; i++)
            pw.TableRow(children: [
              cell('${i + 1}'), cell(d.items[i].desc), cell(d.items[i].unit),
              cell(NumberFormat('#,##0.##').format(d.items[i].qty), right: true),
              cell(money(d.items[i].rate), right: true), cell(money(d.items[i].total), right: true),
            ]),
        ],
      ),
      pw.SizedBox(height: 8),
      totalRow('Subtotal', 'المجموع', d.subtotal),
      if (d.discountPct > 0) totalRow('Discount', 'الخصم', -d.discount, after: ': ${d.discountPct}%'),
      if (d.vatPct > 0) totalRow('VAT', 'الضريبة', d.vat, after: ': ${d.vatPct}%'),
      pw.Divider(),
      totalRow('Total', 'الإجمالي', d.total, bold: true),
      if (d.notes.isNotEmpty || c.terms.isNotEmpty) ...[
        pw.SizedBox(height: 16),
        label('Notes and terms', 'ملاحظات وشروط'),
        if (d.notes.isNotEmpty) pdfText(d.notes, style: const pw.TextStyle(fontSize: 9)),
        if (c.terms.isNotEmpty) pdfText(c.terms, style: const pw.TextStyle(fontSize: 9)),
      ],
      pw.SizedBox(height: 36),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Column(children: [pw.SizedBox(width: 150, child: pw.Divider()), label('Authorised signature', 'التوقيع المعتمد')]),
        pw.Column(children: [pw.SizedBox(width: 150, child: pw.Divider()), label('Client acceptance', 'موافقة العميل')]),
      ]),
    ],
  )));
}
