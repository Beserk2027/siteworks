import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:site_core/site_core.dart';
import 'package:url_launcher/url_launcher.dart';

import 'logic.dart';
import 'main.dart';

const _s = {
  'en': {
    'market': 'Market', 'mine': 'My prices', 'suppliers': 'Suppliers', 'no_market': 'Connect to the internet to see the latest market prices.',
    'fx_note': 'Amounts after ≈ are converted at the latest daily rate.', 'm1': '1 month', 'y1': '12 months', 'add_price': 'Log a price', 'material': 'Material', 'supplier': 'Supplier', 'price': 'Price', 'unit': 'Unit',
    'no_mine': 'Log the prices suppliers quote you. You will see how each material moves and who is cheapest.', 'cheapest': 'Cheapest recent',
    'no_suppliers': 'No suppliers listed yet.', 'advertise': 'List your business here', 'featured': 'Featured', 'call': 'Call', 'source': 'Source',
  },
  'ar': {
    'market': 'السوق', 'mine': 'أسعاري', 'suppliers': 'الموردون', 'no_market': 'اتصل بالإنترنت لعرض أحدث أسعار السوق.',
    'fx_note': 'المبالغ بعد ≈ محوّلة بآخر سعر صرف يومي.', 'm1': 'شهر', 'y1': '12 شهراً', 'add_price': 'تسجيل سعر', 'material': 'المادة', 'supplier': 'المورد', 'price': 'السعر', 'unit': 'الوحدة',
    'no_mine': 'سجّل الأسعار التي يعرضها عليك الموردون لترى تغيّر سعر كل مادة ومَن الأرخص.', 'cheapest': 'الأرخص مؤخراً',
    'no_suppliers': 'لا يوجد موردون بعد.', 'advertise': 'أضف نشاطك التجاري هنا', 'featured': 'مميز', 'call': 'اتصال', 'source': 'المصدر',
  },
};

const _log = JsonStore('pw_prices');
final _nf = NumberFormat('#,##0.##');

/// "KWD 2.750 / bag", or as before for prices logged without a currency.
String _price(PriceEntry e) => e.currency.isEmpty
    ? '${_nf.format(e.price)} ${e.unit}'
    : '${moneyText(e.price, e.currency, rate: true)}${e.unit.isEmpty ? '' : e.unit.startsWith('/') ? e.unit : ' / ${e.unit}'}';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  @override
  void initState() {
    super.initState();
    Strings.register(_s);
    Future.wait([marketFeed.refresh(), directory.refresh()]).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [MarketView(feed: marketFeed.data), const MineView(), SuppliersView(feed: directory.data)];
    return SiteScaffold(
      config: config,
      body: pages[_tab],
      bottom: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.show_chart), label: tr('market')),
          NavigationDestination(icon: const Icon(Icons.edit_note), label: tr('mine')),
          NavigationDestination(icon: const Icon(Icons.storefront_outlined), label: tr('suppliers')),
        ],
      ),
    );
  }
}

String _pct(double? v) => v == null ? '—' : '\u200E${v >= 0 ? '+' : ''}${v.toStringAsFixed(1)}%';
Color? _pctColor(double? v) => v == null ? null : (v >= 0 ? Colors.red.shade700 : Colors.green.shade700);

class MarketView extends StatefulWidget {
  const MarketView({super.key, required this.feed});
  final Map<String, dynamic> feed;
  @override
  State<MarketView> createState() => _MarketViewState();
}

class _MarketViewState extends State<MarketView> {
  Map<String, dynamic> get feed => widget.feed;
  ExchangeRates? _rates = ExchangeRates.cached();

  @override
  void initState() {
    super.initState();
    ExchangeRates.load().then((r) {
      if (mounted && r != null) setState(() => _rates = r);
    });
  }

  /// The latest price in the chosen currency, for example "≈ KWD 4,021/t", or
  /// null when it is already in that currency or there is no rate.
  String? _converted(Series s, String to) {
    final unit = splitUnit(s.unit), r = _rates;
    if (unit == null || r == null || unit.$1 == to || r.perUsd[unit.$1] == null || r.perUsd[to] == null) return null;
    final v = r.convert(s.latest ?? 0, unit.$1, to);
    return '≈ $to ${v >= 1000 ? NumberFormat('#,##0', 'en').format(v) : formatMoney(v, to)}${unit.$2}';
  }

  @override
  Widget build(BuildContext context) {
    final list = Series.parse(feed);
    if (list.isEmpty) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(tr('no_market'), textAlign: TextAlign.center)));
    final cur = appCurrency(context);
    final converted = {for (final s in list) s.id: _converted(s, cur)};
    final any = converted.values.any((c) => c != null);
    return ListView(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: CurrencyField(value: cur, onChanged: (v) => setState(() => Settings.instance.currency = v)),
      ),
      for (final s in list)
        // Not a ListTile, which would keep its height and cut the prices off
        // when the converted price adds a line or the phone uses large text.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(pick(s.en, s.ar), style: Theme.of(context).textTheme.bodyLarge),
                SizedBox(height: 32, child: Sparkline(values: [for (final p in s.points.skip(s.points.length > 24 ? s.points.length - 24 : 0)) p.$2])),
              ]),
            ),
            const SizedBox(width: 16),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(ltr('${_nf.format(s.latest ?? 0)} ${s.unit}'), style: Theme.of(context).textTheme.labelMedium),
              if (converted[s.id] != null) Text(ltr(converted[s.id]!), style: const TextStyle(fontSize: 12)),
              Text('${tr('m1')} ${_pct(s.change(1))}', style: TextStyle(fontSize: 12, color: _pctColor(s.change(1)))),
              Text('${tr('y1')} ${_pct(s.change(12))}', style: TextStyle(fontSize: 12, color: _pctColor(s.change(12)))),
            ]),
          ]),
        ),
      Padding(
        padding: const EdgeInsets.all(16),
        child: Text('${any ? '${tr('fx_note')}\n' : ''}${tr('source')}: ${feed['source']}', style: Theme.of(context).textTheme.bodySmall),
      ),
      if (any)
        TextButton(
          onPressed: () => launchUrl(Uri.parse(ExchangeRates.attributionUrl), mode: LaunchMode.externalApplication),
          child: Text(tr('rates_by')),
        ),
    ]);
  }
}

class Sparkline extends StatelessWidget {
  const Sparkline({super.key, required this.values});
  final List<double> values;
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _SparkPainter(values, Theme.of(context).colorScheme.primary), size: Size.infinite);
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.v, this.color);
  final List<double> v;
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    if (v.length < 2) return;
    final lo = v.reduce((a, b) => a < b ? a : b), hi = v.reduce((a, b) => a > b ? a : b);
    final span = hi - lo == 0 ? 1 : hi - lo;
    final path = Path();
    for (var i = 0; i < v.length; i++) {
      final x = i / (v.length - 1) * s.width, y = s.height - (v[i] - lo) / span * (s.height - 4) - 2;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    c.drawPath(path, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 1.5);
  }

  @override
  bool shouldRepaint(_SparkPainter o) => o.v != v;
}

class MineView extends StatefulWidget {
  const MineView({super.key});
  @override
  State<MineView> createState() => _MineViewState();
}

class _MineViewState extends State<MineView> {
  final List<PriceEntry> _all = _log.load().map(PriceEntry.fromJson).toList();

  Future<void> _add([String? material]) async {
    final f = {
      'material': TextEditingController(text: material ?? ''),
      'supplier': TextEditingController(),
      'price': TextEditingController(),
      'unit': TextEditingController(),
    };
    var currency = Settings.instance.currency;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('add_price')),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final k in f.keys)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TextField(
                  controller: f[k],
                  keyboardType: k == 'price' ? const TextInputType.numberWithOptions(decimal: true) : null,
                  inputFormatters: k == 'price' ? numberInput : null,
                  decoration: InputDecoration(labelText: tr(k)),
                ),
              ),
            StatefulBuilder(
              builder: (_, set) => CurrencyField(value: currency, onChanged: (v) => set(() => currency = v)),
            ),
          ]),
        ),
        actions: [SaveButton(field: f['material']!, onPressed: () => Navigator.pop(c, true))],
      ),
    );
    if (ok != true || f['material']!.text.trim().isEmpty) return;
    _all.add(PriceEntry(f['material']!.text.trim(), f['supplier']!.text.trim(), double.tryParse(f['price']!.text) ?? 0, f['unit']!.text.trim(), DateTime.now(), currency: currency));
    // The next price is most likely in the same currency.
    if (currency != Settings.instance.currency) Settings.instance.currency = currency;
    await _log.save(_all.map((e) => e.toJson()).toList());
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final groups = byMaterial(_all);
    return Stack(children: [
      groups.isEmpty
          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(tr('no_mine'), textAlign: TextAlign.center)))
          : ListView(padding: const EdgeInsets.only(bottom: 88), children: [
              for (final e in groups.entries)
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ExpansionTile(
                    title: Text(e.key),
                    subtitle: Text([
                      for (final best in cheapest(e.value, DateTime.now())) '${tr('cheapest')}: ${ltr(_price(best))} · ${best.supplier}',
                    ].join('\n')),
                    children: [
                      if (e.value.where((x) => x.currency == e.value.first.currency).length > 1)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: SizedBox(height: 40, child: Sparkline(values: e.value.reversed.where((x) => x.currency == e.value.first.currency).map((x) => x.price).toList())),
                        ),
                      for (final x in e.value)
                        ListTile(
                          dense: true,
                          title: Text(ltr(_price(x))),
                          subtitle: Text('${x.supplier} · ${localDate(DateFormat.yMMMd, x.date)}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              if (!await confirmDelete(context)) return;
                              _all.remove(x);
                              await _log.save(_all.map((e) => e.toJson()).toList());
                              setState(() {});
                            },
                          ),
                        ),
                      TextButton.icon(onPressed: () => _add(e.key), icon: const Icon(Icons.add), label: Text(tr('add_price'))),
                    ],
                  ),
                ),
            ]),
      PositionedDirectional(
        end: 16,
        bottom: 16,
        child: FloatingActionButton.extended(onPressed: _add, icon: const Icon(Icons.add), label: Text(tr('add_price'))),
      ),
    ]);
  }
}

class SuppliersView extends StatelessWidget {
  const SuppliersView({super.key, required this.feed});
  final Map<String, dynamic> feed;

  @override
  Widget build(BuildContext context) {
    final list = ((feed['suppliers'] as List?) ?? []).cast<Map<String, dynamic>>().toList()
      ..sort((a, b) => ((b['featured'] == true) ? 1 : 0) - ((a['featured'] == true) ? 1 : 0));
    final adUrl = feed['advertise_url'] as String? ?? '';
    return ListView(children: [
      if (list.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(tr('no_suppliers'), textAlign: TextAlign.center)),
      for (final s in list)
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Row(children: [
              Expanded(child: Text(s['name'] as String? ?? '')),
              if (s['featured'] == true) Chip(label: Text(tr('featured')), visualDensity: VisualDensity.compact),
            ]),
            subtitle: Text([s['category'], s['city'], s['country']].whereType<String>().join(' · ')),
            trailing: s['phone'] == null
                ? null
                : IconButton(tooltip: tr('call'), icon: const Icon(Icons.call_outlined), onPressed: () => launchUrl(Uri.parse('tel:${s['phone']}'))),
            onTap: s['url'] == null ? null : () => launchUrl(Uri.parse(s['url'] as String), mode: LaunchMode.externalApplication),
          ),
        ),
      if (adUrl.isNotEmpty)
        Padding(
          padding: const EdgeInsets.all(16),
          child: OutlinedButton.icon(
            icon: const Icon(Icons.campaign_outlined),
            label: Text(tr('advertise')),
            onPressed: () => launchUrl(Uri.parse(adUrl), mode: LaunchMode.externalApplication),
          ),
        ),
    ]);
  }
}
