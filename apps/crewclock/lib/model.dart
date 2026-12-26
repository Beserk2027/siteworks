import 'package:site_core/site_core.dart';

enum Mark { present, half, absent, leave }

class Worker {
  Worker({required this.id, this.name = '', this.badge = '', this.trade = '', this.dailyWage = 0, this.phone = '', this.active = true});
  final String id;
  String name, badge, trade, phone;
  double dailyWage;
  bool active;
  Map<String, dynamic> toJson() => {'id': id, 'n': name, 'b': badge, 't': trade, 'w': dailyWage, 'p': phone, 'a': active};
  static Worker fromJson(Map<String, dynamic> j) => Worker(
      id: j['id'] as String, name: j['n'] as String? ?? '', badge: j['b'] as String? ?? '', trade: j['t'] as String? ?? '',
      dailyWage: (j['w'] as num?)?.toDouble() ?? 0, phone: j['p'] as String? ?? '', active: j['a'] as bool? ?? true);
}

class Entry {
  Entry({required this.date, required this.workerId, this.site = '', this.mark = Mark.present, this.ot = 0});
  final String date; // yyyy-MM-dd
  final String workerId;
  String site;
  Mark mark;
  double ot; // overtime hours
  String get key => '$date|$workerId';
  Map<String, dynamic> toJson() => {'d': date, 'w': workerId, 's': site, 'm': mark.name, 'o': ot};
  static Entry fromJson(Map<String, dynamic> j) => Entry(
      date: j['d'] as String, workerId: j['w'] as String, site: j['s'] as String? ?? '',
      mark: Mark.values.firstWhere((m) => m.name == j['m'], orElse: () => Mark.present), ot: (j['o'] as num?)?.toDouble() ?? 0);
}

class Rules {
  Rules({this.hoursPerDay = 8, this.otMultiplier = 1.25, this.offDay = DateTime.friday, this.offDayMultiplier = 1.5});
  double hoursPerDay, otMultiplier, offDayMultiplier;
  int offDay;
  Map<String, dynamic> toJson() => {'h': hoursPerDay, 'o': otMultiplier, 'f': offDay, 'fm': offDayMultiplier};
  static Rules fromJson(Map<String, dynamic>? j) => j == null
      ? Rules()
      : Rules(
          hoursPerDay: (j['h'] as num?)?.toDouble() ?? 8, otMultiplier: (j['o'] as num?)?.toDouble() ?? 1.25,
          offDay: (j['f'] as num?)?.toInt() ?? DateTime.friday, offDayMultiplier: (j['fm'] as num?)?.toDouble() ?? 1.5);
}

/// Pay for one entry under the rules.
double entryPay(Entry e, Worker w, Rules r) {
  final day = DateTime.parse(e.date);
  final mult = day.weekday == r.offDay ? r.offDayMultiplier : 1.0;
  final base = switch (e.mark) { Mark.present => 1.0, Mark.half => 0.5, _ => 0.0 } * w.dailyWage * mult;
  final hourly = r.hoursPerDay > 0 ? w.dailyWage / r.hoursPerDay : 0;
  return base + e.ot * hourly * r.otMultiplier * mult;
}

class Summary {
  double days = 0, ot = 0, pay = 0;
  int absent = 0, leave = 0;
}

/// Totals per worker for entries in [from, to] inclusive.
Map<String, Summary> summarize(List<Entry> entries, List<Worker> workers, Rules r, String from, String to, {String? site}) {
  final byId = {for (final w in workers) w.id: w};
  final out = <String, Summary>{};
  for (final e in entries) {
    if (e.date.compareTo(from) < 0 || e.date.compareTo(to) > 0) continue;
    if (site != null && e.site != site) continue;
    final w = byId[e.workerId];
    if (w == null) continue;
    final s = out.putIfAbsent(w.id, Summary.new);
    s.days += switch (e.mark) { Mark.present => 1.0, Mark.half => 0.5, _ => 0.0 };
    if (e.mark == Mark.absent) s.absent++;
    if (e.mark == Mark.leave) s.leave++;
    s.ot += e.ot;
    s.pay += entryPay(e, w, r);
  }
  return out;
}

class Repo {
  static const _w = JsonStore('cc_workers'), _e = JsonStore('cc_entries'), _r = JsonStore('cc_rules'), _s = JsonStore('cc_sites');
  /// Up to version 1.0.4 the currency was part of the pay rules, US dollars
  /// until another one was typed. Keeps it for the wages entered then.
  static Future<void> migrate() async {
    final rules = _r.loadObject();
    final old = rules?['c'] as String?;
    if (old == null && (Settings.instance.chosenCurrency != null || _w.load().isEmpty)) return;
    Settings.instance.currency = old ?? 'USD';
    if (old != null) await _r.saveObject(rules!..remove('c'));
  }

  static List<Worker> workers() => _w.load().map(Worker.fromJson).toList();
  static Future<void> saveWorkers(List<Worker> l) => _w.save(l.map((e) => e.toJson()).toList());
  static List<Entry> entries() => _e.load().map(Entry.fromJson).toList();
  static Future<void> saveEntries(List<Entry> l) => _e.save(l.map((e) => e.toJson()).toList());
  static Rules rules() => Rules.fromJson(_r.loadObject());
  static Future<void> saveRules(Rules r) => _r.saveObject(r.toJson());
  static List<String> sites() => _s.load().map((e) => e['n'] as String).toList();
  static Future<void> saveSites(List<String> l) => _s.save([for (final n in l) {'n': n}]);
}

const freeWorkers = 5;

/// Up to 2 more workers for watching ads.
const workerBonus = AdBonus('workers', max: 2);
