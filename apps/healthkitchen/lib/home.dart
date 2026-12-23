import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:site_core/site_core.dart';
import 'package:url_launcher/url_launcher.dart';

import 'content.dart';
import 'main.dart';
import 'recipe.dart';

/// Loads the recipe content, then shows the medical notice once.
class LoadingGate extends StatefulWidget {
  const LoadingGate({super.key});
  @override
  State<LoadingGate> createState() => _LoadingGateState();
}

class _LoadingGateState extends State<LoadingGate> {
  late final Future<void> _load = Content.load();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _load,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (Settings.instance.getString('welcome') != 'yes') return const WelcomePage();
        return const HomePage();
      },
    );
  }
}

/// Three short pages on first launch that show what the app does.
class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});
  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final _pages = PageController();
  int _page = 0;

  static const _photos = [
    ['shakshuka', 'fattoush', 'salmon_sweet_potato', 'lentil_soup'],
    ['lemon_chicken_quinoa', 'tabbouleh', 'chickpea_spinach_curry', 'greek_chickpea_salad'],
    ['shawarma_bowl', 'pumpkin_soup', 'baked_apples', 'choc_strawberries'],
  ];
  static const _icons = [Icons.restaurant_menu, Icons.health_and_safety_outlined, Icons.play_circle_outline];

  Future<void> _done() async {
    await Settings.instance.setString('welcome', 'yes');
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomePage(startTab: 1)));
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Widget _collage(List<String> ids) {
    final c = Content.instance;
    final rs = [for (final id in ids) ?c.recipe(id)];
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 4 / 3,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      children: [for (final r in rs) RecipePhoto(recipe: r, radius: 14)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(onPressed: _done, child: Text(tr('skip'))),
          ),
          Expanded(
            child: PageView(
              controller: _pages,
              onPageChanged: (i) => setState(() => _page = i),
              children: [
                for (var i = 0; i < 3; i++)
                  ListView(padding: const EdgeInsets.symmetric(horizontal: 20), children: [
                    _collage(_photos[i]),
                    const SizedBox(height: 20),
                    Icon(_icons[i], size: 36, color: cs.primary),
                    const SizedBox(height: 8),
                    Text(tr('w${i + 1}_title'), style: t.headlineSmall, textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text(tr('w${i + 1}_body'), style: t.bodyLarge, textAlign: TextAlign.center),
                  ]),
              ],
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < 3; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.all(4),
                width: i == _page ? 22 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i == _page ? cs.primary : cs.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _page < 2
                    ? () => _pages.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut)
                    : _done,
                child: Text(_page < 2 ? tr('next') : tr('get_started')),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

Future<void> showDisclaimer(BuildContext context, {bool first = false}) => showDialog(
      context: context,
      barrierDismissible: !first,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.health_and_safety_outlined),
        title: Text(tr('disclaimer_title')),
        content: SingleChildScrollView(child: Text(tr('disclaimer'))),
        actions: [
          FilledButton(
            onPressed: () {
              Profile.acceptDisclaimer();
              Navigator.pop(ctx);
            },
            child: Text(tr('i_understand')),
          ),
        ],
      ),
    );

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.startTab = 0});

  /// The tab shown first: 1 (My health) right after the welcome pages.
  final int startTab;
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late int _tab = widget.startTab;

  @override
  void initState() {
    super.initState();
    if (!Profile.disclaimerAccepted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showDisclaimer(context, first: true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Settings.instance,
      builder: (context, _) => SiteScaffold(
        config: config,
        title: [appTitle(config), tr('my_health'), tr('planner'), tr('shopping')][_tab],
        actions: [
          IconButton(
            tooltip: tr('about_info'),
            icon: const Icon(Icons.info_outline),
            onPressed: () => showDisclaimer(context),
          ),
        ],
        // Created here, not const, so each tab rebuilds when settings, the
        // profile or the plan change.
        // ignore: prefer_const_constructors
        body: <Widget>[RecipesTab(), HealthTab(), PlannerTab(), ShoppingTab()][_tab],
        bottom: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.restaurant_menu), label: tr('recipes')),
            NavigationDestination(icon: const Icon(Icons.favorite_border), label: tr('my_health')),
            NavigationDestination(icon: const Icon(Icons.calendar_month_outlined), label: tr('planner')),
            NavigationDestination(icon: const Icon(Icons.shopping_cart_outlined), label: tr('shopping')),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Recipes

const categories = ['all', 'breakfast', 'main', 'pasta', 'sandwich', 'soup', 'salad', 'snack', 'dessert'];

class RecipesTab extends StatefulWidget {
  const RecipesTab({super.key});
  @override
  State<RecipesTab> createState() => _RecipesTabState();
}

class _RecipesTabState extends State<RecipesTab> {
  String _cat = 'all';
  String _q = '';
  bool _fitsOnly = true;
  bool _favOnly = false;

  bool _matches(Recipe r) {
    if (_q.isEmpty) return true;
    final q = _q.toLowerCase();
    if (r.en.toLowerCase().contains(q) || r.name.toLowerCase().contains(q) || r.ar.contains(q)) return true;
    return r.lines.any((l) {
      final i = Content.instance.ingredients[l.id]!;
      return i.en.toLowerCase().contains(q) || i.name.toLowerCase().contains(q) || i.ar.contains(q);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = Content.instance;
    final sel = Profile.conditions;
    final favs = Profile.favourites;
    final list = c.recipes.where((r) {
      if (_cat != 'all' && r.cat != _cat) return false;
      if (_favOnly && !favs.contains(r.id)) return false;
      if (_fitsOnly && sel.isNotEmpty && c.misfits(r, sel).isNotEmpty) return false;
      return _matches(r);
    }).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      children: [
        TextField(
          decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: tr('search_recipes')),
          onChanged: (v) => setState(() => _q = v.trim()),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final k in categories)
              if (k == 'all' || c.recipes.any((r) => r.cat == k))
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: ChoiceChip(
                  label: Text(tr(k)),
                  selected: _cat == k,
                  onSelected: (_) => setState(() => _cat = k),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 4),
        Wrap(spacing: 6, children: [
          if (sel.isNotEmpty)
            FilterChip(
              avatar: const Icon(Icons.health_and_safety_outlined, size: 18),
              label: Text(tr('fits_me')),
              selected: _fitsOnly,
              onSelected: (v) => setState(() => _fitsOnly = v),
            ),
          FilterChip(
            avatar: const Icon(Icons.favorite_border, size: 18),
            label: Text(tr('favourites')),
            selected: _favOnly,
            onSelected: (v) => setState(() => _favOnly = v),
          ),
        ]),
        if (sel.isEmpty)
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: ListTile(leading: const Icon(Icons.favorite_border), title: Text(tr('pick_conditions'))),
          ),
        const SizedBox(height: 4),
        if (list.isEmpty)
          Padding(padding: const EdgeInsets.all(24), child: Text(tr('no_results'), textAlign: TextAlign.center)),
        for (final r in list) RecipeCard(recipe: r),
      ],
    );
  }
}

// ---------------------------------------------------------------- My health

class HealthTab extends StatelessWidget {
  const HealthTab({super.key});

  @override
  Widget build(BuildContext context) {
    final sel = Profile.conditions;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Text(tr('health_intro')),
        const SizedBox(height: 8),
        for (final c in Content.instance.conditions)
          Card(
            child: Row(children: [
              Expanded(
                child: CheckboxListTile(
                  secondary: Icon(conditionIcons[c.icon] ?? Icons.health_and_safety_outlined),
                  title: Text(c.name),
                  value: sel.contains(c.id),
                  onChanged: (v) {
                    final s = Profile.conditions;
                    v == true ? s.add(c.id) : s.remove(c.id);
                    Profile.setConditions(s);
                  },
                ),
              ),
              IconButton(
                tooltip: tr('guidelines'),
                icon: const Icon(Icons.menu_book_outlined),
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => ConditionPage(condition: c))),
              ),
            ]),
          ),
        const SizedBox(height: 12),
        Text(tr('disclaimer'), style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class ConditionPage extends StatelessWidget {
  const ConditionPage({super.key, required this.condition});
  final Condition condition;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final fits = Content.instance.recipes.where((r) => Content.instance.fits(r, condition)).toList();
    return SiteScaffold(
      config: config,
      title: condition.name,
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(tr('guidelines'), style: t.titleMedium),
        for (final tip in condition.tips)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('•  '),
              Expanded(child: Text(tip)),
            ]),
          ),
        const SizedBox(height: 12),
        Text(tr('limits_used'), style: t.titleMedium),
        for (final rule in condition.rules)
          Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: Text('–  ${ruleText(rule)}')),
        const SizedBox(height: 12),
        Text(tr('sources'), style: t.titleMedium),
        for (final s in condition.sources)
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            leading: const Icon(Icons.link),
            title: Text(s[0]),
            onTap: () => launchUrl(Uri.parse(s[1]), mode: LaunchMode.externalApplication),
          ),
        const SizedBox(height: 12),
        Text('${tr('recipes')} (${fits.length})', style: t.titleMedium),
        for (final r in fits) RecipeCard(recipe: r),
        const SizedBox(height: 12),
        Text(tr('disclaimer'), style: t.bodySmall),
      ]),
    );
  }
}

// ---------------------------------------------------------------- Planner

const meals = ['b', 'l', 'd'];

/// Fills empty plan slots with recipes that fit the profile, varying them
/// through the week. Returns the new plan.
Map<String, String> autoPlan(Map<String, String> current, {int days = 7, Random? rnd}) {
  final c = Content.instance;
  final sel = Profile.conditions;
  final random = rnd ?? Random();
  final good = c.recipes.where((r) => c.misfits(r, sel).isEmpty).toList();
  List<Recipe> pool(String meal) {
    final cats = meal == 'b' ? ['breakfast'] : meal == 'l' ? ['salad', 'soup', 'main', 'pasta', 'sandwich'] : ['main', 'pasta'];
    final p = good.where((r) => cats.contains(r.cat)).toList();
    return p.isEmpty ? c.recipes.where((r) => cats.contains(r.cat)).toList() : p;
  }

  final plan = {...current};
  final used = <String>{...plan.values};
  for (var d = 0; d < days; d++) {
    for (final m in meals) {
      final key = '${d}_$m';
      if (plan[key] != null) continue;
      final p = pool(m)..shuffle(random);
      final fresh = p.where((r) => !used.contains(r.id)).toList();
      final pick = (fresh.isNotEmpty ? fresh : p).firstOrNull;
      if (pick == null) continue;
      plan[key] = pick.id;
      used.add(pick.id);
    }
  }
  return plan;
}

class PlannerTab extends StatelessWidget {
  const PlannerTab({super.key});

  Future<void> _pick(BuildContext context, String slot) async {
    final c = Content.instance;
    final sel = Profile.conditions;
    final cat = slot.endsWith('b') ? 'breakfast' : null;
    final list = c.recipes.where((r) => (cat == null ? r.cat != 'breakfast' : r.cat == cat)).toList()
      ..sort((a, b) => c.misfits(a, sel).length.compareTo(c.misfits(b, sel).length));
    final id = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        builder: (ctx, scroll) => ListView(controller: scroll, padding: const EdgeInsets.all(12), children: [
          Text(tr('choose_recipe'), style: Theme.of(ctx).textTheme.titleMedium),
          if (Profile.plan[slot] != null)
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(tr('remove')),
              onTap: () => Navigator.pop(ctx, ''),
            ),
          for (final r in list) RecipeCard(recipe: r, onTap: () => Navigator.pop(ctx, r.id)),
        ]),
      ),
    );
    if (id == null) return;
    final p = Profile.plan;
    id.isEmpty ? p.remove(slot) : p[slot] = id;
    await Profile.setPlan(p);
  }

  @override
  Widget build(BuildContext context) {
    final pro = Settings.instance.proUnlocked;
    final plan = Profile.plan;
    final c = Content.instance;
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Row(children: [
          Text(tr('people')),
          IconButton(
            onPressed: Profile.people > 1 ? () => Profile.setPeople(Profile.people - 1) : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text('${Profile.people}', style: t.titleMedium),
          IconButton(
            onPressed: Profile.people < 12 ? () => Profile.setPeople(Profile.people + 1) : null,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ]),
        Wrap(spacing: 8, runSpacing: 8, children: [
          FilledButton.icon(
            icon: const Icon(Icons.auto_awesome),
            label: Text(tr('auto_plan')),
            onPressed: () async {
              if (!pro) {
                await Profile.setPlan(autoPlan(plan, days: 1));
                if (context.mounted) await showUnlockSheet(context, config, reason: tr('pro_planner'));
                return;
              }
              await Profile.setPlan(autoPlan(plan));
            },
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.clear_all),
            label: Text(tr('clear_plan')),
            onPressed: plan.isEmpty ? null : () => Profile.setPlan({}),
          ),
        ]),
        if (!pro)
          Card(
            color: Theme.of(context).colorScheme.tertiaryContainer,
            child: ListTile(
              leading: const Icon(Icons.workspace_premium_outlined),
              title: Text(tr('pro_name')),
              subtitle: Text(tr('pro_planner')),
              onTap: () => showUnlockSheet(context, config),
            ),
          ),
        for (var d = 0; d < 7; d++)
          Opacity(
            opacity: d == 0 || pro ? 1 : 0.45,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text(tr('day$d'), style: t.titleMedium),
                    const Spacer(),
                    if (_dayKcal(plan, d) > 0)
                      Text('${tr('day_total')}: ${fmtNutrient('kcal', _dayKcal(plan, d))}', style: t.bodySmall),
                  ]),
                  for (final m in meals)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: plan['${d}_$m'] != null && c.recipe(plan['${d}_$m']!) != null
                          ? RecipePhoto(recipe: c.recipe(plan['${d}_$m']!)!, width: 56, height: 42, radius: 6)
                          : Icon(catIcons[m == 'b' ? 'breakfast' : 'main']),
                      title: Text(tr('meal_$m')),
                      subtitle: Text(plan['${d}_$m'] == null
                          ? tr('empty_slot')
                          : c.recipe(plan['${d}_$m']!)?.name ?? ''),
                      trailing: plan['${d}_$m'] != null && c.recipe(plan['${d}_$m']!) != null
                          ? IconButton(
                              icon: const Icon(Icons.open_in_new, size: 18),
                              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                                  builder: (_) => RecipePage(recipe: c.recipe(plan['${d}_$m']!)!))),
                            )
                          : null,
                      onTap: d == 0 || pro
                          ? () => _pick(context, '${d}_$m')
                          : () => showUnlockSheet(context, config, reason: tr('pro_planner')),
                    ),
                ]),
              ),
            ),
          ),
      ],
    );
  }

  double _dayKcal(Map<String, String> plan, int d) {
    var k = 0.0;
    for (final m in meals) {
      final r = plan['${d}_$m'] == null ? null : Content.instance.recipe(plan['${d}_$m']!);
      if (r != null) k += Content.instance.perServing(r)['kcal']!;
    }
    return k;
  }
}

// ---------------------------------------------------------------- Shopping

/// Total grams of each ingredient needed for the plan and the household size.
Map<String, double> shoppingTotals(Map<String, String> plan, int people) {
  final c = Content.instance;
  final totals = <String, double>{};
  for (final id in plan.values) {
    final r = c.recipe(id);
    if (r == null) continue;
    for (final l in r.lines) {
      totals[l.id] = (totals[l.id] ?? 0) + l.grams * people / r.serves;
    }
  }
  return totals;
}

class ShoppingTab extends StatelessWidget {
  const ShoppingTab({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Content.instance;
    final totals = shoppingTotals(Profile.plan, Profile.people);
    final ticked = Profile.ticked;
    final ids = totals.keys.toList()
      ..sort((a, b) => c.ingredients[a]!.name.compareTo(c.ingredients[b]!.name));
    if (ids.isEmpty) {
      return Padding(padding: const EdgeInsets.all(24), child: Text(tr('shopping_empty'), textAlign: TextAlign.center));
    }
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Wrap(spacing: 8, children: [
          FilledButton.icon(
            icon: const Icon(Icons.share_outlined),
            label: Text(tr('share_list')),
            onPressed: () {
              final b = StringBuffer('${tr('shopping')} · ${appTitle(config)}\n');
              for (final id in ids) {
                if (ticked.contains(id)) continue;
                b.writeln('☐ ${c.ingredients[id]!.name}: ${fmtGrams(totals[id]!)}');
              }
              SharePlus.instance.share(ShareParams(text: b.toString()));
            },
          ),
          OutlinedButton(onPressed: () => Profile.setTicked([]), child: Text(tr('uncheck_all'))),
        ]),
        const SizedBox(height: 8),
        for (final id in ids)
          CheckboxListTile(
            dense: true,
            value: ticked.contains(id),
            title: Text(c.ingredients[id]!.name,
                style: ticked.contains(id) ? const TextStyle(decoration: TextDecoration.lineThrough) : null),
            subtitle: Text(fmtGrams(totals[id]!)),
            onChanged: (v) {
              final t = Profile.ticked;
              v == true ? t.add(id) : t.remove(id);
              Profile.setTicked(t);
            },
          ),
      ],
    );
  }
}
