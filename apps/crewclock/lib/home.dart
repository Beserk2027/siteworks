import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:site_core/site_core.dart';

import 'main.dart';
import 'model.dart';

const _s = {
  'en': {
    'today': 'Attendance', 'workers': 'Workers', 'reports': 'Reports', 'rules': 'Pay rules', 'site': 'Site', 'add_site': 'Add site',
    'site_name': 'Site name', 'all_present': 'Mark all present', 'present': 'Present', 'half': 'Half day', 'absent': 'Absent', 'leave': 'Leave',
    'ot': 'Overtime hours', 'add_worker': 'Add worker', 'name': 'Name', 'badge': 'ID / badge no.', 'trade': 'Trade', 'wage': 'Daily wage',
    'phone': 'Phone', 'no_workers': 'Add your crew first. Then mark attendance each day in a few taps.', 'month': 'Month',
    'days': 'Days', 'pay': 'Pay', 'total': 'Total', 'share_csv': 'Share as spreadsheet (CSV)', 'pdf': 'PDF', 'hours_day': 'Normal hours per day',
    'ot_mult': 'Overtime rate (× hourly)', 'off_day': 'Weekly day off', 'off_mult': 'Day-off work rate (×)',
    'all_sites': 'All sites', 'ot_h': 'OT h', 'h': 'h', 'id': 'ID', 'not_marked': 'Not marked', 'inactive': 'Inactive',
  },
  'ar': {
    'today': 'الحضور', 'workers': 'العمال', 'reports': 'التقارير', 'rules': 'قواعد الأجور', 'site': 'الموقع', 'add_site': 'إضافة موقع',
    'site_name': 'اسم الموقع', 'all_present': 'تسجيل حضور الجميع', 'present': 'حاضر', 'half': 'نصف يوم', 'absent': 'غائب', 'leave': 'إجازة',
    'ot': 'ساعات العمل الإضافي', 'add_worker': 'إضافة عامل', 'name': 'الاسم', 'badge': 'رقم الهوية / البطاقة', 'trade': 'المهنة', 'wage': 'الأجر اليومي',
    'phone': 'الهاتف', 'no_workers': 'أضف فريقك أولاً، ثم سجّل الحضور يومياً بضغطات قليلة.', 'month': 'الشهر',
    'days': 'الأيام', 'pay': 'الأجر', 'total': 'الإجمالي', 'share_csv': 'مشاركة كجدول (CSV)', 'pdf': 'PDF', 'hours_day': 'ساعات العمل اليومية',
    'ot_mult': 'معدل الإضافي (× أجر الساعة)', 'off_day': 'يوم الراحة الأسبوعي', 'off_mult': 'معدل العمل يوم الراحة (×)',
    'all_sites': 'كل المواقع', 'ot_h': 'ساعات إضافية', 'h': 'س', 'id': 'الرقم', 'not_marked': 'لم يُسجَّل', 'inactive': 'غير نشط',
  },
};

final _df = DateFormat('yyyy-MM-dd');
String _n(double v) => NumberFormat('#,##0.##').format(v);
const _markColor = {Mark.present: Colors.green, Mark.half: Colors.orange, Mark.absent: Colors.red, Mark.leave: Colors.blueGrey};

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
    final pages = [const AttendanceView(), const WorkersView(), const ReportsView()];
    return SiteScaffold(
      config: config,
      actions: [
        IconButton(
          tooltip: tr('rules'),
          icon: const Icon(Icons.rule),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RulesPage())),
        ),
      ],
      body: pages[_tab],
      bottom: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.how_to_reg_outlined), label: tr('today')),
          NavigationDestination(icon: const Icon(Icons.groups_outlined), label: tr('workers')),
          NavigationDestination(icon: const Icon(Icons.summarize_outlined), label: tr('reports')),
        ],
      ),
    );
  }
}

class AttendanceView extends StatefulWidget {
  const AttendanceView({super.key});
  @override
  State<AttendanceView> createState() => _AttendanceViewState();
}

class _AttendanceViewState extends State<AttendanceView> {
  DateTime _day = DateTime.now();
  String _site = Settings.instance.getString('cc_last_site') ?? '';
  final List<Entry> _entries = Repo.entries();

  String get _date => _df.format(_day);
  Entry? _entry(String wid) {
    for (final e in _entries) {
      if (e.date == _date && e.workerId == wid) return e;
    }
    return null;
  }

  Future<void> _set(String wid, Mark m, {double? ot}) async {
    final e = _entry(wid) ?? (Entry(date: _date, workerId: wid)..site = _site);
    if (!_entries.contains(e)) _entries.add(e);
    e
      ..mark = m
      ..site = _site;
    if (ot != null) e.ot = ot;
    await Repo.saveEntries(_entries);
    setState(() {});
  }

  Future<void> _addSite() async {
    final c = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (x) => AlertDialog(
        title: Text(tr('add_site')),
        content: TextField(controller: c, decoration: InputDecoration(labelText: tr('site_name'))),
        actions: [FilledButton(onPressed: () => Navigator.pop(x, c.text.trim()), child: Text(tr('save')))],
      ),
    );
    if (name == null || name.isEmpty) return;
    await Repo.saveSites({...Repo.sites(), name}.toList());
    setState(() => _site = name);
    Settings.instance.setString('cc_last_site', name);
  }

  @override
  Widget build(BuildContext context) {
    final workers = Repo.workers().where((w) => w.active).toList();
    final sites = Repo.sites();
    if (workers.isEmpty) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(tr('no_workers'), textAlign: TextAlign.center)));
    final labels = {Mark.present: tr('present'), Mark.half: tr('half'), Mark.absent: tr('absent'), Mark.leave: tr('leave')};
    return Column(children: [
      Row(children: [
        IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => setState(() => _day = _day.subtract(const Duration(days: 1)))),
        Expanded(
          child: TextButton(
            onPressed: () async {
              final d = await showDatePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime(2100), initialDate: _day);
              if (d != null) setState(() => _day = d);
            },
            child: Text(localDate(DateFormat.yMMMEd, _day)),
          ),
        ),
        IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => setState(() => _day = _day.add(const Duration(days: 1)))),
      ]),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              key: ValueKey(sites.join() + _site),
              initialValue: sites.contains(_site) ? _site : null,
              decoration: InputDecoration(labelText: tr('site')),
              items: [for (final s in sites) DropdownMenuItem(value: s, child: Text(s))],
              onChanged: (v) {
                setState(() => _site = v ?? '');
                Settings.instance.setString('cc_last_site', _site);
              },
            ),
          ),
          IconButton(tooltip: tr('add_site'), icon: const Icon(Icons.add_location_alt_outlined), onPressed: _addSite),
        ]),
      ),
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: TextButton.icon(
          icon: const Icon(Icons.done_all),
          label: Text(tr('all_present')),
          onPressed: () async {
            for (final w in workers) {
              if (_entry(w.id) == null) await _set(w.id, Mark.present);
            }
          },
        ),
      ),
      Expanded(
        child: ListView(children: [
          for (final w in workers)
            Builder(builder: (context) {
              final e = _entry(w.id);
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: e == null ? Colors.grey.shade300 : _markColor[e.mark],
                  foregroundColor: Colors.white,
                  child: Text(w.name.isEmpty ? '?' : w.name.characters.first),
                ),
                title: Text(w.name),
                subtitle: Text([
                  e == null ? tr('not_marked') : labels[e.mark]!,
                  if (e != null && e.ot > 0) '+${_n(e.ot)} ${tr('h')}',
                  if (e != null && e.site.isNotEmpty && e.site != _site) e.site,
                ].join(' · ')),
                trailing: PopupMenuButton<Object>(
                  onSelected: (v) async {
                    if (v is Mark) {
                      _set(w.id, v);
                    } else {
                      final c = TextEditingController(text: e == null ? '' : _n(e.ot));
                      final h = await showDialog<double>(
                        context: context,
                        builder: (x) => AlertDialog(
                          content: TextField(
                            controller: c,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: numberInput,
                            decoration: InputDecoration(labelText: tr('ot')),
                          ),
                          actions: [FilledButton(onPressed: () => Navigator.pop(x, double.tryParse(c.text) ?? 0), child: Text(tr('save')))],
                        ),
                      );
                      if (h != null) _set(w.id, e?.mark ?? Mark.present, ot: h);
                    }
                  },
                  itemBuilder: (_) => [
                    for (final m in Mark.values) PopupMenuItem(value: m, child: Text(labels[m]!)),
                    PopupMenuItem(value: 'ot', child: Text(tr('ot'))),
                  ],
                ),
                onTap: () => _set(w.id, e?.mark == Mark.present ? Mark.absent : Mark.present),
              );
            }),
        ]),
      ),
    ]);
  }
}

class WorkersView extends StatefulWidget {
  const WorkersView({super.key});
  @override
  State<WorkersView> createState() => _WorkersViewState();
}

class _WorkersViewState extends State<WorkersView> {
  final List<Worker> _w = Repo.workers();

  Future<void> _edit(Worker? w) async {
    if (w == null && _w.length >= freeWorkers + workerBonus.earned && !await requirePro(context, config, bonus: workerBonus)) return;
    final x = w ?? Worker(id: newId());
    final f = {
      'name': TextEditingController(text: x.name),
      'badge': TextEditingController(text: x.badge),
      'trade': TextEditingController(text: x.trade),
      'wage': TextEditingController(text: x.dailyWage == 0 ? '' : editNumber(x.dailyWage)),
      'phone': TextEditingController(text: x.phone),
    };
    var active = x.active;
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              for (final k in f.keys)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TextField(
                    controller: f[k],
                    keyboardType: switch (k) { 'wage' => const TextInputType.numberWithOptions(decimal: true), 'phone' => TextInputType.phone, _ => null },
                    inputFormatters: k == 'wage' ? numberInput : null,
                    textDirection: k == 'phone' ? TextDirection.ltr : null,
                    decoration: InputDecoration(labelText: k == 'wage' ? '${tr(k)} (${ltr(Settings.instance.currency)})' : tr(k)),
                  ),
                ),
              if (w != null)
                SwitchListTile(value: !active, title: Text(tr('inactive')), onChanged: (v) => set(() => active = !v)),
            ]),
          ),
          actions: [SaveButton(field: f['name']!, onPressed: () => Navigator.pop(c, true))],
        ),
      ),
    );
    if (ok != true) return;
    x
      ..name = f['name']!.text.trim()
      ..badge = f['badge']!.text
      ..trade = f['trade']!.text
      ..dailyWage = double.tryParse(f['wage']!.text) ?? 0
      ..phone = f['phone']!.text
      ..active = active;
    if (w == null) _w.add(x);
    await Repo.saveWorkers(_w);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final cur = appCurrency(context);
    return Stack(children: [
      ListView(padding: const EdgeInsets.only(bottom: 88), children: [
        for (final w in _w)
          ListTile(
            title: Text(w.name),
            subtitle: Text([w.trade, w.badge, if (!w.active) tr('inactive')].where((s) => s.isNotEmpty).join(' · ')),
            trailing: Text(ltr(moneyText(w.dailyWage, cur, rate: true))),
            onTap: () => _edit(w),
          ),
      ]),
      PositionedDirectional(
        end: 16,
        bottom: 16,
        child: FloatingActionButton.extended(onPressed: () => _edit(null), icon: const Icon(Icons.person_add_alt), label: Text(tr('add_worker'))),
      ),
    ]);
  }
}

class ReportsView extends StatefulWidget {
  const ReportsView({super.key});
  @override
  State<ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<ReportsView> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  String? _site;

  (String, String) get _range {
    final end = DateTime(_month.year, _month.month + 1, 0);
    return (_df.format(_month), _df.format(end));
  }

  List<List<String>> _rows(Map<String, Summary> s, List<Worker> ws) => [
        for (final w in ws)
          if (s[w.id] != null) [w.name, w.badge, _n(s[w.id]!.days), '${s[w.id]!.absent}', '${s[w.id]!.leave}', _n(s[w.id]!.ot), formatMoney(s[w.id]!.pay, Settings.instance.currency).replaceAll(',', '')],
      ];

  @override
  Widget build(BuildContext context) {
    final ws = Repo.workers();
    final r = Repo.rules();
    final cur = appCurrency(context);
    final (from, to) = _range;
    final sum = summarize(Repo.entries(), ws, r, from, to, site: _site);
    final total = sum.values.fold<double>(0, (a, b) => a + roundMoney(b.pay, cur));
    final rows = _rows(sum, ws);
    final header = [for (final k in ['name', 'id', 'days', 'absent', 'leave', 'ot_h', 'pay']) k == 'pay' ? '${tr(k)} ($cur)' : tr(k)];
    final title = '${localDate(DateFormat.yMMMM, _month)}${_site == null ? '' : ' · $_site'}';
    return ListView(padding: const EdgeInsets.all(12), children: [
      Row(children: [
        IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1))),
        Expanded(child: Text(localDate(DateFormat.yMMMM, _month), textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium)),
        IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1))),
      ]),
      DropdownButtonFormField<String?>(
        initialValue: _site,
        decoration: InputDecoration(labelText: tr('site')),
        items: [DropdownMenuItem(value: null, child: Text(tr('all_sites'))), for (final s in Repo.sites()) DropdownMenuItem(value: s, child: Text(s))],
        onChanged: (v) => setState(() => _site = v),
      ),
      const SizedBox(height: 8),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: [for (final h in header) DataColumn(label: Text(h))],
          rows: [for (final row in rows) DataRow(cells: [for (final c in row) DataCell(Text(c))])],
        ),
      ),
      ListTile(title: Text(tr('total')), trailing: Text(ltr(moneyText(total, cur)), style: Theme.of(context).textTheme.titleMedium)),
      OverflowBar(alignment: MainAxisAlignment.center, children: [
        TextButton.icon(
          icon: const Icon(Icons.table_view_outlined),
          label: Text(tr('share_csv')),
          onPressed: () => shareText([header, ...rows].map((r) => r.map((c) => '"${c.replaceAll('"', '""')}"').join(',')).join('\n'), subject: title),
        ),
        TextButton.icon(
          icon: const Icon(Icons.picture_as_pdf_outlined),
          label: Text(tr('pdf')),
          onPressed: () async {
            final theme = await PdfFonts.theme();
            const small = pw.TextStyle(fontSize: 8), cell = pw.TextStyle(fontSize: 9);
            const heads = [('Name', 'الاسم'), ('ID', 'الرقم'), ('Days', 'الأيام'), ('Absent', 'غياب'), ('Leave', 'إجازة'), ('OT hours', 'ساعات إضافية')];
            const rulesEn = 'Rules: {h} h/day, overtime ×{ot}, day off ×{off}', rulesAr = 'القواعد: {h} ساعات يومياً، الإضافي ×{ot}، يوم الراحة ×{off}';
            final values = {'h': _n(r.hoursPerDay), 'ot': _n(r.otMultiplier), 'off': _n(r.offDayMultiplier)};
            String fill(String t) => values.entries.fold(t, (a, e) => a.replaceAll('{${e.key}}', e.value));
            final bytes = await buildPdfBytes(() => pw.Document(theme: theme)..addPage(pw.MultiPage(build: (_) => [
                  pw.Header(child: pdfText('${pdfPair('Attendance and wages', 'الحضور والأجور', separator: '  ·  ')}  ·  $title', style: const pw.TextStyle(fontSize: 15))),
                  pw.TableHelper.fromTextArray(
                    headers: [
                      for (final (en, ar) in heads) pdfText(pdfPair(en, ar, separator: '\n'), style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                      pdfText(pdfPair('Pay', 'الأجر', separator: ' ($cur)\n'), style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                    ],
                    data: [for (final row in rows) [for (final c in row) pdfText(c, style: cell)]],
                  ),
                  pw.SizedBox(height: 8),
                  pdfText('${pdfPair('Total', 'الإجمالي')}: ${moneyText(total, cur)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pdfText(fill(rulesEn), style: small),
                  pdfText(fill(Strings.isEnglish ? rulesAr : pick(rulesEn, rulesAr)), style: small),
                ])));
            await sharePdf(bytes, 'attendance-$from.pdf');
          },
        ),
      ]),
    ]);
  }
}

class RulesPage extends StatefulWidget {
  const RulesPage({super.key});
  @override
  State<RulesPage> createState() => _RulesPageState();
}

class _RulesPageState extends State<RulesPage> {
  final r = Repo.rules();

  Widget _num(String label, double v, ValueChanged<double> on) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextFormField(
          initialValue: _n(v),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: numberInput,
          decoration: InputDecoration(labelText: tr(label)),
          onChanged: (t) {
            on(double.tryParse(t) ?? v);
            Repo.saveRules(r);
          },
        ),
      );

  @override
  Widget build(BuildContext context) {
    final days = List.generate(7, (i) => localDate(DateFormat.EEEE, DateTime(2024, 1, 1 + i)));
    return SiteScaffold(
      config: config,
      showSettings: false,
      title: tr('rules'),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _num('hours_day', r.hoursPerDay, (v) => r.hoursPerDay = v),
        _num('ot_mult', r.otMultiplier, (v) => r.otMultiplier = v),
        DropdownButtonFormField<int>(
          initialValue: r.offDay,
          decoration: InputDecoration(labelText: tr('off_day')),
          items: [for (var i = 0; i < 7; i++) DropdownMenuItem(value: i + 1, child: Text(days[i]))],
          onChanged: (v) {
            r.offDay = v ?? r.offDay;
            Repo.saveRules(r);
          },
        ),
        const SizedBox(height: 10),
        _num('off_mult', r.offDayMultiplier, (v) => r.offDayMultiplier = v),
        CurrencyField(
          value: Settings.instance.currency,
          onChanged: (v) => setState(() => Settings.instance.currency = v),
        ),
      ]),
    );
  }
}
