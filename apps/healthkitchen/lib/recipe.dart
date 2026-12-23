import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:site_core/site_core.dart';
import 'package:url_launcher/url_launcher.dart';

import 'content.dart';
import 'main.dart';
import 'texts.dart';

const catIcons = {
  'breakfast': Icons.free_breakfast_outlined,
  'main': Icons.dinner_dining_outlined,
  'pasta': Icons.ramen_dining_outlined,
  'sandwich': Icons.lunch_dining_outlined,
  'soup': Icons.soup_kitchen_outlined,
  'salad': Icons.eco_outlined,
  'snack': Icons.cookie_outlined,
  'dessert': Icons.icecream_outlined,
};

const conditionIcons = {
  'bloodtype': Icons.bloodtype_outlined,
  'favorite': Icons.favorite_border,
  'monitor_heart': Icons.monitor_heart_outlined,
  'water_drop': Icons.water_drop_outlined,
  'healing': Icons.healing_outlined,
  'grass': Icons.grass,
  'local_fire_department': Icons.local_fire_department_outlined,
  'eco': Icons.eco_outlined,
  'monitor_weight': Icons.monitor_weight_outlined,
  'spa': Icons.spa_outlined,
  'pregnant_woman': Icons.pregnant_woman,
  'bolt': Icons.bolt,
  'no_drinks': Icons.no_drinks_outlined,
};

String fmtNutrient(String k, double v) {
  final u = nutrientUnit[k]!;
  final n = k == 'kcal' || u == 'mg' && k != 'fe' ? v.round().toString() : v.toStringAsFixed(1);
  if (k == 'kcal') return '$n ${Strings.isArabic ? 'سعرة' : 'kcal'}';
  return '$n ${u == 'g' ? (Strings.isArabic ? 'غ' : 'g') : (Strings.isArabic ? 'ملغ' : 'mg')}';
}

String fmtMins(int n) => Strings.isArabic
    ? arabicCount(n, one: 'دقيقة واحدة', two: 'دقيقتان', few: 'دقائق', many: 'دقيقة')
    : '$n ${tr('mins')}';

/// Grams shown in the user's units.
String fmtGrams(double g) {
  if (g > 0 && g < 1) return Settings.instance.metric ? '<1 ${unitName('g')}' : ltr('<0.1 oz');
  if (Settings.instance.metric) return '${g.round()} ${unitName('g')}';
  final oz = g / 28.35;
  return ltr('${oz < 10 ? oz.toStringAsFixed(1) : oz.round()} oz');
}

String lineAmount(Line l, double factor) {
  final u = l.unit;
  if (u == null || u == 'g') return fmtGrams(l.grams * factor);
  if (u == 'ml') {
    final ml = l.grams * factor;
    return Settings.instance.metric ? '${ml.round()} ${unitName('ml')}' : '${(ml / 29.57).toStringAsFixed(1)} fl oz';
  }
  final q = l.qty! * factor;
  if (Strings.isArabic && unitCounts.containsKey(u) && (q - q.round()).abs() < 0.05 && q.round() > 1) {
    final (one, two, few) = unitCounts[u]!;
    return arabicCount(q.round(), one: one, two: two, few: few, many: one);
  }
  var name = unitName(u);
  if (!Strings.isArabic && q > 1.05 && const {'cup', 'clove', 'can', 'handful'}.contains(u)) name += 's';
  if (!Strings.isArabic && q > 1.05 && u == 'pinch') name = 'pinches';
  return '${fmtQty(q)} $name';
}

/// The recipe's photo, or its category icon when there is no photo.
class RecipePhoto extends StatelessWidget {
  const RecipePhoto({super.key, required this.recipe, this.width, this.height, this.radius = 10});
  final Recipe recipe;
  final double? width, height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fallback = Container(
      width: width,
      height: height,
      color: cs.primaryContainer,
      alignment: Alignment.center,
      child: Icon(catIcons[recipe.cat] ?? Icons.restaurant, color: cs.onPrimaryContainer),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Content.photoCredits.containsKey(recipe.id)
          ? Image.asset(recipe.photo,
              width: width, height: height, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback)
          : fallback,
    );
  }
}

/// The dish photo with a play button. A tap opens the cooking video of this
/// very dish on YouTube.
class RecipeVideo extends StatelessWidget {
  const RecipeVideo({super.key, required this.recipe});
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Semantics(
        button: true,
        label: tr('watch_video'),
        excludeSemantics: true,
        child: Material(
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => launchUrl(Uri.parse(recipe.videoUrl), mode: LaunchMode.externalApplication),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(fit: StackFit.expand, children: [
                RecipePhoto(recipe: recipe, radius: 0),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.transparent, Colors.black87],
                      stops: [0, .55, 1],
                    ),
                  ),
                ),
                const Center(
                  child: CircleAvatar(
                    radius: 36,
                    backgroundColor: Colors.red,
                    child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 52),
                  ),
                ),
                PositionedDirectional(
                  start: 14,
                  end: 14,
                  bottom: 10,
                  child: Row(children: [
                    Expanded(
                      child: Text(tr('watch_video'),
                          style: t.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                    ),
                    const Icon(Icons.open_in_new, color: Colors.white, size: 18),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ),
      const SizedBox(height: 6),
      Text(tr('video_note'), style: t.bodySmall),
      const SizedBox(height: 8),
    ]);
  }
}

/// A small coloured line saying whether the recipe fits the user's profile.
class FitBadge extends StatelessWidget {
  const FitBadge({super.key, required this.recipe});
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final sel = Profile.conditions;
    if (sel.isEmpty) return const SizedBox.shrink();
    final bad = Content.instance.misfits(recipe, sel);
    final cs = Theme.of(context).colorScheme;
    final ok = bad.isEmpty;
    return Row(children: [
      Icon(ok ? Icons.check_circle : Icons.info_outline, size: 16, color: ok ? Colors.green.shade700 : cs.error),
      const SizedBox(width: 4),
      Expanded(
        child: Text(
          ok ? tr('fits_all') : tr('not_for') + bad.map((c) => c.name).join(', '),
          style: TextStyle(fontSize: 12, color: ok ? Colors.green.shade800 : cs.error),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ]);
  }
}

class RecipeCard extends StatelessWidget {
  const RecipeCard({super.key, required this.recipe, this.onTap});
  final Recipe recipe;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final n = Content.instance.perServing(recipe);
    final fav = Profile.favourites.contains(recipe.id);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap ??
            () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => RecipePage(recipe: recipe))),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Stack(alignment: Alignment.center, children: [
              RecipePhoto(recipe: recipe, width: 96, height: 72),
              if (recipe.video != null)
                const CircleAvatar(
                  radius: 13,
                  backgroundColor: Colors.red,
                  child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                ),
            ]),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(recipe.name, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text('${fmtMins(recipe.mins)} · ${fmtNutrient('kcal', n['kcal']!)} · '
                    '${tr('carb')} ${fmtNutrient('carb', n['carb']!)}',
                    style: Theme.of(context).textTheme.bodySmall),
                if (recipe.sponsor != null)
                  Text('${tr('sponsored')}: ${recipe.sponsor}', style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(height: 4),
                FitBadge(recipe: recipe),
              ]),
            ),
            if (fav) const Icon(Icons.favorite, size: 18, color: Colors.redAccent),
          ]),
        ),
      ),
    );
  }
}

class RecipePage extends StatefulWidget {
  const RecipePage({super.key, required this.recipe});
  final Recipe recipe;
  @override
  State<RecipePage> createState() => _RecipePageState();
}

class _RecipePageState extends State<RecipePage> {
  late int servings = widget.recipe.serves;

  Recipe get r => widget.recipe;

  void _share() {
    final f = servings / r.serves;
    final b = StringBuffer('${r.name}\n${tr('servings')}: $servings · ${fmtMins(r.mins)}\n\n${tr('ingredients')}:\n');
    for (final l in r.lines) {
      b.writeln('• ${lineAmount(l, f)} ${Content.instance.ingredients[l.id]!.name}');
    }
    b.writeln('\n${tr('method')}:');
    for (var i = 0; i < r.steps.length; i++) {
      b.writeln('${i + 1}. ${r.steps[i]}');
    }
    b.writeln('\n— ${appTitle(config)}');
    SharePlus.instance.share(ShareParams(text: b.toString()));
  }

  @override
  Widget build(BuildContext context) {
    final c = Content.instance;
    final n = c.perServing(r);
    final fav = Profile.favourites.contains(r.id);
    final sel = Profile.conditions;
    final f = servings / r.serves;
    final t = Theme.of(context).textTheme;
    final shop = ((links.data['shop'] as List?) ?? const [])
        .whereType<Map>()
        .where((m) => (m['url'] as String? ?? '').isNotEmpty)
        .toList();
    return SiteScaffold(
      config: config,
      title: r.name,
      actions: [
        IconButton(
          tooltip: tr('favourites'),
          icon: Icon(fav ? Icons.favorite : Icons.favorite_border),
          onPressed: () async {
            await Profile.toggleFavourite(r.id);
            setState(() {});
          },
        ),
        IconButton(tooltip: tr('share_recipe'), icon: const Icon(Icons.share_outlined), onPressed: _share),
      ],
      // On a computer the page keeps a readable width instead of filling the screen.
      body: LayoutBuilder(
        builder: (context, box) => ListView(
            padding: EdgeInsets.symmetric(vertical: 16, horizontal: box.maxWidth > 752 ? (box.maxWidth - 720) / 2 : 16),
            children: [
        if (r.video != null)
          RecipeVideo(recipe: r)
        else if (Content.photoCredits.containsKey(r.id))
          AspectRatio(aspectRatio: 16 / 9, child: RecipePhoto(recipe: r, radius: 14)),
        Text(r.name, style: t.headlineSmall),
        const SizedBox(height: 4),
        Row(children: [
          const Icon(Icons.timer_outlined, size: 18),
          const SizedBox(width: 4),
          Text(fmtMins(r.mins)),
          const Spacer(),
          Text('${tr('servings')}: '),
          IconButton(
              onPressed: servings > 1 ? () => setState(() => servings--) : null,
              icon: const Icon(Icons.remove_circle_outline)),
          Text('$servings', style: t.titleMedium),
          IconButton(
              onPressed: servings < 20 ? () => setState(() => servings++) : null,
              icon: const Icon(Icons.add_circle_outline)),
        ]),
        if (r.sponsor != null && r.sponsorUrl != null)
          TextButton.icon(
            onPressed: () => launchUrl(Uri.parse(r.sponsorUrl!), mode: LaunchMode.externalApplication),
            icon: const Icon(Icons.storefront_outlined),
            label: Text('${tr('sponsored')}: ${r.sponsor}'),
          ),
        if (sel.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(tr('health_check'), style: t.titleMedium),
          for (final id in sel)
            if (c.condition(id) case final cond?) _ConditionCheck(recipe: r, condition: cond),
        ] else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(tr('pick_conditions')),
            ),
          ),
        const SizedBox(height: 12),
        Text(tr('ingredients'), style: t.titleMedium),
        const SizedBox(height: 4),
        for (final l in r.lines)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('•  '),
              Expanded(child: Text('${lineAmount(l, f)}  ${c.ingredients[l.id]!.name}')),
              if (l.unit != null && l.unit != 'g' && l.unit != 'ml')
                Text(fmtGrams(l.grams * f), style: t.bodySmall),
            ]),
          ),
        const SizedBox(height: 12),
        Text(tr('method'), style: t.titleMedium),
        const SizedBox(height: 4),
        for (var i = 0; i < r.steps.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              CircleAvatar(radius: 11, child: Text('${i + 1}', style: const TextStyle(fontSize: 12))),
              const SizedBox(width: 8),
              Expanded(child: Text(r.steps[i])),
            ]),
          ),
        if (r.tip != null)
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: ListTile(leading: const Icon(Icons.lightbulb_outline), title: Text(r.tip!)),
          ),
        const SizedBox(height: 12),
        Text(tr('per_serving'), style: t.titleMedium),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(children: [
              for (final k in nutrientKeys)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                  child: Row(children: [Expanded(child: Text(tr(k))), Text(fmtNutrient(k, n[k]!))]),
                ),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: () => addToPlan(context, r),
          icon: const Icon(Icons.calendar_month_outlined),
          label: Text(tr('add_to_plan')),
        ),
        if (shop.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(tr('shop_partners'), style: t.titleMedium),
          for (final s in shop)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.shopping_bag_outlined),
              title: Text((Strings.isArabic ? s['ar'] : s['en']) as String? ?? ''),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => launchUrl(Uri.parse(s['url'] as String), mode: LaunchMode.externalApplication),
            ),
          if ((links.data['disclosure'] as String? ?? '').isNotEmpty)
            Text((Strings.isArabic ? links.data['disclosure_ar'] ?? links.data['disclosure'] : links.data['disclosure']) as String, style: t.bodySmall),
        ],
        const SizedBox(height: 16),
        Text(tr('disclaimer'), style: t.bodySmall),
        if (Content.photoCredits[r.id] case final Map credit)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: InkWell(
              onTap: credit['page'] == null
                  ? null
                  : () => launchUrl(Uri.parse(credit['page'] as String), mode: LaunchMode.externalApplication),
              child: Text(
                  '${tr('photo')}: ${(credit['file'] as String? ?? '').startsWith('pexels:') ? 'Pexels' : '${credit['artist']} · ${credit['licence']} · Wikimedia Commons'}. ${tr('photo_note')}',
                  style: t.labelSmall),
            ),
          ),
      ])),
    );
  }
}

class _ConditionCheck extends StatelessWidget {
  const _ConditionCheck({required this.recipe, required this.condition});
  final Recipe recipe;
  final Condition condition;

  @override
  Widget build(BuildContext context) {
    final checks = Content.instance.check(recipe, condition);
    final ok = checks.every((x) => x.pass || x.rule.soft);
    return Card(
      child: ExpansionTile(
        leading: Icon(ok ? Icons.check_circle : Icons.cancel_outlined,
            color: ok ? Colors.green.shade700 : Theme.of(context).colorScheme.error),
        title: Text(condition.name),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [for (final x in checks) CheckRow(check: x)],
      ),
    );
  }
}

/// Describes a rule, and when given a check, whether the recipe passed it.
String ruleText(Rule rule) {
  if (rule.nutrient != null) {
    final k = rule.nutrient!;
    final lim = rule.max != null
        ? '${tr('max')} ${fmtNutrient(k, rule.max!)}'
        : '${tr('min_')} ${fmtNutrient(k, rule.min!)}';
    return '${tr(k)}: $lim${rule.soft ? ' (${tr('bonus')})' : ''}';
  }
  if (rule.flag != null) return tr('flag_${rule.flag}');
  return '${tr('meat')}: ${tr('max')} ${fmtGrams(rule.meatMax!)}';
}

class CheckRow extends StatelessWidget {
  const CheckRow({super.key, required this.check});
  final Check check;

  @override
  Widget build(BuildContext context) {
    final x = check;
    final color = x.pass ? Colors.green.shade700 : (x.rule.soft ? Colors.orange.shade800 : Theme.of(context).colorScheme.error);
    String detail = '';
    if (x.rule.nutrient != null) detail = fmtNutrient(x.rule.nutrient!, x.value!);
    if (x.rule.meatMax != null) detail = fmtGrams(x.value!);
    if (x.rule.flag != null && !x.pass) detail = tr('contains') + x.culprits.map((i) => i.name).join(', ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(x.pass ? Icons.check : Icons.close, size: 18, color: color),
        const SizedBox(width: 6),
        Expanded(child: Text(ruleText(x.rule))),
        if (detail.isNotEmpty) Flexible(child: Text(detail, textAlign: TextAlign.end, style: TextStyle(color: color))),
      ]),
    );
  }
}

/// Lets the user put a recipe into a free plan slot.
Future<void> addToPlan(BuildContext context, Recipe r) async {
  final pro = Settings.instance.proUnlocked;
  final slot = await showModalBottomSheet<String>(
    context: context,
    builder: (ctx) => SafeArea(
      child: ListView(shrinkWrap: true, children: [
        ListTile(title: Text(tr('add_to_plan'), style: Theme.of(ctx).textTheme.titleMedium)),
        for (var d = 0; d < 7; d++)
          for (final m in ['b', 'l', 'd'])
            if (d == 0 || pro)
              ListTile(
                dense: true,
                title: Text('${tr('day$d')} · ${tr('meal_$m')}'),
                subtitle: Profile.plan['${d}_$m'] == null
                    ? null
                    : Text(Content.instance.recipe(Profile.plan['${d}_$m']!)?.name ?? ''),
                onTap: () => Navigator.pop(ctx, '${d}_$m'),
              ),
        if (!pro)
          ListTile(
            leading: const Icon(Icons.workspace_premium_outlined),
            title: Text(tr('pro_planner')),
            onTap: () {
              Navigator.pop(ctx);
              showUnlockSheet(context, config);
            },
          ),
      ]),
    ),
  );
  if (slot == null) return;
  final p = Profile.plan;
  p[slot] = r.id;
  await Profile.setPlan(p);
  if (context.mounted) {
    showNote(context, tr('added'));
  }
}
