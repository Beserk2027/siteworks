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
    'projects': 'Projects', 'new_project': 'New project', 'project_name': 'Project name', 'client': 'Client',
    'no_projects': 'Create a project, add the floor plan, then log each defect with a photo.',
    'plan': 'Floor plan', 'add_plan': 'Add floor plan photo', 'tap_pin': 'Tap the plan to place this item',
    'new_item': 'New item', 'title': 'What is wrong?', 'location': 'Location (room, level)', 'trade': 'Trade',
    'priority': 'Priority', 'status': 'Status', 'notes': 'Notes', 'photo': 'Add photo', 'camera': 'Camera', 'gallery': 'Gallery',
    'report': 'Report PDF', 'report_open': 'Open items only', 'report_all': 'All items', 'due': 'Due date',
    'suggested': 'Suggested trade', 'all': 'All', 'pin': 'Place on plan', 'no_items': 'No items yet. Tap + to log the first one.',
  },
  'ar': {
    'projects': 'المشاريع', 'new_project': 'مشروع جديد', 'project_name': 'اسم المشروع', 'client': 'العميل',
    'no_projects': 'أنشئ مشروعاً وأضف المخطط ثم سجّل كل ملاحظة مع صورة.',
    'plan': 'المخطط', 'add_plan': 'إضافة صورة المخطط', 'tap_pin': 'اضغط على المخطط لتحديد موقع الملاحظة',
    'new_item': 'ملاحظة جديدة', 'title': 'ما المشكلة؟', 'location': 'الموقع (غرفة، طابق)', 'trade': 'التخصص',
    'priority': 'الأولوية', 'status': 'الحالة', 'notes': 'ملاحظات', 'photo': 'إضافة صورة', 'camera': 'الكاميرا', 'gallery': 'المعرض',
    'report': 'تقرير PDF', 'report_open': 'الملاحظات المفتوحة فقط', 'report_all': 'كل الملاحظات', 'due': 'تاريخ الاستحقاق',
    'suggested': 'التخصص المقترح', 'all': 'الكل', 'pin': 'تحديد على المخطط', 'no_items': 'لا توجد ملاحظات بعد. اضغط + لتسجيل أول ملاحظة.',
  },
};

String _st(Status s) => Strings.isArabic ? statusAr[s]! : statusEn[s]!;
Color _stColor(Status s) => switch (s) { Status.open => Colors.red, Status.progress => Colors.orange, Status.closed => Colors.green };

Future<String?> pickPhoto(BuildContext context, {int max = 900}) async {
  final src = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (c) => SafeArea(
      child: Wrap(children: [
        ListTile(leading: const Icon(Icons.photo_camera_outlined), title: Text(tr('camera')), onTap: () => Navigator.pop(c, ImageSource.camera)),
        ListTile(leading: const Icon(Icons.photo_library_outlined), title: Text(tr('gallery')), onTap: () => Navigator.pop(c, ImageSource.gallery)),
      ]),
    ),
  );
  if (src == null) return null;
  final x = await ImagePicker().pickImage(source: src, maxWidth: max.toDouble(), maxHeight: max.toDouble(), imageQuality: 60);
  if (x == null) return null;
  return base64Encode(await x.readAsBytes());
}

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

  Future<void> _new() async {
    if (Repo.all().length >= freeProjects && !await requirePro(context, config)) return;
    final p = Project(id: newId());
    final name = TextEditingController(), client = TextEditingController();
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('new_project')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, decoration: InputDecoration(labelText: tr('project_name'))),
          const SizedBox(height: 8),
          TextField(controller: client, decoration: InputDecoration(labelText: tr('client'))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('save'))),
        ],
      ),
    );
    if (ok != true) return;
    p
      ..name = name.text
      ..client = client.text;
    await Repo.save(p);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final list = Repo.all();
    return SiteScaffold(
      config: config,
      floatingActionButton: FloatingActionButton.extended(onPressed: _new, icon: const Icon(Icons.add), label: Text(tr('new_project'))),
      body: list.isEmpty
          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(tr('no_projects'), textAlign: TextAlign.center)))
          : ListView(padding: const EdgeInsets.only(bottom: 88), children: [
              for (final p in list)
                ListTile(
                  leading: const Icon(Icons.apartment_outlined),
                  title: Text(p.name.isEmpty ? '—' : p.name),
                  subtitle: Text('${p.client}  ·  ${_st(Status.open)} ${p.count(Status.open)} · ${_st(Status.closed)} ${p.count(Status.closed)}'),
                  onTap: () async {
                    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProjectPage(projectId: p.id)));
                    setState(() {});
                  },
                  onLongPress: () async {
                    if (!await confirmDelete(context)) return;
                    await Repo.delete(p.id);
                    setState(() {});
                  },
                ),
            ]),
    );
  }
}

class ProjectPage extends StatefulWidget {
  const ProjectPage({super.key, required this.projectId});
  final String projectId;
  @override
  State<ProjectPage> createState() => _ProjectPageState();
}

class _ProjectPageState extends State<ProjectPage> {
  late Project p = Repo.all().firstWhere((x) => x.id == widget.projectId);
  Status? _filter;

  Future<void> _save() => Repo.save(p);

  Future<void> _report() async {
    final openOnly = await showDialog<bool>(
      context: context,
      builder: (c) => SimpleDialog(children: [
        SimpleDialogOption(onPressed: () => Navigator.pop(c, true), child: Text(tr('report_open'))),
        SimpleDialogOption(onPressed: () => Navigator.pop(c, false), child: Text(tr('report_all'))),
      ]),
    );
    if (openOnly == null) return;
    await sharePdf(await buildReport(p, openOnly: openOnly), '${p.name.isEmpty ? 'report' : p.name}.pdf');
  }

  Future<void> _edit(Defect? d) async {
    if (d == null && p.defects.length >= freeDefects && !Settings.instance.proUnlocked) {
      if (!await requirePro(context, config)) return;
    }
    final item = d ?? Defect(id: newId());
    if (!mounted) return;
    final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => DefectPage(project: p, defect: item)));
    if (saved == true && d == null) p.defects.add(item);
    await _save();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final items = p.defects.where((d) => _filter == null || d.status == _filter).toList();
    return SiteScaffold(
      config: config,
      showSettings: false,
      title: p.name,
      actions: [IconButton(tooltip: tr('report'), icon: const Icon(Icons.picture_as_pdf_outlined), onPressed: _report)],
      floatingActionButton: FloatingActionButton(onPressed: () => _edit(null), child: const Icon(Icons.add)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 88),
        children: [
          if (p.plan == null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: OutlinedButton.icon(
                icon: const Icon(Icons.map_outlined),
                label: Text(tr('add_plan')),
                onPressed: () async {
                  final b = await pickPhoto(context, max: 1600);
                  if (b == null) return;
                  setState(() => p.plan = b);
                  _save();
                },
              ),
            )
          else
            PlanView(project: p, height: 220),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(children: [
              for (final s in [null, ...Status.values])
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: ChoiceChip(
                    label: Text(s == null ? '${tr('all')} ${p.defects.length}' : '${_st(s)} ${p.count(s)}'),
                    selected: _filter == s,
                    onSelected: (_) => setState(() => _filter = s),
                  ),
                ),
            ]),
          ),
          if (p.defects.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(tr('no_items'), textAlign: TextAlign.center)),
          for (final d in items)
            ListTile(
              leading: CircleAvatar(backgroundColor: _stColor(d.status), foregroundColor: Colors.white, child: Text('${p.defects.indexOf(d) + 1}')),
              title: Text(d.title),
              subtitle: Text('${d.location} · ${Strings.isArabic ? trades[d.trade].$2 : trades[d.trade].$1}'),
              trailing: d.photos.isEmpty ? null : const Icon(Icons.photo_outlined),
              onTap: () => _edit(d),
            ),
        ],
      ),
    );
  }
}

/// Floor plan with numbered pins. When [onTap] is set, tapping places a pin.
class PlanView extends StatelessWidget {
  const PlanView({super.key, required this.project, this.height = 260, this.onTap, this.highlight});
  final Project project;
  final double height;
  final void Function(double x, double y)? onTap;
  final Defect? highlight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: LayoutBuilder(builder: (context, c) {
        return GestureDetector(
          onTapDown: onTap == null ? null : (e) => onTap!(e.localPosition.dx / c.maxWidth, e.localPosition.dy / height),
          child: Stack(children: [
            Positioned.fill(child: Image.memory(base64Decode(project.plan!), fit: BoxFit.fill)),
            for (var i = 0; i < project.defects.length; i++)
              if (project.defects[i].x != null)
                Positioned(
                  left: project.defects[i].x! * c.maxWidth - 11,
                  top: project.defects[i].y! * height - 11,
                  child: CircleAvatar(
                    radius: 11,
                    backgroundColor: identical(project.defects[i], highlight) ? Colors.blue : _stColor(project.defects[i].status),
                    foregroundColor: Colors.white,
                    child: Text('${i + 1}', style: const TextStyle(fontSize: 10)),
                  ),
                ),
            if (highlight != null && highlight!.x != null && !project.defects.contains(highlight))
              Positioned(left: highlight!.x! * c.maxWidth - 11, top: highlight!.y! * height - 11, child: const CircleAvatar(radius: 11, backgroundColor: Colors.blue)),
          ]),
        );
      }),
    );
  }
}

class DefectPage extends StatefulWidget {
  const DefectPage({super.key, required this.project, required this.defect});
  final Project project;
  final Defect defect;
  @override
  State<DefectPage> createState() => _DefectPageState();
}

class _DefectPageState extends State<DefectPage> {
  Defect get d => widget.defect;
  bool _tradeTouched = false;

  @override
  Widget build(BuildContext context) {
    final ar = Strings.isArabic;
    return SiteScaffold(
      config: config,
      showSettings: false,
      title: d.title.isEmpty ? tr('new_item') : d.title,
      actions: [IconButton(icon: const Icon(Icons.check), onPressed: () => Navigator.pop(context, true))],
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            initialValue: d.title,
            decoration: InputDecoration(labelText: tr('title')),
            onChanged: (v) => setState(() {
              d.title = v;
              if (!_tradeTouched) d.trade = suggestTrade(v);
            }),
          ),
          const SizedBox(height: 10),
          TextFormField(initialValue: d.location, decoration: InputDecoration(labelText: tr('location')), onChanged: (v) => d.location = v),
          const SizedBox(height: 10),
          DropdownButtonFormField<int>(
            key: ValueKey(d.trade),
            initialValue: d.trade,
            decoration: InputDecoration(labelText: _tradeTouched ? tr('trade') : tr('suggested')),
            items: [for (var i = 0; i < trades.length; i++) DropdownMenuItem(value: i, child: Text(ar ? trades[i].$2 : trades[i].$1))],
            onChanged: (v) => setState(() {
              _tradeTouched = true;
              d.trade = v ?? d.trade;
            }),
          ),
          const SizedBox(height: 10),
          Text(tr('priority')),
          SegmentedButton<int>(
            segments: [for (var i = 0; i < 3; i++) ButtonSegment(value: i, label: Text(ar ? prioAr[i] : prioEn[i]))],
            selected: {d.priority},
            onSelectionChanged: (v) => setState(() => d.priority = v.first),
          ),
          const SizedBox(height: 10),
          Text(tr('status')),
          SegmentedButton<Status>(
            segments: [for (final s in Status.values) ButtonSegment(value: s, label: Text(_st(s)))],
            selected: {d.status},
            onSelectionChanged: (v) => setState(() => d.status = v.first),
          ),
          const SizedBox(height: 10),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_outlined),
            title: Text(tr('due')),
            trailing: Text(d.due == null ? '—' : DateFormat.yMMMd(dateLang).format(d.due!)),
            onTap: () async {
              final v = await showDatePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime(2100), initialDate: d.due ?? DateTime.now());
              if (v != null) setState(() => d.due = v);
            },
          ),
          TextFormField(initialValue: d.notes, maxLines: 3, decoration: InputDecoration(labelText: tr('notes')), onChanged: (v) => d.notes = v),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < d.photos.length; i++)
              GestureDetector(
                onLongPress: () async {
                  if (await confirmDelete(context)) setState(() => d.photos.removeAt(i));
                },
                child: Image.memory(base64Decode(d.photos[i]), width: 96, height: 96, fit: BoxFit.cover),
              ),
            if (d.photos.length < 4)
              OutlinedButton.icon(
                icon: const Icon(Icons.add_a_photo_outlined),
                label: Text(tr('photo')),
                onPressed: () async {
                  final b = await pickPhoto(context);
                  if (b != null) setState(() => d.photos.add(b));
                },
              ),
          ]),
          if (widget.project.plan != null) ...[
            const SizedBox(height: 16),
            Text(tr('tap_pin')),
            const SizedBox(height: 6),
            PlanView(
              project: widget.project,
              highlight: d,
              onTap: (x, y) => setState(() {
                d.x = x;
                d.y = y;
              }),
            ),
          ],
        ],
      ),
    );
  }
}
