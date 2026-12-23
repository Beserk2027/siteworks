import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:site_core/site_core.dart';

import 'content.dart';
import 'main.dart';

const _s = {
  'en': {
    'talk_tab': 'Toolbox talk', 'check_tab': 'Checklists', 'report_tab': 'Incidents', 'todays_talk': "Today's talk",
    'attendees': 'Attendees (one name per line)', 'presenter': 'Presented by', 'site': 'Site', 'sign_pdf': 'Attendance sheet PDF',
    'other_talks': 'All talks', 'yes': 'OK', 'no': 'Not OK', 'na': 'N/A', 'inspector': 'Inspected by', 'finish': 'Save and share PDF',
    'history': 'Saved records', 'new_report': 'New report', 'type': 'Type', 'near_miss': 'Near miss', 'incident': 'Incident',
    'unsafe': 'Unsafe condition', 'what': 'What happened?', 'where': 'Where?', 'action': 'Immediate action taken', 'photo': 'Add photo',
    'reported_by': 'Reported by', 'no_records': 'Nothing saved yet.', 'disclaimer': 'General guidance only. Follow your site rules, permits and local law.',
  },
  'ar': {
    'talk_tab': 'حديث السلامة', 'check_tab': 'قوائم الفحص', 'report_tab': 'الحوادث', 'todays_talk': 'حديث اليوم',
    'attendees': 'الحضور (اسم في كل سطر)', 'presenter': 'المقدم', 'site': 'الموقع', 'sign_pdf': 'كشف الحضور PDF',
    'other_talks': 'كل المواضيع', 'yes': 'سليم', 'no': 'غير سليم', 'na': 'لا ينطبق', 'inspector': 'الفاحص', 'finish': 'حفظ ومشاركة PDF',
    'history': 'السجلات المحفوظة', 'new_report': 'بلاغ جديد', 'type': 'النوع', 'near_miss': 'حادث وشيك', 'incident': 'حادث',
    'unsafe': 'وضع غير آمن', 'what': 'ماذا حدث؟', 'where': 'أين؟', 'action': 'الإجراء الفوري المتخذ', 'photo': 'إضافة صورة',
    'reported_by': 'المبلّغ', 'no_records': 'لا يوجد شيء محفوظ بعد.', 'disclaimer': 'إرشادات عامة فقط. اتبع قواعد موقعك والتصاريح والأنظمة المحلية.',
  },
};

const _records = JsonStore('ss_records');
String _now() => DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());

/// The part of a saved bilingual title that matches the app language.
String recordTitle(String title) {
  final cut = title.indexOf(' / ');
  if (cut < 0) return title;
  return Strings.isEnglish ? title.substring(0, cut) : title.substring(cut + 3);
}

/// English title, then the same in the chosen language (Arabic for English).
String _pairTitle(String kindEn, String kindAr, String en, String ar) =>
    '$kindEn: $en / ${Strings.isEnglish ? '$kindAr: $ar' : '${pick(kindEn, kindAr)}: ${pick(en, ar)}'}';

const _answers = [('OK', 'سليم'), ('NOT OK', 'غير سليم'), ('N/A', 'لا ينطبق')];

Future<void> _saveRecord(String kind, String title, List<String> lines) async {
  final all = _records.load()..insert(0, {'k': kind, 't': title, 'l': lines, 'd': DateTime.now().toIso8601String()});
  await _records.save(all.take(200).toList());
}

Future<void> _pdf(String title, List<String> lines, {List<String> photos = const [], List<String> signNames = const []}) async {
  final theme = await PdfFonts.theme();
  final bytes = await buildPdfBytes(() => pw.Document(theme: theme)..addPage(pw.MultiPage(build: (_) => [
        pw.Header(child: pdfText(title, style: const pw.TextStyle(fontSize: 15))),
        for (final l in lines) pdfText(l),
        for (final p in photos) pw.Padding(padding: const pw.EdgeInsets.only(top: 8), child: pw.Image(pw.MemoryImage(base64Decode(p)), height: 200)),
        if (signNames.isNotEmpty) ...[
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: [
              '#',
              for (final (en, ar) in const [('Name', 'الاسم'), ('Signature', 'التوقيع')])
                pdfText(pdfPair(en, ar), style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ],
            data: [for (var i = 0; i < signNames.length; i++) ['${i + 1}', pdfText(signNames[i]), '']],
            cellHeight: 22,
          ),
        ],
        pw.SizedBox(height: 16),
        pdfText(tr('disclaimer'), style: const pw.TextStyle(fontSize: 8)),
      ])));
  await sharePdf(bytes, '${title.split(' / ').first.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-')}.pdf');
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
    const pages = [TalkView(), ChecklistsView(), ReportsView()];
    return SiteScaffold(
      config: config,
      body: pages[_tab],
      bottom: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.record_voice_over_outlined), label: tr('talk_tab')),
          NavigationDestination(icon: const Icon(Icons.fact_check_outlined), label: tr('check_tab')),
          NavigationDestination(icon: const Icon(Icons.report_outlined), label: tr('report_tab')),
        ],
      ),
    );
  }
}

class TalkView extends StatefulWidget {
  const TalkView({super.key});
  @override
  State<TalkView> createState() => _TalkViewState();
}

class _TalkViewState extends State<TalkView> {
  late Talk _talk = talkFor(DateTime.now());
  final _names = TextEditingController(text: Settings.instance.getString('ss_names') ?? '');
  final _presenter = TextEditingController(text: Settings.instance.getString('ss_presenter') ?? '');
  final _site = TextEditingController(text: Settings.instance.getString('ss_site') ?? '');

  @override
  void dispose() {
    _names.dispose();
    _presenter.dispose();
    _site.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(tr('todays_talk'), style: t.labelLarge),
      Text(pick(_talk.en, _talk.ar), style: t.headlineSmall),
      const SizedBox(height: 8),
      for (final p in _talk.points)
        ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.check_circle_outline), title: Text(pick(p.$1, p.$2))),
      const SizedBox(height: 8),
      TextField(controller: _site, decoration: InputDecoration(labelText: tr('site'))),
      const SizedBox(height: 8),
      TextField(controller: _presenter, decoration: InputDecoration(labelText: tr('presenter'))),
      const SizedBox(height: 8),
      TextField(controller: _names, maxLines: 6, decoration: InputDecoration(labelText: tr('attendees'))),
      const SizedBox(height: 8),
      FilledButton.icon(
        icon: const Icon(Icons.picture_as_pdf_outlined),
        label: Text(tr('sign_pdf')),
        onPressed: () async {
          final s = Settings.instance;
          await s.setString('ss_names', _names.text);
          await s.setString('ss_presenter', _presenter.text);
          await s.setString('ss_site', _site.text);
          final names = _names.text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
          final lines = [
            '${tr('site')}: ${_site.text}', '${tr('presenter')}: ${_presenter.text}', _now(), '',
            for (final p in _talk.points) '• ${pdfPair(p.$1, p.$2, separator: '\n  ')}',
          ];
          final title = _pairTitle('Toolbox talk', 'حديث السلامة', _talk.en, _talk.ar);
          await _saveRecord('talk', title, lines);
          await _pdf(title, lines, signNames: names);
        },
      ),
      const Divider(height: 32),
      Text(tr('other_talks'), style: t.titleMedium),
      for (final x in talks)
        ListTile(
          title: Text(pick(x.en, x.ar)),
          selected: identical(x, _talk),
          onTap: () => setState(() => _talk = x),
        ),
      Text(tr('disclaimer'), style: t.bodySmall),
    ]);
  }
}

class ChecklistsView extends StatelessWidget {
  const ChecklistsView({super.key});
  @override
  Widget build(BuildContext context) {
    final recs = _records.load().where((r) => r['k'] == 'check').take(10).toList();
    return ListView(children: [
      for (final c in checklists)
        ListTile(
          leading: const Icon(Icons.checklist),
          title: Text(pick(c.en, c.ar)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChecklistPage(list: c))),
        ),
      if (recs.isNotEmpty) ...[
        Padding(padding: const EdgeInsets.all(16), child: Text(tr('history'), style: Theme.of(context).textTheme.titleMedium)),
        for (final r in recs)
          ListTile(
            dense: true,
            title: Text(recordTitle(r['t'] as String)),
            subtitle: Text(localDate(DateFormat.yMMMd, DateTime.parse(r['d'] as String), time: true)),
            onTap: () => _pdf(r['t'] as String, (r['l'] as List).cast<String>()),
          ),
      ],
    ]);
  }
}

class ChecklistPage extends StatefulWidget {
  const ChecklistPage({super.key, required this.list});
  final Checklist list;
  @override
  State<ChecklistPage> createState() => _ChecklistPageState();
}

class _ChecklistPageState extends State<ChecklistPage> {
  late final List<int?> _a = List.filled(widget.list.items.length, null); // 0 ok, 1 not ok, 2 n/a
  final _inspector = TextEditingController(text: Settings.instance.getString('ss_presenter') ?? '');
  final _site = TextEditingController(text: Settings.instance.getString('ss_site') ?? '');

  @override
  Widget build(BuildContext context) {
    final labels = [tr('yes'), tr('no'), tr('na')];
    return SiteScaffold(
      config: config,
      showSettings: false,
      title: pick(widget.list.en, widget.list.ar),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        for (var i = 0; i < widget.list.items.length; i++)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(pick(widget.list.items[i].$1, widget.list.items[i].$2)),
                const SizedBox(height: 6),
                SegmentedButton<int>(
                  emptySelectionAllowed: true,
                  segments: [for (var k = 0; k < 3; k++) ButtonSegment(value: k, label: Text(labels[k]))],
                  selected: {if (_a[i] != null) _a[i]!},
                  onSelectionChanged: (v) => setState(() => _a[i] = v.isEmpty ? null : v.first),
                ),
              ]),
            ),
          ),
        TextField(controller: _site, decoration: InputDecoration(labelText: tr('site'))),
        const SizedBox(height: 8),
        TextField(controller: _inspector, decoration: InputDecoration(labelText: tr('inspector'))),
        const SizedBox(height: 12),
        FilledButton.icon(
          icon: const Icon(Icons.picture_as_pdf_outlined),
          label: Text(tr('finish')),
          onPressed: () async {
            final lines = [
              '${tr('site')}: ${_site.text}', '${tr('inspector')}: ${_inspector.text}', _now(), '',
              for (var i = 0; i < _a.length; i++) '[${_a[i] == null ? '-' : pdfPair(_answers[_a[i]!].$1, _answers[_a[i]!].$2)}] ${pdfPair(widget.list.items[i].$1, widget.list.items[i].$2)}',
            ];
            final title = _pairTitle('Checklist', 'قائمة فحص', widget.list.en, widget.list.ar);
            await _saveRecord('check', title, lines);
            await _pdf(title, lines);
          },
        ),
      ]),
    );
  }
}

class ReportsView extends StatefulWidget {
  const ReportsView({super.key});
  @override
  State<ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<ReportsView> {
  @override
  Widget build(BuildContext context) {
    final recs = _records.load().where((r) => r['k'] == 'report').toList();
    return Stack(children: [
      recs.isEmpty
          ? Center(child: Text(tr('no_records')))
          : ListView(padding: const EdgeInsets.only(bottom: 88), children: [
              for (final r in recs)
                ListTile(
                  title: Text(recordTitle(r['t'] as String)),
                  subtitle: Text(localDate(DateFormat.yMMMd, DateTime.parse(r['d'] as String), time: true)),
                  onTap: () => _pdf(r['t'] as String, (r['l'] as List).cast<String>()),
                ),
            ]),
      PositionedDirectional(
        end: 16,
        bottom: 16,
        child: FloatingActionButton.extended(
          icon: const Icon(Icons.add),
          label: Text(tr('new_report')),
          onPressed: () async {
            await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReportPage()));
            setState(() {});
          },
        ),
      ),
    ]);
  }
}

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});
  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  int _type = 0;
  final _f = {for (final k in ['what', 'where', 'action', 'reported_by']) k: TextEditingController()};
  final List<String> _photos = [];

  @override
  Widget build(BuildContext context) {
    final types = ['near_miss', 'incident', 'unsafe'];
    return SiteScaffold(
      config: config,
      showSettings: false,
      title: tr('new_report'),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        SegmentedButton<int>(
          segments: [for (var i = 0; i < 3; i++) ButtonSegment(value: i, label: Text(tr(types[i])))],
          selected: {_type},
          onSelectionChanged: (v) => setState(() => _type = v.first),
        ),
        const SizedBox(height: 12),
        for (final k in _f.keys)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TextField(controller: _f[k], maxLines: k == 'what' || k == 'action' ? 3 : 1, decoration: InputDecoration(labelText: tr(k))),
          ),
        Wrap(spacing: 8, children: [
          for (final p in _photos) Image.memory(base64Decode(p), width: 90, height: 90, fit: BoxFit.cover),
          OutlinedButton.icon(
            icon: const Icon(Icons.add_a_photo_outlined),
            label: Text(tr('photo')),
            onPressed: () async {
              final x = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 900, imageQuality: 60);
              if (x != null) {
                final b = base64Encode(await x.readAsBytes());
                setState(() => _photos.add(b));
              }
            },
          ),
        ]),
        const SizedBox(height: 16),
        ValueListenableBuilder(
          valueListenable: _f['what']!,
          builder: (context, what, _) => FilledButton.icon(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: Text(tr('finish')),
            onPressed: what.text.trim().isEmpty ? null : _finish,
          ),
        ),
      ]),
    );
  }

  Future<void> _finish() async {
    const kinds = [('Near miss report', 'بلاغ حادث وشيك'), ('Incident report', 'بلاغ حادث'), ('Unsafe condition report', 'بلاغ وضع غير آمن')];
    final place = _f['where']!.text.trim();
    final at = place.isEmpty ? '' : ': $place';
    final lines = [_now(), for (final k in _f.keys) '${tr(k)}: ${_f[k]!.text}'];
    final title = '${kinds[_type].$1}$at / ${Strings.isEnglish ? kinds[_type].$2 : pick(kinds[_type].$1, kinds[_type].$2)}$at';
    await _saveRecord('report', title, lines);
    await _pdf(title, lines, photos: _photos);
    if (mounted) Navigator.of(context).pop();
  }
}
