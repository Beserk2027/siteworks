import 'package:flutter/services.dart' show rootBundle;
import 'dart:typed_data';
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
