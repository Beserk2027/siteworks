import 'package:flutter/services.dart' show rootBundle;
import 'dart:typed_data';
import 'package:bidi/bidi.dart';
import 'package:share_plus/share_plus.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Fonts bundled with the app (Noto Sans and Noto Sans Arabic, SIL OFL) so
/// PDFs show English and Arabic correctly, even offline.
class PdfFonts {
  static pw.ThemeData? _cached;
  static const _dir = 'packages/site_core/assets/fonts';

  static Future<pw.Font> _load(String file) async =>
      pw.Font.ttf(await rootBundle.load('$_dir/$file'));

  static Future<pw.ThemeData> theme() async {
    if (_cached != null) return _cached!;
    try {
      _cached = pw.ThemeData.withFont(
        base: await _load('NotoSans-Regular.ttf'),
        bold: await _load('NotoSans-Bold.ttf'),
        fontFallback: [
          await _load('NotoSansArabic-Regular.ttf'),
          await _load('NotoSansArabic-Bold.ttf'),
        ],
      );
    } catch (_) {
      _cached = pw.ThemeData.base();
    }
    return _cached!;
  }
}

final _rtlChar = RegExp(r'[\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]');
final _labelEnd = RegExp(r'([\u0590-\u08FF])(\s*[:·/])');
final _letter = RegExp(r'\p{L}', unicode: true);

/// Puts a line in display order with its Arabic letters joined. The PDF
/// library only does this for right-to-left text, so in our bilingual
/// left-to-right pages Arabic would otherwise come out backwards.
/// Use it for short text that stays on one line; use [pdfText] for the rest.
String pdfLine(String text) {
  if (!_rtlChar.hasMatch(text)) return text;
  return text.split('\n').map((l) {
    if (l.isEmpty) return l;
    // An invisible left-to-right mark after an Arabic label keeps the value on
    // its right: "Date / التاريخ: 22/12/2026".
    final marked = l.replaceAllMapped(_labelEnd, (m) => '${m[1]}\u200E${m[2]}');
    return BidiString.fromLogical(marked).paragraphs.map((p) => String.fromCharCodes(p.bidiText)).join().replaceAll('\u200E', '');
  }).join('\n');
}

/// Text for left-to-right pages that may hold English, Arabic or both.
/// Text that starts in Arabic is laid out right to left and wraps correctly.
pw.Widget pdfText(String text, {pw.TextStyle? style, pw.TextAlign? textAlign}) {
  final first = _letter.firstMatch(text)?.group(0);
  if (first != null && _rtlChar.hasMatch(first)) {
    return pw.Text(text, style: style, textAlign: textAlign, textDirection: pw.TextDirection.rtl);
  }
  return pw.Text(pdfLine(text), style: style, textAlign: textAlign);
}

/// Shares a generated PDF through the system share sheet.
Future<void> sharePdf(Uint8List bytes, String filename) =>
    Printing.sharePdf(bytes: bytes, filename: filename);

/// Opens the system print/preview dialog.
Future<void> printPdf(Uint8List bytes) =>
    Printing.layoutPdf(onLayout: (_) async => bytes, format: PdfPageFormat.a4);

/// Shares plain text through the system share sheet (or copies it on web
/// browsers without sharing support).
Future<void> shareText(String text, {String? subject}) async {
  try {
    await SharePlus.instance.share(ShareParams(text: text, subject: subject));
  } catch (_) {}
}
