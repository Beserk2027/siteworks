import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/painting.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Everything the PDF library sets correctly with the bundled fonts: Latin,
/// Greek, Cyrillic, common signs, and the letters of the Arabic language.
/// Hindi and Bengali need their letters reordered and joined, Urdu has letters
/// of its own, and Chinese would need a very large font, so any text with a
/// character outside this set is drawn by Flutter and placed as a picture.
final _outside = RegExp(r'[^\u0000-\u052F\u0600-\u0678\u06D4\u06DD\u1E00-\u1FFF\u2000-\u206F\u2070-\u209F\u20A0-\u20BF'
    r'\u2100-\u214F\u2190-\u22FF\u25A0-\u25FF\uFB50-\uFDFF\uFE70-\uFEFF\uE000-\uE00F]');

/// True when [text] must be drawn as a picture in a PDF.
bool needsPicture(String text) => _outside.hasMatch(text);

typedef _Key = (String text, double size, bool bold, int color, double width, ui.TextAlign align);

/// Pixels per PDF point: 4 gives 288 dots per inch, sharp on paper.
const _scale = 4.0;

final _pictures = <_Key, (pw.MemoryImage, double, double)>{};
final _missing = <_Key>{};

/// Builds a document and saves it. Pictures of text can only be made between
/// two builds, so when [build] met text without a picture the pictures are
/// made and the document is built again.
Future<Uint8List> buildPdfBytes(FutureOr<pw.Document> Function() build) async {
  _pictures.clear();
  _missing.clear();
  var bytes = await (await build()).save();
  for (var pass = 0; pass < 3 && _missing.isNotEmpty; pass++) {
    if (pass == 0) await _waitForFonts();
    for (final key in _missing.toList()) {
      _pictures[key] = await _draw(key);
    }
    _missing.clear();
    bytes = await (await build()).save();
  }
  _pictures.clear();
  return bytes;
}

final _rtlLetter = RegExp(r'[\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]');
final _letter = RegExp(r'\p{L}', unicode: true);

bool _startsRtl(String text) => _rtlLetter.hasMatch(_letter.firstMatch(text)?.group(0) ?? '');

TextPainter _painter(_Key key) {
  final (text, size, bold, color, width, align) = key;
  const fonts = 'packages/site_core/NotoSans';
  return TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: fonts,
        fontFamilyFallback: const ['${fonts}Devanagari', '${fonts}Bengali', '${fonts}Arabic'],
        fontSize: size,
        height: 1.25,
        fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
        color: Color(color),
      ),
    ),
    textAlign: align,
    textDirection: _startsRtl(text) ? TextDirection.rtl : TextDirection.ltr,
  )..layout(maxWidth: width);
}

/// In a browser, fonts for scripts that are not bundled (Chinese) are fetched
/// the first time they are used. Waits until they have arrived, or a moment.
Future<void> _waitForFonts() async {
  if (!kIsWeb) return;
  var last = DateTime.now();
  void loaded() => last = DateTime.now();
  PaintingBinding.instance.systemFonts.addListener(loaded);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  for (final key in _missing) {
    final p = _painter(key);
    p.paint(canvas, Offset.zero);
    p.dispose();
  }
  recorder.endRecording().dispose();
  final end = DateTime.now().add(const Duration(seconds: 6));
  while (DateTime.now().isBefore(end) && DateTime.now().difference(last) < const Duration(milliseconds: 1500)) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  PaintingBinding.instance.systemFonts.removeListener(loaded);
}

Future<(pw.MemoryImage, double, double)> _draw(_Key key) async {
  final p = _painter(key);
  final w = p.width, h = p.height;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(_scale);
  p.paint(canvas, Offset.zero);
  final picture = recorder.endRecording();
  final image = await picture.toImage((w * _scale).ceil().clamp(1, 8000), (h * _scale).ceil().clamp(1, 8000));
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  p.dispose();
  picture.dispose();
  image.dispose();
  return (pw.MemoryImage(png!.buffer.asUint8List()), w, h);
}

/// Text drawn by Flutter, which joins and orders the letters of every script.
class PictureText extends pw.StatelessWidget {
  PictureText(this.text, this.style, this.textAlign);
  final String text;
  final pw.TextStyle? style;
  final pw.TextAlign? textAlign;
  pw.Widget? _child;

  @override
  void layout(pw.Context context, pw.BoxConstraints constraints, {bool parentUsesSize = false}) {
    // Tables lay a cell out twice, first with no limit and then in its column.
    final s = pw.Theme.of(context).defaultTextStyle.merge(style);
    final align = switch (textAlign) {
      pw.TextAlign.right => ui.TextAlign.right,
      pw.TextAlign.center => ui.TextAlign.center,
      pw.TextAlign.left => ui.TextAlign.left,
      _ => ui.TextAlign.start,
    };
    final key = (text, s.fontSize!, s.fontWeight == pw.FontWeight.bold, (s.color ?? PdfColors.black).toInt(), constraints.maxWidth, align);
    final done = _pictures[key];
    if (done == null) {
      _missing.add(key);
      final p = _painter(key);
      _child = pw.SizedBox(width: p.width, height: p.height);
      p.dispose();
    } else {
      _child = pw.Image(done.$1, width: done.$2, height: done.$3, fit: pw.BoxFit.fill);
    }
    // A line that fills its column keeps its side, as other text does.
    final side = align == ui.TextAlign.right || (align == ui.TextAlign.start && _startsRtl(text))
        ? pw.Alignment.topRight
        : align == ui.TextAlign.center
            ? pw.Alignment.topCenter
            : pw.Alignment.topLeft;
    if (constraints.hasBoundedWidth && side != pw.Alignment.topLeft) {
      _child = pw.Align(alignment: side, heightFactor: 1, child: _child);
    }
    _child!.layout(context, constraints, parentUsesSize: parentUsesSize);
    box = _child!.box;
  }

  @override
  pw.Widget build(pw.Context context) => _child!;

  @override
  void paint(pw.Context context) {
    super.paint(context);
    _child!.box = box;
    _child!.paint(context);
  }
}
