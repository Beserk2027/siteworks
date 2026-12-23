import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import 'package:site_core/site_core.dart';
import 'package:url_launcher/url_launcher.dart';

import 'docs.dart';
import 'hs.dart';
import 'main.dart';

const _s = {
  'en': {
    'docs': 'Documents', 'pkg': 'pkg', 'kg': 'kg', 'hs': 'HS codes', 'landed': 'Landed cost', 'partners': 'Partners', 'new_doc': 'New document', 'profile': 'My company',
    'no_docs': 'Make a proforma invoice, then turn it into a commercial invoice and packing list with one tap.', 'lines': 'Goods',
    'add_line': 'Add goods line', 'desc': 'Description', 'qty': 'Quantity', 'unit': 'Unit', 'price': 'Unit price', 'net': 'Net weight (kg)',
    'gross': 'Gross weight (kg)', 'packages': 'Packages', 'make_as': 'Create', 'hs_hint': 'Describe the product: rebar, ceramic tiles, cable…',
    'hs_note': 'Guidance only. Confirm the full code in your national tariff or with a customs broker.', 'goods': 'Goods value',
    'freight': 'Freight', 'insurance': 'Insurance (% of goods + freight)', 'duty': 'Import duty %', 'vat': 'VAT %', 'fees': 'Other fees (clearing, port)',
    'units': 'Units in shipment', 'margin': 'Margin %', 'cif': 'CIF value', 'duty_amt': 'Duty', 'vat_amt': 'VAT', 'landed_total': 'Landed cost',
    'unit_cost': 'Cost per unit', 'sell': 'Selling price per unit', 'no_partners': 'Partner offers will appear here.',
    'name': 'Company name', 'address': 'Address', 'phone': 'Phone', 'email': 'Email', 'tax': 'Tax / VAT number', 'bank': 'Bank details (IBAN, SWIFT)',
    'hs_code': 'HS code', 'use': 'Use',
  },
  'ar': {
    'docs': 'المستندات', 'pkg': 'طرد', 'kg': 'كغ', 'hs': 'رموز HS', 'landed': 'التكلفة عند الوصول', 'partners': 'الشركاء', 'new_doc': 'مستند جديد', 'profile': 'شركتي',
    'no_docs': 'أنشئ فاتورة مبدئية ثم حوّلها إلى فاتورة تجارية وقائمة تعبئة بضغطة واحدة.', 'lines': 'البضائع',
    'add_line': 'إضافة بند', 'desc': 'الوصف', 'qty': 'الكمية', 'unit': 'الوحدة', 'price': 'سعر الوحدة', 'net': 'الوزن الصافي (كغ)',
    'gross': 'الوزن القائم (كغ)', 'packages': 'عدد الطرود', 'make_as': 'إنشاء', 'hs_hint': 'صف المنتج: حديد تسليح، بلاط، كابلات…',
    'hs_note': 'للإرشاد فقط. تأكد من الرمز الكامل في التعرفة الوطنية أو مع مخلص جمركي.', 'goods': 'قيمة البضاعة',
    'freight': 'الشحن', 'insurance': 'التأمين (% من البضاعة والشحن)', 'duty': 'الرسوم الجمركية %', 'vat': 'الضريبة %', 'fees': 'رسوم أخرى (تخليص، ميناء)',
    'units': 'عدد الوحدات في الشحنة', 'margin': 'هامش الربح %', 'cif': 'قيمة CIF', 'duty_amt': 'الرسوم', 'vat_amt': 'الضريبة', 'landed_total': 'التكلفة عند الوصول',
    'unit_cost': 'تكلفة الوحدة', 'sell': 'سعر البيع للوحدة', 'no_partners': 'ستظهر عروض الشركاء هنا.',
    'name': 'اسم الشركة', 'address': 'العنوان', 'phone': 'الهاتف', 'email': 'البريد الإلكتروني', 'tax': 'الرقم الضريبي', 'bank': 'البيانات البنكية (IBAN، SWIFT)',
    'hs_code': 'رمز HS', 'use': 'استخدم',
  },
};

const _docs = JsonStore('td_docs'), _seller = JsonStore('td_seller');
List<TradeDoc> _loadDocs() => _docs.load().map(TradeDoc.fromJson).toList()..sort((a, b) => b.date.compareTo(a.date));
Future<void> _saveDoc(TradeDoc d) async {
  final all = _loadDocs().where((x) => x.id != d.id).toList()..add(d);
  await _docs.save(all.map((e) => e.toJson()).toList());
}

Map<String, String> _sellerData() => ((_seller.loadObject() ?? {})).map((k, v) => MapEntry(k, v as String));
String _nextNumber(DocType t) {
  final k = 'td_seq_${t.name}';
  final n = Settings.instance.getInt(k) + 1;
  Settings.instance.setInt(k, n);
  return '${t.prefix}-${DateTime.now().year}-${n.toString().padLeft(4, '0')}';
}

String _label(String k) => fieldLabels[k] == null ? tr(k) : (pick(fieldLabels[k]!.$1, fieldLabels[k]!.$2));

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
    partners.refresh().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [const DocsView(), const HsView(), const LandedView(), PartnersView(feed: partners.data)];
    return SiteScaffold(
      config: config,
      actions: [
        IconButton(
          tooltip: tr('profile'),
          icon: const Icon(Icons.business_outlined),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfilePage())),
        ),
      ],
      body: pages[_tab],
      bottom: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.description_outlined), label: tr('docs')),
          NavigationDestination(icon: const Icon(Icons.qr_code_2), label: tr('hs')),
          NavigationDestination(icon: const Icon(Icons.calculate_outlined), label: tr('landed')),
          NavigationDestination(icon: const Icon(Icons.handshake_outlined), label: tr('partners')),
        ],
      ),
    );
  }
}

class DocsView extends StatefulWidget {
  const DocsView({super.key});
  @override
  State<DocsView> createState() => _DocsViewState();
}

class _DocsViewState extends State<DocsView> {
  Future<void> _open(TradeDoc d) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => DocPage(doc: d)));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final docs = _loadDocs();
    return Stack(children: [
      docs.isEmpty
          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(tr('no_docs'), textAlign: TextAlign.center)))
          : ListView(padding: const EdgeInsets.only(bottom: 88), children: [
              for (final d in docs)
                ListTile(
                  leading: CircleAvatar(child: Text(d.type.prefix, style: const TextStyle(fontSize: 11))),
                  title: Text('${d.number} · ${d.f['buyer']?.split('\n').first ?? ''}'),
                  subtitle: Text('${pick(d.type.en, d.type.ar)} · ${localDate(DateFormat.yMMMd, d.date)}'),
                  trailing: d.type == DocType.packing ? null : Text(ltr(moneyText(d.total, d.currency))),
                  onTap: () => _open(d),
                ),
            ]),
      PositionedDirectional(
        end: 16,
        bottom: 16,
        child: PopupMenuButton<DocType>(
          onSelected: (t) => _open(TradeDoc(id: newId(), type: t, number: _nextNumber(t), date: DateTime.now())),
          itemBuilder: (_) => [for (final t in DocType.values) PopupMenuItem(value: t, child: Text(pick(t.en, t.ar)))],
          child: IgnorePointer(child: FloatingActionButton.extended(onPressed: () {}, icon: const Icon(Icons.add), label: Text(tr('new_doc')))),
        ),
      ),
    ]);
  }
}

class DocPage extends StatefulWidget {
  const DocPage({super.key, required this.doc});
  final TradeDoc doc;
  @override
  State<DocPage> createState() => _DocPageState();
}

class _DocPageState extends State<DocPage> {
  TradeDoc get d => widget.doc;

  Future<void> _line([Line? existing]) async {
    final l = existing ?? Line();
    final c = {
      'desc': TextEditingController(text: l.desc), 'hs_code': TextEditingController(text: l.hs), 'qty': TextEditingController(text: '${l.qty}'),
      'unit': TextEditingController(text: l.unit), 'price': TextEditingController(text: '${l.price}'), 'packages': TextEditingController(text: '${l.packages}'),
      'net': TextEditingController(text: '${l.netKg}'), 'gross': TextEditingController(text: '${l.grossKg}'),
    };
    final ok = await showDialog<bool>(
      context: context,
      builder: (x) => AlertDialog(
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final k in c.keys)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TextField(
                  controller: c[k],
                  keyboardType: ['desc', 'unit', 'hs_code'].contains(k) ? null : const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: ['desc', 'unit', 'hs_code'].contains(k) ? null : numberInput,
                  decoration: InputDecoration(
                    labelText: k == 'price' ? '${tr(k)} (${ltr(d.currency)})' : tr(k),
                    suffixIcon: k == 'hs_code'
                        ? IconButton(
                            icon: const Icon(Icons.search),
                            onPressed: () {
                              final hit = searchHs(c['desc']!.text);
                              if (hit.isNotEmpty) c['hs_code']!.text = hit.first.code;
                            },
                          )
                        : null,
                  ),
                ),
              ),
          ]),
        ),
        actions: [SaveButton(field: c['desc']!, onPressed: () => Navigator.pop(x, true))],
      ),
    );
    if (ok != true) return;
    double n(String k) => double.tryParse(c[k]!.text) ?? 0;
    l
      ..desc = c['desc']!.text
      ..hs = c['hs_code']!.text
      ..qty = n('qty')
      ..unit = c['unit']!.text
      ..price = n('price')
      ..packages = n('packages').round()
      ..netKg = n('net')
      ..grossKg = n('gross');
    if (existing == null) d.lines.add(l);
    await _saveDoc(d);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SiteScaffold(
      config: config,
      showSettings: false,
      title: d.number,
      actions: [
        PopupMenuButton<DocType>(
          tooltip: tr('make_as'),
          icon: const Icon(Icons.copy_all_outlined),
          onSelected: (t) async {
            final copy = d.copyAs(t, newId(), _nextNumber(t));
            await _saveDoc(copy);
            if (context.mounted) Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => DocPage(doc: copy)));
          },
          itemBuilder: (_) => [
            for (final t in DocType.values.where((t) => t != d.type)) PopupMenuItem(value: t, child: Text('${tr('make_as')}: ${pick(t.en, t.ar)}')),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: () async {
            if (!await confirmDelete(context)) return;
            await _docs.save(_loadDocs().where((x) => x.id != d.id).map((e) => e.toJson()).toList());
            if (context.mounted) Navigator.pop(context);
          },
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.picture_as_pdf_outlined),
        label: const Text('PDF'),
        onPressed: () async {
          await _saveDoc(d);
          await sharePdf(await buildDocPdf(d, _sellerData()), '${d.number}.pdf');
        },
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), children: [
        Text(pick(d.type.en, d.type.ar), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final k in docFields)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: k == 'currency' ? CurrencyField(
              label: _label(k),
              value: d.currency,
              onChanged: (v) {
                setState(() => d.f[k] = v);
                _saveDoc(d);
              },
            ) : TextFormField(
              initialValue: d.f[k] ?? '',
              maxLines: ['buyer', 'consignee', 'notes', 'marks'].contains(k) ? 3 : 1,
              minLines: 1,
              decoration: InputDecoration(labelText: _label(k)),
              onChanged: (v) {
                d.f[k] = v;
                _saveDoc(d);
              },
            ),
          ),
        Row(children: [
          Text(tr('lines'), style: Theme.of(context).textTheme.titleMedium),
          const Spacer(),
          IconButton(tooltip: tr('add_line'), icon: const Icon(Icons.add_circle_outline), onPressed: _line),
        ]),
        for (var i = 0; i < d.lines.length; i++)
          Dismissible(
            key: ObjectKey(d.lines[i]),
            onDismissed: (_) {
              setState(() => d.lines.removeAt(i));
              _saveDoc(d);
            },
            child: Card(
              child: ListTile(
                title: Text(d.lines[i].desc),
                subtitle: Text('${ltr('HS ${d.lines[i].hs}')} · ${ltr('${d.lines[i].qty} ${d.lines[i].unit}')} · ${d.lines[i].packages} ${tr('pkg')} · ${d.lines[i].grossKg} ${tr('kg')}'),
                trailing: Text(formatMoney(d.amountOf(d.lines[i]), d.currency)),
                onTap: () => _line(d.lines[i]),
              ),
            ),
          ),
        ListTile(
          title: Text(ltr(moneyText(d.total, d.currency)), style: Theme.of(context).textTheme.titleMedium),
          subtitle: Text('${d.packages} ${tr('pkg')} · ${d.net} / ${d.gross} ${tr('kg')}'),
        ),
      ]),
    );
  }
}

class HsView extends StatefulWidget {
  const HsView({super.key});
  @override
  State<HsView> createState() => _HsViewState();
}

class _HsViewState extends State<HsView> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final hits = _q.trim().isEmpty ? hsTable : searchHs(_q);
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: tr('hs_hint')),
          onChanged: (v) => setState(() => _q = v),
        ),
      ),
      Expanded(
        child: ListView(children: [
          for (final h in hits) ListTile(leading: Text(h.code, style: Theme.of(context).textTheme.titleMedium), title: Text(pick(h.en, h.ar))),
          Padding(padding: const EdgeInsets.all(16), child: Text(tr('hs_note'), style: Theme.of(context).textTheme.bodySmall)),
        ]),
      ),
    ]);
  }
}

class LandedView extends StatefulWidget {
  const LandedView({super.key});
  @override
  State<LandedView> createState() => _LandedViewState();
}

class _LandedViewState extends State<LandedView> {
  final _v = {'goods': 10000.0, 'freight': 1200.0, 'insurance': 0.5, 'duty': 5.0, 'vat': 5.0, 'fees': 300.0, 'units': 1000.0, 'margin': 20.0};

  @override
  Widget build(BuildContext context) {
    final r = landedCost(
        goods: _v['goods']!, freight: _v['freight']!, insurancePct: _v['insurance']!, dutyPct: _v['duty']!, vatPct: _v['vat']!,
        otherFees: _v['fees']!, units: _v['units']!, marginPct: _v['margin']!);
    final cur = appCurrency(context);
    Widget row(String k, double v, {bool bold = false}) => ListTile(
        dense: true, title: Text(tr(k)), trailing: Text(ltr(moneyText(v, cur)), style: bold ? Theme.of(context).textTheme.titleMedium : null));
    return ListView(padding: const EdgeInsets.all(16), children: [
      CurrencyField(
        value: cur,
        onChanged: (v) => setState(() => Settings.instance.currency = v),
      ),
      const SizedBox(height: 10),
      for (final k in _v.keys)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TextFormField(
            initialValue: NumberFormat('0.##').format(_v[k]),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: numberInput,
            decoration: InputDecoration(labelText: tr(k)),
            onChanged: (s) => setState(() => _v[k] = double.tryParse(s) ?? 0),
          ),
        ),
      Card(
        child: Column(children: [
          row('cif', r.cif), row('duty_amt', r.duty), row('vat_amt', r.vat), row('landed_total', r.landed, bold: true),
          row('unit_cost', r.unitCost), row('sell', r.sellPrice, bold: true),
        ]),
      ),
    ]);
  }
}

class PartnersView extends StatelessWidget {
  const PartnersView({super.key, required this.feed});
  final Map<String, dynamic> feed;

  @override
  Widget build(BuildContext context) {
    final list = ((feed['partners'] as List?) ?? []).cast<Map<String, dynamic>>();
    if (list.isEmpty) return Center(child: Text(tr('no_partners')));
    return ListView(children: [
      for (final p in list)
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text(p['name'] as String? ?? ''),
            subtitle: Text(pick(p['en'] as String? ?? '', p['ar'] as String? ?? '')),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => launchUrl(Uri.parse(p['url'] as String), mode: LaunchMode.externalApplication),
          ),
        ),
      if ((partners.data['disclosure'] as String? ?? '').isNotEmpty)
        Padding(padding: const EdgeInsets.all(16), child: Text(pick(partners.data['disclosure'] as String, partners.data['disclosure_ar'] as String? ?? ''), style: Theme.of(context).textTheme.bodySmall)),
    ]);
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _d = _sellerData();
  @override
  Widget build(BuildContext context) {
    return SiteScaffold(
      config: config,
      showSettings: false,
      title: tr('profile'),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        for (final k in ['name', 'address', 'phone', 'email', 'tax', 'bank'])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TextFormField(
              initialValue: _d[k] ?? '',
              textDirection: k == 'phone' || k == 'email' ? TextDirection.ltr : null,
              maxLines: k == 'address' || k == 'bank' ? 3 : 1,
              minLines: 1,
              decoration: InputDecoration(labelText: tr(k)),
              onChanged: (v) {
                _d[k] = v;
                _seller.saveObject(_d);
              },
            ),
          ),
      ]),
    );
  }
}
