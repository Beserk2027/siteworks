import 'package:site_core/site_core.dart';

const weathers = [('Sunny', 'مشمس'), ('Cloudy', 'غائم'), ('Windy / dust', 'رياح / غبار'), ('Rain', 'ممطر'), ('Very hot', 'حار جداً')];
const crewTrades = [('Labour', 'عمال'), ('Mason', 'بناء'), ('Carpenter', 'نجار'), ('Steel fixer', 'حداد'), ('Electrician', 'كهربائي'), ('Plumber', 'سباك'), ('Painter', 'دهان'), ('Engineer', 'مهندس')];

class Site {
  Site({required this.id, this.name = '', this.client = '', this.progress = 0});
  final String id;
  String name, client;
  double progress;
  Map<String, dynamic> toJson() => {'id': id, 'n': name, 'c': client, 'p': progress};
  static Site fromJson(Map<String, dynamic> j) =>
      Site(id: j['id'] as String, name: j['n'] as String? ?? '', client: j['c'] as String? ?? '', progress: (j['p'] as num?)?.toDouble() ?? 0);
}

class DiaryEntry {
  DiaryEntry({required this.id, required this.siteId, required this.date, this.weather = 0, List<int>? crew, this.work = '', this.issues = '', this.materials = '', this.visitors = '', List<String>? photos, this.progress})
      : crew = crew ?? List.filled(crewTrades.length, 0),
        photos = photos ?? [];
  final String id, siteId;
  DateTime date;
  int weather;
  List<int> crew;
  String work, issues, materials, visitors;
  List<String> photos;
  double? progress;

  int get headcount => crew.fold(0, (a, b) => a + b);

  Map<String, dynamic> toJson() => {
        'id': id, 's': siteId, 'd': date.toIso8601String(), 'w': weather, 'c': crew, 'wk': work, 'i': issues, 'm': materials, 'v': visitors, 'ph': photos, 'p': progress,
      };
  static DiaryEntry fromJson(Map<String, dynamic> j) {
    final crew = ((j['c'] as List?) ?? []).map((e) => (e as num).toInt()).toList();
    while (crew.length < crewTrades.length) {
      crew.add(0);
    }
    return DiaryEntry(
      id: j['id'] as String, siteId: j['s'] as String, date: DateTime.tryParse(j['d'] as String? ?? '') ?? DateTime.now(),
      weather: (j['w'] as num?)?.toInt() ?? 0, crew: crew, work: j['wk'] as String? ?? '', issues: j['i'] as String? ?? '',
      materials: j['m'] as String? ?? '', visitors: j['v'] as String? ?? '', photos: ((j['ph'] as List?) ?? []).cast<String>(),
      progress: (j['p'] as num?)?.toDouble(),
    );
  }
}

class Repo {
  static const _sites = JsonStore('sb_sites'), _diary = JsonStore('sb_diary');
  static List<Site> sites() => _sites.load().map(Site.fromJson).toList();
  static Future<void> saveSites(List<Site> l) => _sites.save(l.map((e) => e.toJson()).toList());
  static List<DiaryEntry> diary(String siteId) =>
      _diary.load().map(DiaryEntry.fromJson).where((e) => e.siteId == siteId).toList()..sort((a, b) => b.date.compareTo(a.date));
  static Future<void> saveEntry(DiaryEntry e) async {
    final all = _diary.load().map(DiaryEntry.fromJson).where((x) => x.id != e.id).toList()..add(e);
    await _diary.save(all.map((x) => x.toJson()).toList());
  }

  static Future<void> deleteEntry(String id) async =>
      _diary.save(_diary.load().where((x) => x['id'] != id).toList());
}

/// Entries between two dates (inclusive, by calendar day).
List<DiaryEntry> inRange(List<DiaryEntry> all, DateTime from, DateTime to) {
  final a = DateTime(from.year, from.month, from.day), b = DateTime(to.year, to.month, to.day, 23, 59, 59);
  return all.where((e) => !e.date.isBefore(a) && !e.date.isAfter(b)).toList()..sort((x, y) => x.date.compareTo(y.date));
}

/// Free plan: one site and weekly reports for the last 7 days only.
const freeSites = 1;

/// One more site, and 2 longer reports a month, for watching ads.
const siteBonus = AdBonus('sites', max: 1);
const reportBonus = AdBonus('reports', max: 2, monthly: true);
const freeReportDays = 7;
