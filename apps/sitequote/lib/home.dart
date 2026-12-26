import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import 'package:site_core/site_core.dart';

import 'main.dart';
import 'model.dart';
import 'pdf.dart';
import 'templates.dart';

const _s = {
  'en': {
    'quotes': 'Quotes', 'invoices': 'Invoices', 'new_quote': 'New quote', 'company': 'Company profile',
    'library': 'Item library', 'no_docs': 'No documents yet. Tap New quote to make your first one.',
    'client': 'Client name', 'client_phone': 'Client phone', 'project': 'Project / site', 'items': 'Items',
    'add_item': 'Add item', 'from_library': 'From library', 'quick_estimate': 'Quick estimate',
    'desc': 'Description', 'unit': 'Unit', 'qty': 'Qty', 'rate': 'Rate', 'discount': 'Discount %', 'vat': 'VAT %',
    'notes': 'Notes', 'valid_days': 'Valid for (days)', 'subtotal': 'Subtotal', 'total': 'Total',
    'pdf': 'PDF', 'to_invoice': 'Convert to invoice', 'converted': 'Invoice created',
    'name': 'Company name', 'phone': 'Phone', 'email': 'Email', 'address': 'Address', 'tax_no': 'Tax / VAT number',
    'default_vat': 'Default VAT %', 'terms': 'Standard terms', 'logo': 'Logo', 'pick_logo': 'Choose logo',
    'remove_logo': 'Remove logo', 'saved': 'Saved', 'empty_library': 'Save items you use often, with your rates.',
    'save_to_library': 'Save to library', 'free_left': 'Free documents left this month', 'generate': 'Add items',
    'confirm_delete': 'Delete this document?',
    'other_currency': 'The rate is left at 0 because this item is priced in {code}.',
  },
  'ar': {
    'quotes': 'العروض', 'invoices': 'الفواتير', 'new_quote': 'عرض جديد', 'company': 'بيانات الشركة',
    'library': 'مكتبة البنود', 'no_docs': 'لا توجد مستندات بعد. اضغط «عرض جديد» لإنشاء أول عرض.',
    'client': 'اسم العميل', 'client_phone': 'هاتف العميل', 'project': 'المشروع / الموقع', 'items': 'البنود',
    'add_item': 'إضافة بند', 'from_library': 'من المكتبة', 'quick_estimate': 'تقدير سريع',
    'desc': 'الوصف', 'unit': 'الوحدة', 'qty': 'الكمية', 'rate': 'السعر', 'discount': 'الخصم %', 'vat': 'الضريبة %',
    'notes': 'ملاحظات', 'valid_days': 'صالح لمدة (أيام)', 'subtotal': 'المجموع', 'total': 'الإجمالي',
    'pdf': 'PDF', 'to_invoice': 'تحويل إلى فاتورة', 'converted': 'تم إنشاء الفاتورة',
    'name': 'اسم الشركة', 'phone': 'الهاتف', 'email': 'البريد الإلكتروني', 'address': 'العنوان', 'tax_no': 'الرقم الضريبي',
    'default_vat': 'الضريبة الافتراضية %', 'terms': 'الشروط المعتادة', 'logo': 'الشعار', 'pick_logo': 'اختر الشعار',
    'remove_logo': 'إزالة الشعار', 'saved': 'تم الحفظ', 'empty_library': 'احفظ البنود التي تستخدمها كثيراً مع أسعارك.',
    'save_to_library': 'حفظ في المكتبة', 'free_left': 'المستندات المجانية المتبقية هذا الشهر', 'generate': 'إضافة البنود',
    'confirm_delete': 'حذف هذا المستند؟',
    'other_currency': 'تُرك السعر 0 لأن هذا البند مسعّر بعملة {code}.',
  },
};

String _n(double v) => NumberFormat('#,##0.##', 'en').format(v);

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

  Future<void> _newQuote() async {
    if (!freeDocs.available && !await requirePro(context, config, bonus: freeDocs.bonus)) return;
    final c = Repo.company();
    final d = QuoteDoc(id: newId(), kind: DocKind.quote, number: Repo.nextNumber(DocKind.quote), date: DateTime.now(), currency: Settings.instance.currency, vatPct: c.vatPct);
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => EditorPage(doc: d, isNew: true)));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final kind = _tab == 0 ? DocKind.quote : DocKind.invoice;
    final docs = Repo.docs().where((d) => d.kind == kind).toList();
    return SiteScaffold(
      config: config,
      actions: [
        IconButton(
          tooltip: tr('library'),
          icon: const Icon(Icons.inventory_2_outlined),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LibraryPage())),
        ),
        IconButton(
          tooltip: tr('company'),
          icon: const Icon(Icons.business_outlined),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CompanyPage())),
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _newQuote,
        icon: const Icon(Icons.add),
        label: Text(tr('new_quote')),
      ),
      body: Column(
        children: [
          if (!Settings.instance.proUnlocked)
            ListTile(
              dense: true,
              leading: const Icon(Icons.info_outline),
              title: Text('${tr('free_left')}: ${(freeDocs.limit - freeDocs.used).clamp(0, freeDocs.limit)}'),
              trailing: TextButton(onPressed: () => showUnlockSheet(context, config).then((_) => setState(() {})), child: Text(tr('full_version'))),
            ),
          Expanded(
            child: docs.isEmpty
                ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(tr('no_docs'), textAlign: TextAlign.center)))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: docs.length,
                    itemBuilder: (context, i) {
                      final d = docs[i];
                      return ListTile(
                        title: Text(d.client.isEmpty ? d.number : '${d.client} · ${d.number}'),
                        subtitle: Text('${localDate(DateFormat.yMMMd, d.date)}${d.project.isEmpty ? '' : ' · ${d.project}'}'),
                        trailing: Text(ltr(moneyText(d.total, d.currency))),
                        onTap: () async {
                          await Navigator.of(context).push(MaterialPageRoute(builder: (_) => EditorPage(doc: d)));
                          setState(() {});
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      bottom: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.request_quote_outlined), label: tr('quotes')),
          NavigationDestination(icon: const Icon(Icons.receipt_long_outlined), label: tr('invoices')),
        ],
      ),
    );
  }
}

class EditorPage extends StatefulWidget {
  const EditorPage({super.key, required this.doc, this.isNew = false});
  final QuoteDoc doc;
  final bool isNew;
  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  QuoteDoc get d => widget.doc;
  bool _counted = false;

  Future<void> _save() async {
    if (widget.isNew && !_counted) {
      _counted = true;
      await freeDocs.use();
    }
    await Repo.saveDoc(d);
  }

  Future<void> _pdf() async {
    await _save();
    final bytes = await buildPdf(d, Repo.company(), watermark: !Settings.instance.proUnlocked);
    await sharePdf(bytes, '${d.number}.pdf');
  }

  Future<void> _toInvoice() async {
    if (!freeDocs.available && !await requirePro(context, config, bonus: freeDocs.bonus)) return;
    final inv = QuoteDoc.fromJson({...d.toJson(), 'id': newId()})
      ..kind = DocKind.invoice
      ..number = Repo.nextNumber(DocKind.invoice)
      ..date = DateTime.now();
    await freeDocs.use();
    await Repo.saveDoc(inv);
    if (!mounted) return;
    showNote(context, tr('converted'));
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => EditorPage(doc: inv)));
  }

  Future<void> _editItem([int? index]) async {
    final item = index == null ? LineItem() : d.items[index];
    final result = await showDialog<LineItem>(context: context, builder: (_) => ItemDialog(item: item, currency: d.currency));
    if (result == null) return;
    setState(() {
      if (index == null) d.items.add(result);
    });
    _save();
  }

  Future<void> _fromLibrary() async {
    final lib = Repo.library();
    final picked = await showModalBottomSheet<LibItem>(
      context: context,
      builder: (_) => lib.isEmpty
          ? Padding(padding: const EdgeInsets.all(24), child: Text(tr('empty_library')))
          : ListView(children: [
              for (final l in lib)
                ListTile(title: Text(l.desc), subtitle: Text(l.unit), trailing: Text(ltr(moneyText(l.rate, l.currency, rate: true))), onTap: () => Navigator.pop(context, l)),
            ]),
    );
    if (picked == null) return;
    final same = picked.currency == d.currency;
    setState(() => d.items.add(LineItem(desc: picked.desc, unit: picked.unit, rate: same ? picked.rate : 0)));
    _save();
    if (!same && mounted) showNote(context, tr('other_currency').replaceAll('{code}', ltr(picked.currency)));
  }

  Future<void> _quickEstimate() async {
    final items = await showModalBottomSheet<List<LineItem>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const QuickEstimateSheet(),
    );
    if (items == null) return;
    setState(() => d.items.addAll(applyLibraryRates(items, Repo.library(), d.currency)));
    _save();
  }

  Widget _text(String label, String value, ValueChanged<String> on, {bool number = false, int lines = 1}) => Padding(
        // Without a key, adding an item gives each box below it the text of
        // the next one.
        key: ValueKey(label),
        padding: const EdgeInsets.only(bottom: 10),
        child: TextFormField(
          initialValue: value,
          maxLines: lines,
          keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : null,
          inputFormatters: number ? numberInput : null,
          textDirection: label == 'client_phone' ? TextDirection.ltr : null,
          decoration: InputDecoration(labelText: tr(label)),
          onChanged: (v) {
            setState(() => on(v));
            _save();
          },
        ),
      );

  @override
  Widget build(BuildContext context) {
    final cur = d.currency;
    return PopScope(
      onPopInvokedWithResult: (_, _) => _save(),
      child: SiteScaffold(
        config: config,
        showSettings: false,
        title: d.number,
        actions: [
          if (d.kind == DocKind.quote)
            IconButton(tooltip: tr('to_invoice'), icon: const Icon(Icons.receipt_long_outlined), onPressed: _toInvoice),
          IconButton(
            tooltip: tr('delete'),
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  content: Text(tr('confirm_delete')),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('cancel'))),
                    FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('delete'))),
                  ],
                ),
              );
              if (ok == true) {
                await Repo.deleteDoc(d.id);
                if (context.mounted) Navigator.of(context).pop();
              }
            },
          ),
        ],
        floatingActionButton: FloatingActionButton.extended(onPressed: _pdf, icon: const Icon(Icons.picture_as_pdf_outlined), label: Text(tr('pdf'))),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            _text('client', d.client, (v) => d.client = v),
            _text('client_phone', d.clientPhone, (v) => d.clientPhone = v),
            _text('project', d.project, (v) => d.project = v),
            CurrencyField(
              value: cur,
              onChanged: (v) {
                setState(() => d.currency = v);
                _save();
              },
            ),
            const SizedBox(height: 10),
            Row(children: [
              Text(tr('items'), style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              PopupMenuButton<int>(
                icon: const Icon(Icons.add_circle_outline),
                onSelected: (v) => [() => _editItem(), _fromLibrary, _quickEstimate][v](),
                itemBuilder: (_) => [
                  PopupMenuItem(value: 0, child: Text(tr('add_item'))),
                  PopupMenuItem(value: 1, child: Text(tr('from_library'))),
                  PopupMenuItem(value: 2, child: Text(tr('quick_estimate'))),
                ],
              ),
            ]),
            for (var i = 0; i < d.items.length; i++)
              Dismissible(
                key: ObjectKey(d.items[i]),
                onDismissed: (_) {
                  setState(() => d.items.removeAt(i));
                  _save();
                },
                child: Card(
                  child: ListTile(
                    title: Text(d.items[i].desc.isEmpty ? '—' : d.items[i].desc),
                    subtitle: Text(ltr('${_n(d.items[i].qty)} ${d.items[i].unit} × ${formatMoney(d.items[i].rate, cur, rate: true)}')),
                    trailing: Text(formatMoney(d.lineTotal(d.items[i]), cur)),
                    onTap: () => _editItem(i).then((_) => setState(() {})),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _text('discount', _n(d.discountPct), (v) => d.discountPct = double.tryParse(v) ?? 0, number: true)),
              const SizedBox(width: 12),
              Expanded(child: _text('vat', _n(d.vatPct), (v) => d.vatPct = double.tryParse(v) ?? 0, number: true)),
            ]),
            if (d.kind == DocKind.quote)
              _text('valid_days', '${d.validDays}', (v) => d.validDays = int.tryParse(v) ?? 15, number: true),
            _text('notes', d.notes, (v) => d.notes = v, lines: 3),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(children: [
                  _totalRow(tr('subtotal'), ltr(moneyText(d.subtotal, cur))),
                  if (d.discountPct > 0) _totalRow(tr('discount'), ltr('- ${moneyText(d.discount, cur)}')),
                  if (d.vatPct > 0) _totalRow(tr('vat'), ltr(moneyText(d.vat, cur))),
                  const Divider(),
                  _totalRow(tr('total'), ltr(moneyText(d.total, cur)), bold: true),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _totalRow(String a, String b, {bool bold = false}) {
    final st = bold ? const TextStyle(fontWeight: FontWeight.bold, fontSize: 16) : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [Expanded(child: Text(a, style: st)), Text(b, style: st)]),
    );
  }
}

class ItemDialog extends StatefulWidget {
  const ItemDialog({super.key, required this.item, required this.currency});
  final LineItem item;
  final String currency;
  @override
  State<ItemDialog> createState() => _ItemDialogState();
}

class _ItemDialogState extends State<ItemDialog> {
  late final _desc = TextEditingController(text: widget.item.desc);
  late final _unit = TextEditingController(text: widget.item.unit);
  late final _qty = TextEditingController(text: editNumber(widget.item.qty));
  late final _rate = TextEditingController(text: editNumber(widget.item.rate));

  @override
  void dispose() {
    for (final c in [_desc, _unit, _qty, _rate]) {
      c.dispose();
    }
    super.dispose();
  }

  void _apply() {
    widget.item
      ..desc = _desc.text.trim()
      ..unit = _unit.text
      ..qty = double.tryParse(_qty.text) ?? 0
      ..rate = double.tryParse(_rate.text) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: _desc, maxLines: 2, decoration: InputDecoration(labelText: tr('desc'))),
          const SizedBox(height: 8),
          TextField(controller: _unit, decoration: InputDecoration(labelText: tr('unit'))),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: TextField(controller: _qty, keyboardType: const TextInputType.numberWithOptions(decimal: true), inputFormatters: numberInput, decoration: InputDecoration(labelText: tr('qty')))),
            const SizedBox(width: 8),
            Expanded(child: TextField(controller: _rate, keyboardType: const TextInputType.numberWithOptions(decimal: true), inputFormatters: numberInput, decoration: InputDecoration(labelText: '${tr('rate')} (${ltr(widget.currency)})'))),
          ]),
        ]),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            if (_desc.text.trim().isEmpty) return;
            _apply();
            final lib = Repo.library()..removeWhere((l) => l.desc == widget.item.desc && l.currency == widget.currency);
            lib.add(LibItem(widget.item.desc, widget.item.unit, widget.item.rate, widget.currency));
            await Repo.saveLibrary(lib);
            if (context.mounted) showNote(context, tr('saved'));
          },
          child: Text(tr('save_to_library')),
        ),
        SaveButton(
          field: _desc,
          onPressed: () {
            _apply();
            Navigator.pop(context, widget.item);
          },
        ),
      ],
    );
  }
}

class QuickEstimateSheet extends StatefulWidget {
  const QuickEstimateSheet({super.key});
  @override
  State<QuickEstimateSheet> createState() => _QuickEstimateSheetState();
}

class _QuickEstimateSheetState extends State<QuickEstimateSheet> {
  int _b = 0;
  final Map<String, double> _v = {};

  @override
  Widget build(BuildContext context) {
    final b = builders[_b];
    for (final i in b.inputs) {
      _v.putIfAbsent(i.$1, () => i.$4);
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('quick_estimate'), style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (var i = 0; i < builders.length; i++)
              ChoiceChip(label: Text(pick(builders[i].en, builders[i].ar)), selected: _b == i, onSelected: (_) => setState(() => _b = i)),
          ]),
          const SizedBox(height: 12),
          for (final i in b.inputs)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TextFormField(
                key: ValueKey('${b.en}${i.$1}'),
                initialValue: _n(_v[i.$1]!).replaceAll(',', ''),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: numberInput,
                decoration: InputDecoration(labelText: pick(i.$2, i.$3)),
                onChanged: (t) => _v[i.$1] = double.tryParse(t) ?? 0,
              ),
            ),
          FilledButton(onPressed: () => Navigator.pop(context, b.build(_v)), child: Text(tr('generate'))),
        ],
      ),
    );
  }
}

class CompanyPage extends StatefulWidget {
  const CompanyPage({super.key});
  @override
  State<CompanyPage> createState() => _CompanyPageState();
}

class _CompanyPageState extends State<CompanyPage> {
  final c = Repo.company();

  Widget _f(String label, String value, ValueChanged<String> on, {bool number = false, int lines = 1}) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextFormField(
          initialValue: value,
          maxLines: lines,
          keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : null,
          inputFormatters: number ? numberInput : null,
          textDirection: ['phone', 'email'].contains(label) ? TextDirection.ltr : null,
          decoration: InputDecoration(labelText: tr(label)),
          onChanged: (v) {
            on(v);
            Repo.saveCompany(c);
          },
        ),
      );

  Future<void> _pickLogo() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 400, maxHeight: 400, imageQuality: 85);
    if (x == null) return;
    final bytes = await x.readAsBytes();
    setState(() => c.logoB64 = base64Encode(bytes));
    await Repo.saveCompany(c);
  }

  @override
  Widget build(BuildContext context) {
    return SiteScaffold(
      config: config,
      showSettings: false,
      title: tr('company'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(children: [
            if (c.logoB64 != null)
              Padding(padding: const EdgeInsetsDirectional.only(end: 12), child: Image.memory(base64Decode(c.logoB64!), width: 64, height: 64)),
            OutlinedButton.icon(onPressed: _pickLogo, icon: const Icon(Icons.image_outlined), label: Text(tr('pick_logo'))),
            if (c.logoB64 != null)
              TextButton(
                onPressed: () {
                  setState(() => c.logoB64 = null);
                  Repo.saveCompany(c);
                },
                child: Text(tr('remove_logo')),
              ),
          ]),
          const SizedBox(height: 12),
          _f('name', c.name, (v) => c.name = v),
          _f('phone', c.phone, (v) => c.phone = v),
          _f('email', c.email, (v) => c.email = v),
          _f('address', c.address, (v) => c.address = v, lines: 2),
          _f('tax_no', c.taxNo, (v) => c.taxNo = v),
          CurrencyField(
            value: appCurrency(context),
            onChanged: (v) => setState(() => Settings.instance.currency = v),
          ),
          const SizedBox(height: 10),
          _f('default_vat', _n(c.vatPct), (v) => c.vatPct = double.tryParse(v) ?? 0, number: true),
          _f('terms', c.terms, (v) => c.terms = v, lines: 4),
        ],
      ),
    );
  }
}

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  List<LibItem> _lib = Repo.library();

  @override
  Widget build(BuildContext context) {
    return SiteScaffold(
      config: config,
      showSettings: false,
      title: tr('library'),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final item = await showDialog<LineItem>(context: context, builder: (_) => ItemDialog(item: LineItem(), currency: Settings.instance.currency));
          if (item == null) return;
          setState(() => _lib = Repo.library()..add(LibItem(item.desc, item.unit, item.rate, Settings.instance.currency)));
          await Repo.saveLibrary(_lib);
        },
        child: const Icon(Icons.add),
      ),
      body: _lib.isEmpty
          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(tr('empty_library'))))
          : ListView(children: [
              for (var i = 0; i < _lib.length; i++)
                Dismissible(
                  key: ObjectKey(_lib[i]),
                  onDismissed: (_) {
                    setState(() => _lib.removeAt(i));
                    Repo.saveLibrary(_lib);
                  },
                  child: ListTile(title: Text(_lib[i].desc), subtitle: Text(_lib[i].unit), trailing: Text(ltr(moneyText(_lib[i].rate, _lib[i].currency, rate: true)))),
                ),
            ]),
    );
  }
}
