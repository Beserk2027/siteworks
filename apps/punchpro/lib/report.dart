import 'dart:convert';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:site_core/site_core.dart';

import 'model.dart';

const statusEn = {Status.open: 'Open', Status.progress: 'In progress', Status.closed: 'Closed'};
const statusAr = {Status.open: 'مفتوحة', Status.progress: 'قيد التنفيذ', Status.closed: 'مغلقة'};
const prioEn = ['Low', 'Medium', 'High'];
const prioAr = ['منخفضة', 'متوسطة', 'عالية'];

/// Handover / snag report with a summary, the plan with pins and each item.
Future<Uint8List> buildReport(Project p, {bool openOnly = false}) async {
  final theme = await PdfFonts.theme();
  final items = openOnly ? p.defects.where((d) => d.status != Status.closed).toList() : p.defects;
  pw.MemoryImage? img(String? b64) {
    if (b64 == null) return null;
    try {
      return pw.MemoryImage(base64Decode(b64));
    } catch (_) {
      return null;
    }
  }

  final plan = img(p.plan);
  return buildPdfBytes(() => pw.Document(theme: theme)..addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(28),
    footer: (c) => pw.Align(alignment: pw.Alignment.centerRight, child: pdfText('${c.pageNumber} / ${c.pagesCount}', style: const pw.TextStyle(fontSize: 8))),
    build: (c) => [
      pdfText(pdfPair('Snag & handover report', 'تقرير الملاحظات والتسليم', separator: '  ·  '), style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
      pdfText('${p.name}${p.client.isEmpty ? '' : '  ·  ${p.client}'}'),
      pdfText(DateFormat('dd/MM/yyyy').format(DateTime.now()), style: const pw.TextStyle(fontSize: 9)),
      pw.SizedBox(height: 8),
      pdfText('${[for (final s in Status.values) '${pdfPair(statusEn[s]!, statusAr[s]!)}: ${p.count(s)}'].join('  ·  ')}  ·  ${pdfPair('Total', 'الإجمالي')}: ${p.defects.length}'),
      if (plan != null) ...[
        pw.SizedBox(height: 10),
        pw.SizedBox(
          height: 260,
          child: pw.LayoutBuilder(builder: (ctx, cons) {
            return pw.Stack(children: [
              pw.Positioned.fill(child: pw.Image(plan, fit: pw.BoxFit.fill)),
              for (var i = 0; i < p.defects.length; i++)
                if (p.defects[i].x != null && items.contains(p.defects[i]))
                  pw.Positioned(
                    left: p.defects[i].x! * cons!.maxWidth - 7,
                    top: p.defects[i].y! * 260 - 7,
                    child: pw.Container(
                      width: 14, height: 14,
                      decoration: pw.BoxDecoration(color: p.defects[i].status == Status.closed ? PdfColors.green : PdfColors.red, shape: pw.BoxShape.circle),
                      child: pw.Center(child: pdfText('${i + 1}', style: const pw.TextStyle(fontSize: 7, color: PdfColors.white))),
                    ),
                  ),
            ]);
          }),
        ),
      ],
      pw.SizedBox(height: 12),
      for (final d in items)
        pw.Container(
          margin: const pw.EdgeInsets.only(bottom: 8),
          padding: const pw.EdgeInsets.all(6),
          decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400, width: 0.5)),
          child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Expanded(
              child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                pdfText('#${p.defects.indexOf(d) + 1}  ${d.title}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pdfText('${d.location}  ·  ${pdfPair(trades[d.trade].$1, trades[d.trade].$2)}', style: const pw.TextStyle(fontSize: 9)),
                pdfText('${pdfPair(statusEn[d.status]!, statusAr[d.status]!)}  ·  ${pdfPair(prioEn[d.priority], prioAr[d.priority])}${d.due == null ? '' : '  ·  ${pdfPair('Due', 'الاستحقاق')}: ${DateFormat('dd/MM/yyyy').format(d.due!)}'}',
                    style: const pw.TextStyle(fontSize: 9)),
                if (d.notes.isNotEmpty) pdfText(d.notes, style: const pw.TextStyle(fontSize: 9)),
              ]),
            ),
            for (final ph in d.photos.take(2))
              if (img(ph) != null)
                pw.Padding(padding: const pw.EdgeInsets.only(left: 4), child: pw.Image(img(ph)!, width: 90, height: 70, fit: pw.BoxFit.cover)),
          ]),
        ),
      pw.SizedBox(height: 30),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Column(children: [pw.SizedBox(width: 160, child: pw.Divider()), pdfText(pdfPair('Contractor', 'المقاول', separator: '  ·  '), style: const pw.TextStyle(fontSize: 9))]),
        pw.Column(children: [pw.SizedBox(width: 160, child: pw.Divider()), pdfText(pdfPair('Client / consultant', 'العميل / الاستشاري', separator: '  ·  '), style: const pw.TextStyle(fontSize: 9))]),
      ]),
    ],
  )));
}
