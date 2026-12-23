import 'package:crewclock/home.dart';
import 'package:crewclock/main.dart';
import 'package:crewclock/model.dart';

import '../../../packages/site_core/test/support/languages.dart';

void main() {
  final today = DateTime.now().toIso8601String().substring(0, 10);
  testEveryLanguage(config, const HomePage(), prepare: () async {
    await Repo.saveSites(['Villa 12']);
    await Repo.saveWorkers([
      for (final m in Mark.values) Worker(id: m.name, name: 'Ali Hassan', badge: '104', trade: 'Mason', dailyWage: 120),
    ]);
    await Repo.saveEntries([
      for (final m in Mark.values) Entry(date: today, workerId: m.name, site: 'Villa 12', mark: m, ot: 2),
    ]);
  });
}
