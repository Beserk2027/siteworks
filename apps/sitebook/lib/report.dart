import 'dart:convert';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:site_core/site_core.dart';

import 'model.dart';

Future<Uint8List> buildSiteReport(Site s, List<DiaryEntry> entries, DateTime from, DateTime to, {String company = '', bool watermark = false}) async {
  final theme = await PdfFonts.theme();
  final df = DateFormat('EEE dd/MM/yyyy');
  final avg = entries.isEmpty ? 0 : entries.fold<int>(0, (a, e) => a + e.headcount) / entries.length;
  final lastProgress = entries.lastWhere((e) => e.progress != null, orElse: () => DiaryEntry(id: '', siteId: '', date: to, progress: s.progress)).progress ?? s.progress;
  pw.Widget section(String en, String ar, String text) => text.trim().isEmpty
      ? pw.SizedBox()
      : pw.Padding(
          padding: const pw.EdgeInsets.only(top: 4),
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pdfText(pdfPair(en, ar), style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
            pdfText(text, style: const pw.TextStyle(fontSize: 9)),
          ]),
        );
  return buildPdfBytes(() => pw.Document(theme: theme)..addPage(pw.MultiPage(
    margin: const pw.EdgeInsets.all(28),
    footer: (c) => pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
      pdfText(watermark ? pick('Made with SiteBook · free plan', 'أُنشئ بواسطة SiteBook · الخطة المجانية') : '', style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey)),
      pdfText('${c.pageNumber} / ${c.pagesCount}', style: const pw.TextStyle(fontSize: 8)),
    ]),
    build: (_) => [
      pdfText(pdfPair('Site progress report', 'تقرير تقدم الموقع', separator: '  ·  '), style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
      pdfText([company, s.name, s.client].where((x) => x.isNotEmpty).join('  ·  ')),
      pdfText('${DateFormat('dd/MM/yyyy').format(from)} – ${DateFormat('dd/MM/yyyy').format(to)}', style: const pw.TextStyle(fontSize: 9)),
      pw.SizedBox(height: 8),
      pw.Row(children: [
        pw.Expanded(child: pdfText('${pdfPair('Progress', 'نسبة الإنجاز')}: ${lastProgress.toStringAsFixed(0)}%', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold))),
        pw.SizedBox(width: 10),
        pw.Expanded(child: pdfText('${pdfPair('Days logged', 'الأيام المسجلة')}: ${entries.length}', style: const pw.TextStyle(fontSize: 9))),
        pw.SizedBox(width: 10),
        pw.Expanded(child: pdfText('${pdfPair('Average crew', 'متوسط العمالة')}: ${avg.toStringAsFixed(1)}', style: const pw.TextStyle(fontSize: 9))),
      ]),
      pw.SizedBox(height: 4),
      pw.LinearProgressIndicator(value: (lastProgress / 100).clamp(0, 1)),
      pw.SizedBox(height: 12),
      for (final e in entries)
        pw.Container(
          width: double.infinity,
          margin: const pw.EdgeInsets.only(bottom: 8),
          padding: const pw.EdgeInsets.all(6),
          decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400, width: 0.5)),
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pdfText('${df.format(e.date)}  ·  ${pdfPair(weathers[e.weather].$1, weathers[e.weather].$2)}  ·  ${pdfPair('Crew', 'العمالة')}: ${e.headcount}',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
            if (e.headcount > 0)
              pdfText([for (var i = 0; i < crewTrades.length; i++) if (e.crew[i] > 0) '${pdfPair(crewTrades[i].$1, crewTrades[i].$2)}: ${e.crew[i]}'].join(', '), style: const pw.TextStyle(fontSize: 8)),
            section('Work done', 'الأعمال المنجزة', e.work),
            section('Issues and delays', 'المشاكل والتأخير', e.issues),
            section('Materials needed', 'المواد المطلوبة', e.materials),
            section('Visitors and inspections', 'الزوار والتفتيش', e.visitors),
            if (e.photos.isNotEmpty)
              pw.Padding(
                padding: const pw.EdgeInsets.only(top: 4),
                child: pw.Row(children: [
                  for (final p in e.photos.take(4))
                    pw.Padding(padding: const pw.EdgeInsets.only(right: 4), child: pw.Image(pw.MemoryImage(base64Decode(p)), width: 110, height: 80, fit: pw.BoxFit.cover)),
                ]),
              ),
          ]),
        ),
    ],
  )));
}
