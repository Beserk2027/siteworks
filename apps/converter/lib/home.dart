import 'dart:math' as math;

import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:site_core/site_core.dart';
import 'package:url_launcher/url_launcher.dart';

import 'currency.dart';
import 'main.dart';
import 'units.dart';

const _s = {
  'en': {
    'units_tab': 'Units', 'steel_tab': 'Steel', 'cargo_tab': 'Cargo', 'fx_tab': 'Currency', 'terms_tab': 'Terms',
    'value': 'Value', 'from': 'From', 'to': 'To', 'swap': 'Swap',
    'rebar_table': 'Rebar weight per metre', 'diameter': 'Diameter', 'kg_m': 'kg/m', 'bar12': '12 m bar',
    'gauge_table': 'Sheet gauge to thickness', 'gauge': 'Gauge',
    'cargo_title': 'Container load estimate', 'carton_l': 'Carton length (cm)', 'carton_w': 'Carton width (cm)',
    'carton_h': 'Carton height (cm)', 'carton_kg': 'Carton weight (kg)', 'cartons_fit': 'Cartons that fit',
    'limited_by': 'Limited by', 'by_volume': 'volume', 'by_weight': 'weight', 'cargo_note': 'Estimates use typical inside sizes and simple stacking. Confirm with your forwarder.',
    'amount': 'Amount', 'rates_updated': 'Rates updated', 'rates_offline': 'No rates yet. Connect to the internet once to download them.',
    'rates_by': 'Rates by ExchangeRate-API', 'terms_note': 'Short summaries for quick reference. Use the official ICC rules in contracts.',
  },
  'ar': {
    'units_tab': 'الوحدات', 'steel_tab': 'الحديد', 'cargo_tab': 'الشحن', 'fx_tab': 'العملات', 'terms_tab': 'الشروط',
    'value': 'القيمة', 'from': 'من', 'to': 'إلى', 'swap': 'تبديل',
    'rebar_table': 'وزن حديد التسليح لكل متر', 'diameter': 'القطر', 'kg_m': 'كغ/م', 'bar12': 'سيخ 12 م',
    'gauge_table': 'سماكة الصاج حسب القياس', 'gauge': 'القياس',
    'cargo_title': 'تقدير حمولة الحاوية', 'carton_l': 'طول الكرتونة (سم)', 'carton_w': 'عرض الكرتونة (سم)',
    'carton_h': 'ارتفاع الكرتونة (سم)', 'carton_kg': 'وزن الكرتونة (كغ)', 'cartons_fit': 'عدد الكراتين',
    'limited_by': 'العامل المحدِّد', 'by_volume': 'الحجم', 'by_weight': 'الوزن', 'cargo_note': 'التقديرات مبنية على المقاسات الداخلية المعتادة ورص بسيط. راجع وكيل الشحن.',
    'amount': 'المبلغ', 'rates_updated': 'آخر تحديث للأسعار', 'rates_offline': 'لا توجد أسعار بعد. اتصل بالإنترنت مرة واحدة لتنزيلها.',
    'rates_by': 'الأسعار من ExchangeRate-API', 'terms_note': 'ملخصات قصيرة للرجوع السريع. استخدم قواعد غرفة التجارة الدولية الرسمية في العقود.',
  },
};

String n(double v, [int d = 4]) {
  if (!v.isFinite) return '0';
  final f = NumberFormat.decimalPatternDigits(locale: 'en', decimalDigits: d);
  var s = f.format(v);
  if (s.contains('.')) s = s.replaceFirst(RegExp(r'\.?0+$'), '');
  return s;
}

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
  }

  @override
  Widget build(BuildContext context) {
    const pages = [UnitsView(), SteelView(), CargoView(), CurrencyView(), TermsView()];
    return SiteScaffold(
      config: config,
      body: pages[_tab],
      bottom: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.straighten), label: tr('units_tab')),
          NavigationDestination(icon: const Icon(Icons.hardware_outlined), label: tr('steel_tab')),
          NavigationDestination(icon: const Icon(Icons.local_shipping_outlined), label: tr('cargo_tab')),
          NavigationDestination(icon: const Icon(Icons.currency_exchange), label: tr('fx_tab')),
          NavigationDestination(icon: const Icon(Icons.gavel_outlined), label: tr('terms_tab')),
        ],
      ),
    );
  }
}

class UnitsView extends StatefulWidget {
  const UnitsView({super.key});
  @override
  State<UnitsView> createState() => _UnitsViewState();
}

class _UnitsViewState extends State<UnitsView> {
  int _q = 0, _from = 2, _to = 5;
  double _v = 1;
  final _ctrl = TextEditingController(text: '1');

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = quantities[_q];
    final from = q.units[_from.clamp(0, q.units.length - 1)];
    final to = q.units[_to.clamp(0, q.units.length - 1)];
    String uname(Unit u) => '${u.symbol} · ${pick(u.en, u.ar)}';
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = 0; i < quantities.length; i++)
              ChoiceChip(
                label: Text(pick(quantities[i].en, quantities[i].ar)),
                selected: _q == i,
                onSelected: (_) => setState(() {
                  _q = i;
                  _from = 0;
                  _to = math.min(1, quantities[i].units.length - 1);
                }),
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
          inputFormatters: signedNumberInput,
          decoration: InputDecoration(labelText: tr('value')),
          onChanged: (t) => setState(() => _v = double.tryParse(t) ?? 0),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          key: ValueKey('f$_q'),
          initialValue: _from,
          decoration: InputDecoration(labelText: tr('from')),
          items: [for (var i = 0; i < q.units.length; i++) DropdownMenuItem(value: i, child: Text(uname(q.units[i])))],
          onChanged: (i) => setState(() => _from = i ?? 0),
        ),
        Center(
          child: IconButton(
            tooltip: tr('swap'),
            icon: const Icon(Icons.swap_vert),
            onPressed: () => setState(() {
              final t = _from;
              _from = _to;
              _to = t;
            }),
          ),
        ),
        DropdownButtonFormField<int>(
          key: ValueKey('t$_q$_to'),
          initialValue: _to,
          decoration: InputDecoration(labelText: tr('to')),
          items: [for (var i = 0; i < q.units.length; i++) DropdownMenuItem(value: i, child: Text(uname(q.units[i])))],
          onChanged: (i) => setState(() => _to = i ?? 0),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            title: Text(ltr('${n(q.convert(_v, from, to), 6)} ${to.symbol}'),
                style: Theme.of(context).textTheme.headlineSmall),
            subtitle: Text(ltr('${n(_v, 6)} ${from.symbol}')),
            trailing: IconButton(
              icon: const Icon(Icons.copy),
              tooltip: tr('copy'),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: n(q.convert(_v, from, to), 6)));
                showNote(context, tr('copied'));
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final u in q.units)
          if (u != from)
            ListTile(dense: true, title: Text(uname(u)), trailing: Text(n(q.convert(_v, from, u), 6))),
      ],
    );
  }
}

class SteelView extends StatelessWidget {
  const SteelView({super.key});
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(tr('rebar_table'), style: t.titleMedium),
        _FittedTable(
          columns: [
            DataColumn(label: Text(tr('diameter'))),
            DataColumn(label: Text(tr('kg_m')), numeric: true),
            DataColumn(label: Text(tr('bar12')), numeric: true),
          ],
          rows: [
            for (final d in rebarSizes)
              DataRow(cells: [
                DataCell(Text(ltr('Ø$d mm'))),
                DataCell(Text(n(rebarKgPerM(d), 3))),
                DataCell(Text(ltr('${n(rebarKgPerM(d) * 12, 2)} kg'))),
              ]),
          ],
        ),
        const SizedBox(height: 24),
        Text(tr('gauge_table'), style: t.titleMedium),
        _FittedTable(
          columns: [
            DataColumn(label: Text(tr('gauge'))),
            DataColumn(label: Text(pick('mm', 'مم')), numeric: true),
            DataColumn(label: Text(pick('in', 'إنش')), numeric: true),
          ],
          rows: [
            for (final e in sheetGauges.entries)
              DataRow(cells: [
                DataCell(Text('${e.key}')),
                DataCell(Text(n(e.value, 3))),
                DataCell(Text(n(e.value / 25.4, 4))),
              ]),
          ],
        ),
      ],
    );
  }
}

/// A table as wide as the page that shrinks when long headings need more.
class _FittedTable extends StatelessWidget {
  const _FittedTable({required this.columns, required this.rows});
  final List<DataColumn> columns;
  final List<DataRow> rows;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (_, box) => FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: box.maxWidth),
            child: DataTable(columns: columns, rows: rows),
          ),
        ),
      );
}

/// How many identical cartons fit in each container, by volume and weight.
int cartonsFit(ContainerType c, double lCm, double wCm, double hCm, double kg) {
  if (lCm <= 0 || wCm <= 0 || hCm <= 0) return 0;
  final l = lCm / 100, w = wCm / 100, h = hCm / 100;
  int fit(double a, double b, double c2) =>
      (c.l / a).floor() * (c.w / b).floor() * (c.h / c2).floor();
  final byVol = [fit(l, w, h), fit(w, l, h)].reduce(math.max);
  final byWeight = kg > 0 ? (c.payloadKg / kg).floor() : byVol;
  return math.min(byVol, byWeight);
}

class CargoView extends StatefulWidget {
  const CargoView({super.key});
  @override
  State<CargoView> createState() => _CargoViewState();
}

class _CargoViewState extends State<CargoView> {
  final _v = {'l': 60.0, 'w': 40.0, 'h': 40.0, 'kg': 20.0};

  Widget _field(String key, String label) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextFormField(
          initialValue: n(_v[key]!),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: numberInput,
          decoration: InputDecoration(labelText: tr(label)),
          onChanged: (t) => setState(() => _v[key] = double.tryParse(t) ?? 0),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(tr('cargo_title'), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        _field('l', 'carton_l'),
        _field('w', 'carton_w'),
        _field('h', 'carton_h'),
        _field('kg', 'carton_kg'),
        for (final c in containers)
          Builder(builder: (context) {
            final fit = cartonsFit(c, _v['l']!, _v['w']!, _v['h']!, _v['kg']!);
            final weightLimited = _v['kg']! > 0 && fit == (c.payloadKg / _v['kg']!).floor();
            return Card(
              child: ListTile(
                title: Text(pick(c.name, c.ar)),
                subtitle: Text('${ltr('${n(c.cbm, 1)} m³')} · ${ltr('${n(c.payloadKg, 0)} kg')} · ${tr('limited_by')}: ${tr(weightLimited ? 'by_weight' : 'by_volume')}'),
                trailing: Text('$fit', style: Theme.of(context).textTheme.titleLarge),
              ),
            );
          }),
        const SizedBox(height: 8),
        Text(tr('cargo_note'), style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class CurrencyView extends StatefulWidget {
  const CurrencyView({super.key});
  @override
  State<CurrencyView> createState() => _CurrencyViewState();
}

class _CurrencyViewState extends State<CurrencyView> {
  Rates? _rates = Rates.cached();
  String _from = Settings.instance.getString('fx_from') ?? 'USD';
  String _to = Settings.instance.getString('fx_to') ?? 'KWD';
  double _amount = 100;

  @override
  void initState() {
    super.initState();
    Rates.load().then((r) {
      if (mounted && r != null) setState(() => _rates = r);
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = _rates;
    if (r == null) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(tr('rates_offline'))));
    final codes = r.perUsd.keys.toList()..sort();
    DropdownButtonFormField<String> pick(String label, String value, ValueChanged<String> on) =>
        DropdownButtonFormField<String>(
          key: ValueKey(label + value),
          initialValue: codes.contains(value) ? value : 'USD',
          decoration: InputDecoration(labelText: tr(label)),
          items: [for (final c in codes) DropdownMenuItem(value: c, child: Text(c))],
          onChanged: (v) => on(v ?? 'USD'),
        );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextFormField(
          initialValue: n(_amount, 2),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: numberInput,
          decoration: InputDecoration(labelText: tr('amount')),
          onChanged: (t) => setState(() => _amount = double.tryParse(t) ?? 0),
        ),
        const SizedBox(height: 12),
        pick('from', _from, (v) => setState(() {
              _from = v;
              Settings.instance.setString('fx_from', v);
            })),
        Center(
          child: IconButton(
            icon: const Icon(Icons.swap_vert),
            onPressed: () => setState(() {
              final t = _from;
              _from = _to;
              _to = t;
            }),
          ),
        ),
        pick('to', _to, (v) => setState(() {
              _to = v;
              Settings.instance.setString('fx_to', v);
            })),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            title: Text(ltr('${n(r.convert(_amount, _from, _to), 3)} $_to'), style: Theme.of(context).textTheme.headlineSmall),
            subtitle: Text(ltr('1 $_from = ${n(r.convert(1, _from, _to), 5)} $_to')),
          ),
        ),
        if (r.updated != null)
          Text('${tr('rates_updated')}: ${localDate(DateFormat.yMMMd, r.updated!.toLocal(), time: true)}',
              style: Theme.of(context).textTheme.bodySmall),
        TextButton(
          onPressed: () => launchUrl(Uri.parse(Rates.attributionUrl), mode: LaunchMode.externalApplication),
          child: Text(tr('rates_by')),
        ),
      ],
    );
  }
}

class TermsView extends StatelessWidget {
  const TermsView({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        for (final t in incoterms)
          Card(
            child: ListTile(
              leading: CircleAvatar(child: Text(t.code, style: const TextStyle(fontSize: 11))),
              title: Text(pick(t.en, t.ar)),
              subtitle: Text(pick(t.riskEn, t.riskAr)),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(tr('terms_note'), style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}
