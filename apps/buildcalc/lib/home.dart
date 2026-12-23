import 'package:material_ui/material_ui.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:site_core/site_core.dart';

import 'catalog.dart';
import 'format.dart';
import 'main.dart';
import 'model.dart';
import 'saved.dart';

Map<String, Map<String, String>> _strings = {
  'en': {
    'calculators': 'Calculators',
    'my_list': 'My list',
    'add_to_list': 'Add to list',
    'added': 'Added to your list',
    'empty_list': 'Calculations you add will appear here, ready to share as a quantity list.',
    'share_text': 'Share as text',
    'export_pdf': 'Export PDF',
    'clear': 'Clear list',
    'search_hint': 'Search: concrete, tiles, rebar…',
    'all': 'All',
    'no_match': 'No calculator matches your search.',
    'qty_list': 'Quantity list',
  },
  'ar': {
    'calculators': 'الحاسبات',
    'my_list': 'قائمتي',
    'add_to_list': 'أضف إلى القائمة',
    'added': 'تمت الإضافة إلى قائمتك',
    'empty_list': 'تظهر هنا الحسابات التي تضيفها، جاهزة للمشاركة كقائمة كميات.',
    'share_text': 'مشاركة كنص',
    'export_pdf': 'تصدير PDF',
    'clear': 'مسح القائمة',
    'search_hint': 'ابحث: خرسانة، بلاط، حديد…',
    'all': 'الكل',
    'no_match': 'لا توجد حاسبة مطابقة لبحثك.',
    'qty_list': 'قائمة الكميات',
  },
};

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
    Strings.register(_strings);
  }

  @override
  Widget build(BuildContext context) {
    return SiteScaffold(
      config: config,
      body: _tab == 0 ? const CatalogView() : const SavedListView(),
      bottom: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          ScaffoldMessenger.of(context).clearSnackBars(); // it would cover the list buttons
          setState(() => _tab = i);
        },
        destinations: [
          NavigationDestination(icon: const Icon(Icons.calculate_outlined), label: tr('calculators')),
          NavigationDestination(icon: const Icon(Icons.list_alt), label: tr('my_list')),
        ],
      ),
    );
  }
}

class CatalogView extends StatefulWidget {
  const CatalogView({super.key});
  @override
  State<CatalogView> createState() => _CatalogViewState();
}

class _CatalogViewState extends State<CatalogView> {
  String _q = '';
  Category? _cat;

  @override
  Widget build(BuildContext context) {
    final items = catalog
        .where((c) => (_cat == null || c.category == _cat) && c.matches(_q))
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: tr('search_hint'),
            ),
            onChanged: (v) => setState(() => _q = v),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              _chip(null, tr('all')),
              for (final c in Category.values)
                _chip(c, pick(c.en, c.ar)),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(child: Text(tr('no_match')))
              // One column on a phone, as many as fit on a tablet or laptop.
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 480, mainAxisExtent: 92, crossAxisSpacing: 12, mainAxisSpacing: 8),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final c = items[i];
                    return Card(
                      margin: EdgeInsets.zero,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => CalcPage(calc: c))),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Row(children: [
                            Image.asset('assets/calcs/${c.id}.png', width: 72, height: 72, excludeFromSemantics: true),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(nameOf(c),
                                      style: Theme.of(context).textTheme.titleMedium,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis),
                                  Text(pick(c.category.en, c.category.ar),
                                      style: Theme.of(context).textTheme.bodySmall, maxLines: 1),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right),
                          ]),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _chip(Category? c, String label) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ChoiceChip(
          label: Text(label),
          selected: _cat == c,
          onSelected: (_) => setState(() => _cat = c),
        ),
      );
}

class CalcPage extends StatefulWidget {
  const CalcPage({super.key, required this.calc});
  final Calc calc;
  @override
  State<CalcPage> createState() => _CalcPageState();
}

class _CalcPageState extends State<CalcPage> {
  late final Map<String, double> _si = widget.calc.defaults();
  final _ctrls = <String, TextEditingController>{};
  late bool _metric = Settings.instance.metric;

  @override
  void initState() {
    super.initState();
    _fillControllers();
  }

  void _fillControllers() {
    for (final f in widget.calc.fields) {
      if (f.choices != null) continue;
      final shown = f.kind.fromSi(_si[f.key]!, _metric);
      final text = fmt(shown, 4).replaceAll(',', '');
      final trimmed = text.contains('.')
          ? text.replaceFirst(RegExp(r'\.?0+$'), '')
          : text;
      (_ctrls[f.key] ??= TextEditingController()).text = trimmed;
    }
  }

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  List<Out> get _results {
    try {
      return widget.calc.compute(_si);
    } catch (_) {
      return const [];
    }
  }

  List<String> _lines() {
    final m = _metric;
    return [
      for (final f in widget.calc.fields)
        '${pick(f.en, f.ar)}: ${f.choices != null ? pick(f.choices![_si[f.key]!.round()].en, f.choices![_si[f.key]!.round()].ar) : outText(Out(f.en, f.ar, _si[f.key]!, f.kind, decimals: 2), m, rate: true)}',
      '—',
      for (final o in _results) '${outName(o)}: ${outText(o, m)}',
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (_metric != Settings.instance.metric) {
      _metric = Settings.instance.metric;
      _fillControllers();
    }
    final results = _results;
    return SiteScaffold(
      config: config,
      title: nameOf(widget.calc),
      showSettings: false,
      actions: [
        IconButton(
          tooltip: tr('share'),
          icon: const Icon(Icons.share_outlined),
          onPressed: () => shareText('${nameOf(widget.calc)}\n${_lines().join('\n')}'),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.calc.fields.any((f) => f.kind == UnitKind.money)) ...[
            CurrencyField(
              value: appCurrency(context),
              onChanged: (v) => setState(() => Settings.instance.currency = v),
            ),
            const SizedBox(height: 12),
          ],
          for (final f in widget.calc.fields) ...[
            if (f.choices != null)
              DropdownButtonFormField<int>(
                initialValue: _si[f.key]!.round(),
                decoration: InputDecoration(labelText: fieldLabel(f, _metric)),
                items: [
                  for (var i = 0; i < f.choices!.length; i++)
                    DropdownMenuItem(
                        value: i,
                        child: Text(pick(f.choices![i].en, f.choices![i].ar))),
                ],
                onChanged: (i) => setState(() => _si[f.key] = (i ?? 0).toDouble()),
              )
            else
              TextField(
                controller: _ctrls[f.key],
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: numberInput,
                decoration: InputDecoration(labelText: fieldLabel(f, _metric)),
                onChanged: (t) {
                  final v = double.tryParse(t);
                  if (v != null) setState(() => _si[f.key] = f.kind.toSi(v, _metric));
                },
              ),
            const SizedBox(height: 12),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(tr('result'), style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  for (final o in results)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(child: Text(outName(o))),
                          Text(o.kind == UnitKind.money ? ltr(outText(o, _metric)) : outText(o, _metric),
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            icon: const Icon(Icons.playlist_add),
            label: Text(tr('add_to_list')),
            onPressed: () async {
              await SavedList.add(SavedItem(nameOf(widget.calc), _lines(), DateTime.now()));
              if (!context.mounted) return;
              showNote(context, tr('added'));
            },
          ),
          const SizedBox(height: 12),
          Text(tr('guidance'), style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// The saved quantity list.
class SavedListView extends StatefulWidget {
  const SavedListView({super.key});
  @override
  State<SavedListView> createState() => _SavedListViewState();
}

class _SavedListViewState extends State<SavedListView> {
  List<SavedItem> _items = SavedList.load();

  Future<void> _pdf() async {
    final theme = await PdfFonts.theme();
    final bytes = await buildPdfBytes(() => pw.Document(theme: theme)..addPage(pw.MultiPage(
      textDirection: Strings.isRtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
      build: (_) => [
        pw.Header(level: 0, child: pdfText('${appTitle(config)} · ${tr('qty_list')}', style: const pw.TextStyle(fontSize: 18))),
        for (final i in _items) ...[
          pdfText(i.title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          for (final l in i.lines) pdfText(l),
          pw.SizedBox(height: 10),
        ],
        pdfText(tr('guidance'), style: const pw.TextStyle(fontSize: 9)),
      ],
    )));
    await sharePdf(bytes, 'quantity-list.pdf');
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      return Center(
        child: Padding(padding: const EdgeInsets.all(24), child: Text(tr('empty_list'), textAlign: TextAlign.center)),
      );
    }
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: _items.length,
            itemBuilder: (context, i) {
              final it = _items[i];
              return Dismissible(
                key: ValueKey(it.at.toIso8601String() + i.toString()),
                onDismissed: (_) {
                  setState(() => _items.removeAt(i));
                  SavedList.save(_items);
                },
                child: Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(title: Text(it.title), subtitle: Text(it.lines.join('\n'))),
                ),
              );
            },
          ),
        ),
        OverflowBar(
          alignment: MainAxisAlignment.center,
          children: [
            TextButton.icon(
              icon: const Icon(Icons.share_outlined),
              label: Text(tr('share_text')),
              onPressed: () => shareText(SavedList.asText(_items)),
            ),
            TextButton.icon(icon: const Icon(Icons.picture_as_pdf_outlined), label: Text(tr('export_pdf')), onPressed: _pdf),
            TextButton.icon(
              icon: const Icon(Icons.delete_outline),
              label: Text(tr('clear')),
              onPressed: () async {
                if (!await confirmDelete(context)) return;
                setState(() => _items = []);
                SavedList.save(_items);
              },
            ),
          ],
        ),
      ],
    );
  }
}
