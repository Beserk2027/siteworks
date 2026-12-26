import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:site_core/site_core.dart';

import 'main.dart';
import 'model.dart';
import 'report.dart';

const _s = {
  'en': {
    'sites': 'Sites', 'new_site': 'New site', 'site_name': 'Site / project name', 'client': 'Client', 'no_sites': 'Add a site, then write a short diary each day. The weekly client report builds itself.',
    'today': 'Today', 'new_entry': 'Diary entry', 'weather': 'Weather', 'crew': 'Crew on site', 'work': 'Work done today', 'issues': 'Issues and delays',
    'materials': 'Materials needed', 'visitors': 'Visitors and inspections', 'progress': 'Overall progress %', 'photos': 'Photos', 'add_photo': 'Add photo',
    'report': 'Client report', 'this_week': 'Last 7 days', 'this_month': 'This month', 'custom': 'Choose dates', 'no_entries': 'No diary entries yet.',
    'dictate': 'Tip: tap the microphone on your keyboard to dictate.', 'company_name': 'Your company name (on reports)', 'plan': 'SiteBook Pro',
    'plan_desc': 'Unlimited sites, reports for any dates, no footer line.',
  },
  'ar': {
    'sites': 'المواقع', 'new_site': 'موقع جديد', 'site_name': 'اسم الموقع / المشروع', 'client': 'العميل', 'no_sites': 'أضف موقعاً ثم اكتب يومية قصيرة كل يوم. التقرير الأسبوعي للعميل يُبنى تلقائياً.',
    'today': 'اليوم', 'new_entry': 'يومية جديدة', 'weather': 'الطقس', 'crew': 'العمالة في الموقع', 'work': 'الأعمال المنجزة اليوم', 'issues': 'المشاكل والتأخير',
    'materials': 'المواد المطلوبة', 'visitors': 'الزوار والتفتيش', 'progress': 'نسبة الإنجاز الكلية %', 'photos': 'الصور', 'add_photo': 'إضافة صورة',
    'report': 'تقرير العميل', 'this_week': 'آخر 7 أيام', 'this_month': 'هذا الشهر', 'custom': 'اختر التواريخ', 'no_entries': 'لا توجد يوميات بعد.',
    'dictate': 'نصيحة: اضغط على الميكروفون في لوحة المفاتيح للإملاء.', 'company_name': 'اسم شركتك (في التقارير)', 'plan': 'سايت بوك برو',
    'plan_desc': 'مواقع غير محدودة وتقارير لأي فترة ودون سطر التذييل.',
  },
};

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    Strings.register(_s);
  }

  Future<void> _newSite() async {
    final sites = Repo.sites();
    if (sites.length >= freeSites + siteBonus.earned && !await requirePro(context, config, bonus: siteBonus)) return;
    final n = TextEditingController(), c = TextEditingController();
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (x) => AlertDialog(
        title: Text(tr('new_site')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: n, decoration: InputDecoration(labelText: tr('site_name'))),
          const SizedBox(height: 8),
          TextField(controller: c, decoration: InputDecoration(labelText: tr('client'))),
        ]),
        actions: [SaveButton(field: n, onPressed: () => Navigator.pop(x, true))],
      ),
    );
    if (ok != true) return;
    await Repo.saveSites([...sites, Site(id: newId(), name: n.text.trim(), client: c.text.trim())]);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final sites = Repo.sites();
    return SiteScaffold(
      config: config,
      floatingActionButton: FloatingActionButton.extended(onPressed: _newSite, icon: const Icon(Icons.add_business_outlined), label: Text(tr('new_site'))),
      body: ListView(padding: const EdgeInsets.only(bottom: 88), children: [
        if (!Settings.instance.proUnlocked)
          Card(
            margin: const EdgeInsets.all(12),
            child: ListTile(
              leading: const Icon(Icons.workspace_premium_outlined),
              title: Text(tr('plan')),
              subtitle: Text(tr('plan_desc')),
              onTap: () => showUnlockSheet(context, config).then((_) => setState(() {})),
            ),
          ),
        if (sites.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(tr('no_sites'), textAlign: TextAlign.center)),
        for (final s in sites)
          ListTile(
            leading: CircularProgressIndicator(value: s.progress / 100, backgroundColor: Colors.grey.shade300),
            title: Text(s.name),
            subtitle: Text('${s.client} · ${s.progress.toStringAsFixed(0)}%'),
            onTap: () async {
              await Navigator.of(context).push(MaterialPageRoute(builder: (_) => SitePage(site: s)));
              setState(() {});
            },
          ),
      ]),
    );
  }
}

class SitePage extends StatefulWidget {
  const SitePage({super.key, required this.site});
  final Site site;
  @override
  State<SitePage> createState() => _SitePageState();
}

class _SitePageState extends State<SitePage> {
  Site get s => widget.site;

  Future<void> _entry([DiaryEntry? e]) async {
    final entry = e ?? DiaryEntry(id: newId(), siteId: s.id, date: DateTime.now());
    if (e == null) {
      final prev = Repo.diary(s.id);
      if (prev.isNotEmpty) entry.crew = [...prev.first.crew]; // crew rarely changes day to day
    }
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => EntryPage(site: s, entry: entry)));
    setState(() {});
  }

  Future<void> _report() async {
    final pro = Settings.instance.proUnlocked;
    final now = DateTime.now();
    final choice = await showDialog<int>(
      context: context,
      builder: (c) => SimpleDialog(title: Text(tr('report')), children: [
        SimpleDialogOption(onPressed: () => Navigator.pop(c, 0), child: Text(tr('this_week'))),
        SimpleDialogOption(onPressed: () => Navigator.pop(c, 1), child: Text('${tr('this_month')}${pro ? '' : ' (${tr('full_version')})'}')),
        SimpleDialogOption(onPressed: () => Navigator.pop(c, 2), child: Text('${tr('custom')}${pro ? '' : ' (${tr('full_version')})'}')),
      ]),
    );
    if (choice == null || !mounted) return;
    if (choice > 0 && !await requirePro(context, config, bonus: reportBonus)) return;
    DateTime from = now.subtract(const Duration(days: freeReportDays - 1)), to = now;
    if (choice == 1) from = DateTime(now.year, now.month);
    if (choice == 2) {
      if (!mounted) return;
      final r = await showDateRangePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime(2100));
      if (r == null) return;
      from = r.start;
      to = r.end;
    }
    final entries = inRange(Repo.diary(s.id), from, to);
    final bytes = await buildSiteReport(s, entries, from, to, company: Settings.instance.getString('sb_company') ?? '', watermark: !Settings.instance.proUnlocked);
    await sharePdf(bytes, '${s.name}-${DateFormat('yyyyMMdd').format(to)}.pdf');
  }

  @override
  Widget build(BuildContext context) {
    final list = Repo.diary(s.id);
    return SiteScaffold(
      config: config,
      showSettings: false,
      title: s.name,
      actions: [IconButton(tooltip: tr('report'), icon: const Icon(Icons.picture_as_pdf_outlined), onPressed: _report)],
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _entry(), icon: const Icon(Icons.edit_note), label: Text(tr('today'))),
      body: ListView(padding: const EdgeInsets.only(bottom: 88), children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextFormField(
            initialValue: Settings.instance.getString('sb_company') ?? '',
            decoration: InputDecoration(labelText: tr('company_name')),
            onChanged: (v) => Settings.instance.setString('sb_company', v),
          ),
        ),
        if (list.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(tr('no_entries'), textAlign: TextAlign.center)),
        for (final e in list)
          ListTile(
            leading: e.photos.isEmpty
                ? const Icon(Icons.event_note_outlined)
                : ClipRRect(borderRadius: BorderRadius.circular(4), child: Image.memory(base64Decode(e.photos.first), width: 48, height: 48, fit: BoxFit.cover)),
            title: Text(localDate(DateFormat.yMMMEd, e.date)),
            subtitle: Text(e.work.isEmpty ? '—' : e.work, maxLines: 2, overflow: TextOverflow.ellipsis),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.engineering_outlined, size: 18), Text(' ${e.headcount}')]),
            onTap: () => _entry(e),
          ),
      ]),
    );
  }
}

class EntryPage extends StatefulWidget {
  const EntryPage({super.key, required this.site, required this.entry});
  final Site site;
  final DiaryEntry entry;
  @override
  State<EntryPage> createState() => _EntryPageState();
}

class _EntryPageState extends State<EntryPage> {
  DiaryEntry get e => widget.entry;

  Future<void> _save() async {
    await Repo.saveEntry(e);
    if (e.progress != null) {
      final sites = Repo.sites();
      for (final s in sites) {
        if (s.id == widget.site.id) s.progress = e.progress!;
      }
      widget.site.progress = e.progress!;
      await Repo.saveSites(sites);
    }
  }

  Widget _text(String k, String v, ValueChanged<String> on) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextFormField(
          initialValue: v,
          minLines: 2,
          maxLines: 6,
          decoration: InputDecoration(labelText: tr(k)),
          onChanged: (x) {
            on(x);
            _save();
          },
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SiteScaffold(
      config: config,
      showSettings: false,
      title: localDate(DateFormat.yMMMEd, e.date),
      actions: [
        IconButton(
          icon: const Icon(Icons.event),
          onPressed: () async {
            final d = await showDatePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime(2100), initialDate: e.date);
            if (d != null) {
              setState(() => e.date = d);
              _save();
            }
          },
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: () async {
            if (!await confirmDelete(context)) return;
            await Repo.deleteEntry(e.id);
            if (context.mounted) Navigator.pop(context);
          },
        ),
      ],
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(tr('weather'), style: Theme.of(context).textTheme.titleSmall),
        Wrap(spacing: 6, children: [
          for (var i = 0; i < weathers.length; i++)
            ChoiceChip(
              label: Text(pick(weathers[i].$1, weathers[i].$2)),
              selected: e.weather == i,
              onSelected: (_) {
                setState(() => e.weather = i);
                _save();
              },
            ),
        ]),
        const SizedBox(height: 12),
        Text('${tr('crew')}: ${e.headcount}', style: Theme.of(context).textTheme.titleSmall),
        for (var i = 0; i < crewTrades.length; i++)
          Row(children: [
            Expanded(child: Text(pick(crewTrades[i].$1, crewTrades[i].$2))),
            IconButton(
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: e.crew[i] == 0
                  ? null
                  : () {
                      setState(() => e.crew[i]--);
                      _save();
                    },
            ),
            SizedBox(width: 28, child: Text('${e.crew[i]}', textAlign: TextAlign.center)),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () {
                setState(() => e.crew[i]++);
                _save();
              },
            ),
          ]),
        const SizedBox(height: 8),
        Text(tr('dictate'), style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        _text('work', e.work, (v) => e.work = v),
        _text('issues', e.issues, (v) => e.issues = v),
        _text('materials', e.materials, (v) => e.materials = v),
        _text('visitors', e.visitors, (v) => e.visitors = v),
        Text('${tr('progress')}: ${(e.progress ?? widget.site.progress).toStringAsFixed(0)}%'),
        Slider(
          value: (e.progress ?? widget.site.progress).clamp(0, 100),
          max: 100,
          divisions: 100,
          onChanged: (v) => setState(() => e.progress = v),
          onChangeEnd: (_) => _save(),
        ),
        Text(tr('photos'), style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (var i = 0; i < e.photos.length; i++)
            GestureDetector(
              onLongPress: () async {
                if (!await confirmDelete(context)) return;
                setState(() => e.photos.removeAt(i));
                _save();
              },
              child: Image.memory(base64Decode(e.photos[i]), width: 96, height: 96, fit: BoxFit.cover),
            ),
          if (e.photos.length < 6)
            OutlinedButton.icon(
              icon: const Icon(Icons.add_a_photo_outlined),
              label: Text(tr('add_photo')),
              onPressed: () async {
                final x = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1000, imageQuality: 55);
                if (x == null) return;
                final b = base64Encode(await x.readAsBytes());
                setState(() => e.photos.add(b));
                _save();
              },
            ),
        ]),
      ]),
    );
  }
}
