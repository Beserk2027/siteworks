import 'dart:typed_data';

import 'package:bidi/bidi.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import 'pdf_picture_text.dart';

/// Fonts bundled with the app (Noto Sans and Noto Sans Arabic, SIL OFL) so
/// PDFs show Latin, Cyrillic and Arabic text correctly, even offline. Text in
/// other scripts is drawn by Flutter instead, see [PictureText].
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
final _labelEnd = RegExp(r'([\u0590-\u08FF])(\s*[·/]|\s*:(?!\s*[\u0590-\u08FF]))');
/// Display order with joined letters. The bidi library would turn ² and ³ into
/// plain digits, so they are swapped for private characters meanwhile.
String _display(String line) => BidiString.fromLogical(line.replaceAll('²', '\uE002').replaceAll('³', '\uE003'))
    .paragraphs
    .map((p) => String.fromCharCodes(p.bidiText))
    .join()
    .replaceAll('\uE002', '²')
    .replaceAll('\uE003', '³')
    .replaceAll(RegExp('[\u200E\u200F]'), '');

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
    return _display(marked);
  }).join('\n');
}

/// Text in any language, which may be long. Arabic lines are broken at spaces
/// to fit, then each one is put in display order, so numbers, brackets and
/// joined letters come out right. Text that starts in Arabic is aligned to the
/// right. Scripts the PDF library cannot set are drawn as sharp pictures; for
/// those, build the document with [buildPdfBytes].
pw.Widget pdfText(String text, {pw.TextStyle? style, pw.TextAlign? textAlign}) {
  if (needsPicture(text)) return PictureText(_markLabels(text), style, textAlign);
  if (_rtlChar.hasMatch(text)) return _ArabicText(text, style, textAlign);
  return pw.Text(text, style: style, textAlign: textAlign);
}

/// In a line that starts in a left-to-right script, keeps the value after a
/// right-to-left label on its right: "Date / تاریخ: 22/12/2026".
String _markLabels(String text) => text
    .split('\n')
    .map((l) => _startsArabic(l) ? l : l.replaceAllMapped(_labelEnd, (m) => '${m[1]}\u200E${m[2]}'))
    .join('\n');

bool _startsArabic(String text) => _rtlChar.hasMatch(_letter.firstMatch(text)?.group(0) ?? '');

/// Breaks [text] into lines no wider than [max], in display order.
List<String> pdfWrap(String text, double max, double Function(String) width) {
  final out = <String>[];
  for (final paragraph in text.split('\n')) {
    // An invisible mark keeps the direction of the paragraph on every line.
    final rtl = _startsArabic(paragraph);
    String show(String l) => rtl
        ? _display('\u200F$l')
        : pdfLine('\u200E$l').replaceAll('\u200E', '');
    var line = '';
    for (final word in paragraph.split(' ')) {
      final longer = line.isEmpty ? word : '$line $word';
      if (line.isNotEmpty && width(show(longer)) > max) {
        out.add(show(line));
        line = word;
      } else {
        line = longer;
      }
    }
    out.add(show(line));
  }
  return out;
}

class _ArabicText extends pw.StatelessWidget {
  _ArabicText(this.text, this.style, this.textAlign);
  final String text;
  final pw.TextStyle? style;
  final pw.TextAlign? textAlign;
  double? _width;
  pw.Widget? _lines;

  @override
  void layout(pw.Context context, pw.BoxConstraints constraints, {bool parentUsesSize = false}) {
    // Tables lay a cell out twice, first with no limit and then in its column.
    if (_lines == null || _width != constraints.maxWidth) {
      _width = constraints.maxWidth;
      _lines = _build(context, constraints.maxWidth);
    }
    _lines!.layout(context, constraints, parentUsesSize: parentUsesSize);
    box = _lines!.box;
  }

  pw.Widget _build(pw.Context context, double max) {
    final s = pw.Theme.of(context).defaultTextStyle.merge(style);
    final fonts = [s.font!, ...s.fontFallback].map((f) => f.getFont(context)).toList();
    double width(String line) => line.runes.fold(0.0, (w, r) {
          final font = fonts.firstWhere((f) => f.isRuneSupported(r), orElse: () => fonts.first);
          return font.isRuneSupported(r) ? w + font.stringMetrics(String.fromCharCode(r)).advanceWidth * s.fontSize! : w;
        });
    return pw.Text(
      pdfWrap(text, max - 0.5, width).join('\n'),
      style: style,
      textAlign: textAlign ?? (_startsArabic(text) ? pw.TextAlign.right : null),
      textDirection: pw.TextDirection.ltr,
    );
  }

  @override
  pw.Widget build(pw.Context context) => _lines!;

  @override
  void paint(pw.Context context) {
    super.paint(context);
    _lines!.box = box;
    _lines!.paint(context);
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
