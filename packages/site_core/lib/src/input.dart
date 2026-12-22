import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'strings.dart';

/// Turns Arabic-Indic (٠-٩) and Persian (۰-۹) digits, and the Arabic decimal
/// and thousands marks, into the plain digits the apps calculate with.
String latinDigits(String text) {
  final b = StringBuffer();
  for (final c in text.runes) {
    if (c >= 0x0660 && c <= 0x0669) {
      b.writeCharCode(c - 0x0660 + 0x30);
    } else if (c >= 0x06F0 && c <= 0x06F9) {
      b.writeCharCode(c - 0x06F0 + 0x30);
    } else if (c == 0x066B) {
      b.write('.');
    } else if (c != 0x066C) {
      b.writeCharCode(c);
    }
  }
  return b.toString();
}

/// Number fields: accepts digits typed on an Arabic or English keyboard and
/// drops everything that is not part of a number.
class NumberInputFormatter extends TextInputFormatter {
  const NumberInputFormatter({this.signed = false});
  final bool signed;

  String _clean(String text) => latinDigits(text).replaceAll(signed ? RegExp(r'[^0-9.\-]') : RegExp(r'[^0-9.]'), '');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = _clean(newValue.text);
    if (text == newValue.text) return newValue;
    final end = newValue.selection.end;
    final caret = end < 0 ? text.length : _clean(newValue.text.substring(0, end)).length;
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: caret));
  }
}

const numberInput = <TextInputFormatter>[NumberInputFormatter()];
const signedNumberInput = <TextInputFormatter>[NumberInputFormatter(signed: true)];

/// Asks before something is deleted for good.
Future<bool> confirmDelete(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('delete_ask')),
        content: Text(tr('delete_note')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('delete'))),
        ],
      ),
    ) ??
    false;
