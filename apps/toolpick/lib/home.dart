import 'package:material_ui/material_ui.dart';
import 'package:site_core/site_core.dart';
import 'package:url_launcher/url_launcher.dart';

import 'content.dart';
import 'main.dart';

const _s = {
  'en': {
    'guides': 'Tool finder', 'rent': 'Rent or buy', 'for_what': 'Good for', 'how_often': 'How often will you use it?',
    'diy': 'Now and then', 'pro': 'Every day on site', 'power': 'Power', 'cordless': 'Cordless', 'corded': 'Corded',
    'look_for': 'Look for', 'shop': 'Find it in a store', 'disclosure': 'We may earn a commission from qualifying purchases at no extra cost to you.',
    'price': 'Purchase price', 'resale': 'Resale value after use (%)', 'years': 'Years you will keep it', 'maint': 'Maintenance per year',
    'days': 'Days used per year', 'rent_day': 'Rental per day', 'own_year': 'Owning costs per year', 'rent_year': 'Renting costs per year',
    'break_even': 'Buying pays off above', 'verdict_buy': 'Buying is cheaper for you.', 'verdict_rent': 'Renting is cheaper for you.',
  },
  'ar': {
    'guides': 'دليل العدد', 'rent': 'استئجار أم شراء', 'for_what': 'مناسب لـ', 'how_often': 'كم مرة ستستخدمه؟',
    'diy': 'من وقت لآخر', 'pro': 'يومياً في الموقع', 'power': 'مصدر الطاقة', 'cordless': 'لاسلكي', 'corded': 'سلكي',
    'look_for': 'ابحث عن', 'shop': 'ابحث في متجر', 'disclosure': 'قد نحصل على عمولة من المشتريات المؤهلة دون أي تكلفة إضافية عليك.',
    'price': 'سعر الشراء', 'resale': 'قيمة إعادة البيع (%)', 'years': 'سنوات الاستخدام', 'maint': 'الصيانة سنوياً',
    'days': 'أيام الاستخدام سنوياً', 'rent_day': 'الإيجار اليومي', 'own_year': 'تكلفة الامتلاك سنوياً', 'rent_year': 'تكلفة الاستئجار سنوياً',
    'break_even': 'الشراء أوفر إذا زاد الاستخدام عن', 'verdict_buy': 'الشراء أوفر لك.', 'verdict_rent': 'الاستئجار أوفر لك.',
  },
};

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
    return SiteScaffold(
      config: config,
      body: _tab == 1
          ? const RentView()
          : ListView(children: [
              for (final g in guides)
                ListTile(
                  leading: ToolPicture(g.id, width: 76, height: 58),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  title: Text(pick(g.en, g.ar)),
                  subtitle: Text(pick(g.useEn, g.useAr)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => GuidePage(guide: g))),
                ),
            ]),
      bottom: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.search), label: tr('guides')),
          NavigationDestination(icon: const Icon(Icons.compare_arrows), label: tr('rent')),
        ],
      ),
    );
  }
}

/// Our own drawing of the tool on a tinted card.
class ToolPicture extends StatelessWidget {
  const ToolPicture(this.id, {super.key, this.width, required this.height});
  final String id;
  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        padding: EdgeInsets.all(height * .06),
        // Light in dark mode too, because the drawings have dark parts.
        decoration: BoxDecoration(color: const Color(0xFFDFF1EC), borderRadius: BorderRadius.circular(12)),
        child: Image.asset('assets/tools/$id.png', fit: BoxFit.contain, excludeFromSemantics: true),
      );
}

class GuidePage extends StatefulWidget {
  const GuidePage({super.key, required this.guide});
  final ToolGuide guide;
  @override
  State<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<GuidePage> {
  bool _pro = false;
  bool _cordless = true;

  @override
  Widget build(BuildContext context) {
    final g = widget.guide;
    final t = Theme.of(context).textTheme;
    var query = _pro ? g.proQuery : g.diyQuery;
    if (g.cordless && !_cordless) query = 'corded ${query.replaceAll(RegExp(r'cordless ', caseSensitive: false), '')}';
    final stores = (remote.data['stores'] as List).cast<Map<String, dynamic>>();
    return SiteScaffold(
      config: config,
      showSettings: false,
      title: pick(g.en, g.ar),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        ToolPicture(g.id, height: 170),
        const SizedBox(height: 12),
        Text('${tr('for_what')}: ${pick(g.useEn, g.useAr)}'),
        const SizedBox(height: 16),
        Text(tr('how_often'), style: t.titleSmall),
        SegmentedButton<bool>(
          segments: [ButtonSegment(value: false, label: Text(tr('diy'))), ButtonSegment(value: true, label: Text(tr('pro')))],
          selected: {_pro},
          onSelectionChanged: (v) => setState(() => _pro = v.first),
        ),
        if (g.cordless) ...[
          const SizedBox(height: 12),
          Text(tr('power'), style: t.titleSmall),
          SegmentedButton<bool>(
            segments: [ButtonSegment(value: true, label: Text(tr('cordless'))), ButtonSegment(value: false, label: Text(tr('corded')))],
            selected: {_cordless},
            onSelectionChanged: (v) => setState(() => _cordless = v.first),
          ),
        ],
        const SizedBox(height: 16),
        Text(tr('look_for'), style: t.titleMedium),
        for (final s in g.specs)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(pick(s.$1, s.$2)),
            trailing: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 200), child: Text(specValue(_pro ? s.$4 : s.$3), textAlign: TextAlign.end)),
          ),
        const SizedBox(height: 16),
        Text(tr('shop'), style: t.titleMedium),
        Text('"$query"', style: t.bodySmall),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final s in stores)
            OutlinedButton.icon(
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(s['name'] as String),
              onPressed: () => launchUrl(Uri.parse(storeLink(s, query)), mode: LaunchMode.externalApplication),
            ),
        ]),
        const SizedBox(height: 12),
        Text(tr('disclosure'), style: t.bodySmall),
      ]),
    );
  }
}

class RentView extends StatefulWidget {
  const RentView({super.key});
  @override
  State<RentView> createState() => _RentViewState();
}

String daysAYear(int n) => Strings.isArabic
    ? '${arabicCount(n, one: 'يوم واحد', two: 'يومين', few: 'أيام', many: 'يوماً')} سنوياً'
    : pluralForm(pick('{n} day a year|{n} days a year', ''), n).replaceFirst('{n}', '$n');

class _RentViewState extends State<RentView> {
  final _v = {'price': 1500.0, 'resale': 30.0, 'years': 3.0, 'maint': 100.0, 'days': 20.0, 'rent_day': 40.0};

  @override
  Widget build(BuildContext context) {
    final r = rentOrBuy(price: _v['price']!, resalePct: _v['resale']!, years: _v['years']!, maintenancePerYear: _v['maint']!, daysPerYear: _v['days']!, rentPerDay: _v['rent_day']!);
    final cur = appCurrency(context);
    final t = Theme.of(context).textTheme;
    return ListView(padding: const EdgeInsets.all(16), children: [
      CurrencyField(
        value: cur,
        onChanged: (v) => setState(() => Settings.instance.currency = v),
      ),
      const SizedBox(height: 10),
      for (final k in _v.keys)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TextFormField(
            initialValue: editNumber(_v[k]!),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: numberInput,
            decoration: InputDecoration(labelText: tr(k)),
            onChanged: (s) => setState(() => _v[k] = double.tryParse(s) ?? 0),
          ),
        ),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${tr('own_year')}: ${ltr(moneyText(r.buyPerYear, cur))}'),
            Text('${tr('rent_year')}: ${ltr(moneyText(r.rentPerYear, cur))}'),
            if (r.breakEvenDays.isFinite) Text('${tr('break_even')} ${daysAYear(r.breakEvenDays.round())}'),
            const SizedBox(height: 8),
            Text(tr(r.buyPerYear < r.rentPerYear ? 'verdict_buy' : 'verdict_rent'), style: t.titleMedium),
          ]),
        ),
      ),
    ]);
  }
}
