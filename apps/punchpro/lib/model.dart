import 'package:site_core/site_core.dart';

enum Status { open, progress, closed }

const trades = <(String, String, List<String>)>[
  ('Painting', 'دهان', ['paint', 'stain', 'patch', 'touch', 'دهان', 'بقعة']),
  ('Tiling', 'بلاط', ['tile', 'grout', 'hollow', 'skirting', 'بلاط', 'ترويب']),
  ('Electrical', 'كهرباء', ['socket', 'switch', 'light', 'power', 'breaker', 'wire', 'فيش', 'مفتاح', 'إنارة', 'كهرباء']),
  ('Plumbing', 'سباكة', ['leak', 'tap', 'drain', 'water', 'toilet', 'pipe', 'تسريب', 'حنفية', 'صرف', 'ماء']),
  ('HVAC', 'تكييف', ['ac', 'duct', 'diffuser', 'grille', 'cooling', 'تكييف', 'مكيف']),
  ('Carpentry', 'نجارة', ['door', 'cabinet', 'wardrobe', 'hinge', 'wood', 'باب', 'خزانة', 'خشب']),
  ('Aluminium & glass', 'ألمنيوم وزجاج', ['window', 'glass', 'aluminium', 'sliding', 'نافذة', 'زجاج', 'ألمنيوم']),
  ('Civil', 'مدني', ['crack', 'concrete', 'block', 'plaster', 'شرخ', 'تشقق', 'لياسة']),
  ('Cleaning', 'تنظيف', ['clean', 'dust', 'debris', 'تنظيف', 'غبار']),
  ('Other', 'أخرى', []),
];

/// Suggests the responsible trade from words in the defect title.
int suggestTrade(String title) {
  final t = title.toLowerCase();
  for (var i = 0; i < trades.length; i++) {
    for (final k in trades[i].$3) {
      if (RegExp('(^|[^a-z])${RegExp.escape(k)}').hasMatch(t) || (k.codeUnitAt(0) > 127 && t.contains(k))) return i;
    }
  }
  return trades.length - 1;
}

class Defect {
  Defect({
    required this.id,
    this.title = '',
    this.location = '',
    this.trade = 9,
    this.priority = 1,
    this.status = Status.open,
    this.x,
    this.y,
    List<String>? photos,
    this.notes = '',
    DateTime? created,
    this.due,
  })  : photos = photos ?? [],
        created = created ?? DateTime.now();
  final String id;
  String title, location, notes;
  int trade, priority; // 0 low, 1 medium, 2 high
  Status status;
  double? x, y; // pin position on plan, 0..1
  List<String> photos; // base64 JPEG
  DateTime created;
  DateTime? due;

  Map<String, dynamic> toJson() => {
        'id': id, 't': title, 'l': location, 'tr': trade, 'p': priority, 's': status.name,
        'x': x, 'y': y, 'ph': photos, 'n': notes, 'c': created.toIso8601String(), 'd': due?.toIso8601String(),
      };
  static Defect fromJson(Map<String, dynamic> j) => Defect(
        id: j['id'] as String,
        title: j['t'] as String? ?? '',
        location: j['l'] as String? ?? '',
        trade: (j['tr'] as num?)?.toInt() ?? 9,
        priority: (j['p'] as num?)?.toInt() ?? 1,
        status: Status.values.firstWhere((s) => s.name == j['s'], orElse: () => Status.open),
        x: (j['x'] as num?)?.toDouble(),
        y: (j['y'] as num?)?.toDouble(),
        photos: ((j['ph'] as List?) ?? []).cast<String>(),
        notes: j['n'] as String? ?? '',
        created: DateTime.tryParse(j['c'] as String? ?? ''),
        due: DateTime.tryParse(j['d'] as String? ?? ''),
      );
}

class Project {
  Project({required this.id, this.name = '', this.client = '', this.plan, List<Defect>? defects})
      : defects = defects ?? [];
  final String id;
  String name, client;
  String? plan; // base64 image of the floor plan
  List<Defect> defects;

  int count(Status s) => defects.where((d) => d.status == s).length;

  Map<String, dynamic> toJson() =>
      {'id': id, 'n': name, 'c': client, 'pl': plan, 'd': defects.map((e) => e.toJson()).toList()};
  static Project fromJson(Map<String, dynamic> j) => Project(
        id: j['id'] as String,
        name: j['n'] as String? ?? '',
        client: j['c'] as String? ?? '',
        plan: j['pl'] as String?,
        defects: ((j['d'] as List?) ?? []).map((e) => Defect.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

class Repo {
  static const _store = JsonStore('pp_projects');
  static List<Project> all() => _store.load().map(Project.fromJson).toList();
  static Future<void> save(Project p) async {
    final list = all();
    final i = list.indexWhere((x) => x.id == p.id);
    if (i < 0) {
      list.add(p);
    } else {
      list[i] = p;
    }
    await _store.save(list.map((e) => e.toJson()).toList());
  }

  static Future<void> delete(String id) =>
      _store.save(all().where((p) => p.id != id).map((e) => e.toJson()).toList());
}

/// Free version limits.
const freeProjects = 1;

/// One more project, and twice 5 more items a project, for watching ads.
const projectBonus = AdBonus('projects', max: 1);
const defectBonus = AdBonus('defects', max: 2);
int get freeDefectsNow => freeDefects + 5 * defectBonus.earned;
const freeDefects = 15;
