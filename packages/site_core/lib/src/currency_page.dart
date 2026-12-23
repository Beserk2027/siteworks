import 'package:material_ui/material_ui.dart';

import 'currency.dart';
import 'settings.dart';
import 'strings.dart';

/// Passes the chosen currency down, so open pages redraw when it changes.
class CurrencyScope extends InheritedWidget {
  const CurrencyScope({super.key, required this.currency, required super.child});
  final String currency;

  @override
  bool updateShouldNotify(CurrencyScope old) => old.currency != currency;
}

/// The currency for new amounts. The widget that asks is rebuilt when another
/// one is chosen, also from the settings page.
String appCurrency(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<CurrencyScope>()?.currency ?? Settings.instance.currency;

/// The list of all currencies with a search field. Anything that is not in the
/// list can be typed in the search field and used as it is.
class CurrencyPage extends StatefulWidget {
  const CurrencyPage({super.key, required this.selected, this.codes});
  final String selected;

  /// Offers only these, without adding others (used for exchange rates).
  final List<String>? codes;

  /// The chosen code, or null when the user went back.
  static Future<String?> open(BuildContext context, String selected, {List<String>? codes}) => Navigator.of(context)
      .push(MaterialPageRoute<String>(builder: (_) => CurrencyPage(selected: selected, codes: codes)));

  @override
  State<CurrencyPage> createState() => _CurrencyPageState();
}

class _CurrencyPageState extends State<CurrencyPage> {
  String _q = '';

  List<String> get _all {
    final codes = widget.codes ?? currencyDecimals.keys.toList();
    // The one in use and the one of the phone's country come first.
    final first = {widget.selected, Settings.instance.currency, deviceCurrency()}
        .where((c) => c.isNotEmpty && (widget.codes == null || codes.contains(c)));
    return {...first, ...codes}.toList();
  }

  bool _matches(String code) {
    final q = _q.trim().toLowerCase();
    return code.toLowerCase().contains(q) ||
        (currencyName(code) ?? '').toLowerCase().contains(q) ||
        (CurrencyNames.find('en', code) ?? '').toLowerCase().contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final found = _all.where(_matches).toList();
    final typed = _q.trim();
    final own = currencyDecimals.containsKey(typed.toUpperCase()) ? typed.toUpperCase() : typed;
    final offerOwn = widget.codes == null && typed.isNotEmpty && typed.length <= 8 && !found.contains(own);
    return Scaffold(
      appBar: AppBar(title: Text(tr('currency'))),
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: tr('currency_search')),
              onChanged: (v) => setState(() => _q = v),
            ),
          ),
          if (widget.codes == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: SizedBox(
                width: double.infinity,
                child: Text(tr('currency_note'), style: Theme.of(context).textTheme.bodySmall),
              ),
            ),
          Expanded(
            child: ListView(children: [
              for (final c in found)
                ListTile(
                  key: ValueKey('currency-$c'),
                  selected: c == widget.selected,
                  leading: SizedBox(width: 48, child: Text(c, style: Theme.of(context).textTheme.titleMedium)),
                  title: Text(currencyName(c) ?? c),
                  trailing: c == widget.selected ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(context, c),
                ),
              if (offerOwn)
                ListTile(
                  key: const ValueKey('currency-own'),
                  leading: const Icon(Icons.add),
                  title: Text(tr('currency_use').replaceAll('{code}', ltr(own))),
                  onTap: () => Navigator.pop(context, own),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Shows the currency like a form field and opens the list when tapped.
class CurrencyField extends StatelessWidget {
  const CurrencyField({super.key, required this.value, required this.onChanged, this.label, this.codes});
  final String value;
  final ValueChanged<String> onChanged;
  final String? label;
  final List<String>? codes;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: () async {
            final c = await CurrencyPage.open(context, value, codes: codes);
            if (c != null && c != value) onChanged(c);
          },
          child: InputDecorator(
            decoration: InputDecoration(labelText: label ?? tr('currency'), suffixIcon: const Icon(Icons.arrow_drop_down)),
            child: Text(currencyLabel(value), maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      );
}
