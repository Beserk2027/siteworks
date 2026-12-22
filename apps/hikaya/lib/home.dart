import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:site_core/site_core.dart';
import 'package:url_launcher/url_launcher.dart';

import 'content.dart';
import 'main.dart';

const _s = {
  'en': {
    'discover': 'Discover', 'my_list': 'My list', 'creators': 'Creators', 'all': 'All',
    'search_hint': 'Search dramas or creators', 'featured': 'Featured', 'new': 'New',
    'empty': 'No dramas here yet.', 'empty_list': 'Tap the bookmark on any drama to keep it here.',
    'loading_fail': 'Could not load the latest dramas. Pull down to try again.',
    'by': 'by', 'trailer': 'Watch trailer', 'free_eps': 'Free episodes', 'episodes': 'episodes',
    'unlock': 'Unlock all episodes', 'paid_note': 'You buy directly from the creator. Their store delivers the full series.',
    'free_series': 'This series is free to watch.', 'report': 'Report this drama', 'save_list': 'Save to my list', 'saved': 'Saved',
    'ai_made': 'Made with AI', 'tools': 'Tools used', 'mature': 'Show 18+ dramas', 'mature_tag': '18+',
    'recent': 'Recently opened', 'creator_page': 'Creator\'s page',
    'c_title': 'Publish your AI drama and earn',
    'c_intro': 'Hikaya is a free showcase for AI-made short dramas in English and Arabic. Viewers find your series here, watch the free episodes, and buy the full series from your own store.',
    'c_step1': 'Upload a trailer and at least one free episode to YouTube (public or unlisted).',
    'c_step2': 'Sell the full series on Gumroad or Payhip as a video product, at the price you choose.',
    'c_step3': 'Add Hikaya as your affiliate in that store at the rate below, so the "Unlock" button carries our link.',
    'c_step4': 'Submit the form. Checks run automatically and your series goes live within minutes.',
    'c_share': 'Our share', 'c_share_note': 'of sales made through Hikaya only. Sales you make elsewhere are all yours. No fees, no upfront cost.',
    'c_example': 'Example: on a \$10 sale you keep about', 'c_example2': 'after our share and the store\'s fee.',
    'c_rules': 'You must own the rights to everything in your series (story, voices, music, faces). No real people without consent, no hate, no sexual content involving minors. Breaking these rules removes the series.',
    'submit': 'Submit a series', 'terms': 'Creator terms', 'contact': 'Email us',
  },
  'ar': {
    'discover': 'اكتشف', 'my_list': 'قائمتي', 'creators': 'للمبدعين', 'all': 'الكل',
    'search_hint': 'ابحث عن دراما أو مبدع', 'featured': 'مميز', 'new': 'جديد',
    'empty': 'لا توجد دراما هنا بعد.', 'empty_list': 'اضغط علامة الحفظ على أي دراما لتظهر هنا.',
    'loading_fail': 'تعذر تحميل أحدث المسلسلات. اسحب للأسفل للمحاولة مجدداً.',
    'by': 'من', 'trailer': 'شاهد الإعلان', 'free_eps': 'حلقات مجانية', 'episodes': 'حلقة',
    'unlock': 'افتح كل الحلقات', 'paid_note': 'تشتري مباشرة من المبدع، ومتجره يرسل لك المسلسل كاملاً.',
    'free_series': 'هذا المسلسل مجاني للمشاهدة.', 'report': 'الإبلاغ عن هذا المسلسل', 'save_list': 'احفظ في قائمتي', 'saved': 'محفوظ',
    'ai_made': 'صُنع بالذكاء الاصطناعي', 'tools': 'الأدوات المستخدمة', 'mature': 'إظهار دراما +18', 'mature_tag': '+18',
    'recent': 'شوهد مؤخراً', 'creator_page': 'صفحة المبدع',
    'c_title': 'انشر دراما الذكاء الاصطناعي واربح',
    'c_intro': 'حكاية واجهة مجانية لمسلسلات الدراما القصيرة المصنوعة بالذكاء الاصطناعي بالعربية والإنجليزية. يجد المشاهدون مسلسلك هنا، ويشاهدون الحلقات المجانية، ويشترون المسلسل كاملاً من متجرك.',
    'c_step1': 'ارفع إعلاناً وحلقة مجانية واحدة على الأقل إلى يوتيوب (عام أو غير مدرج).',
    'c_step2': 'بع المسلسل كاملاً على Gumroad أو Payhip كمنتج فيديو بالسعر الذي تختاره.',
    'c_step3': 'أضف حكاية كمسوّق بالعمولة في متجرك بالنسبة أدناه، ليحمل زر «افتح» رابطنا.',
    'c_step4': 'أرسل النموذج. يتم الفحص تلقائياً ويظهر مسلسلك خلال دقائق.',
    'c_share': 'حصتنا', 'c_share_note': 'من المبيعات عبر حكاية فقط. مبيعاتك من أي مكان آخر لك بالكامل. بلا رسوم وبلا تكلفة مسبقة.',
    'c_example': 'مثال: من بيع بقيمة 10\$ يبقى لك حوالي', 'c_example2': 'بعد حصتنا ورسوم المتجر.',
    'c_rules': 'يجب أن تملك حقوق كل ما في مسلسلك (القصة والأصوات والموسيقى والوجوه). لا أشخاص حقيقيين دون موافقتهم، ولا كراهية، ولا محتوى جنسي يخص القاصرين. مخالفة ذلك تؤدي إلى حذف المسلسل.',
    'submit': 'أرسل مسلسلاً', 'terms': 'شروط المبدعين', 'contact': 'راسلنا',
  },
};

const contactEmail = 'siteworks.apps@gmail.com';

/// Saved and recently opened series, kept on the device.
class Library {
  static List<String> _get(String k) {
    try {
      return (jsonDecode(Settings.instance.getString(k) ?? '[]') as List).cast<String>();
    } catch (_) {
      return [];
    }
  }

  static List<String> get saved => _get('hk_saved');
  static List<String> get recent => _get('hk_recent');
  static bool isSaved(String id) => saved.contains(id);
  static Future<void> toggle(String id) {
    final l = saved;
    l.contains(id) ? l.remove(id) : l.insert(0, id);
    return Settings.instance.setString('hk_saved', jsonEncode(l));
  }

  static Future<void> opened(String id) {
    final l = recent..remove(id)..insert(0, id);
    return Settings.instance.setString('hk_recent', jsonEncode(l.take(12).toList()));
  }

  static bool get showMature => Settings.instance.getString('hk_mature') == '1';
  static set showMature(bool v) => Settings.instance.setString('hk_mature', v ? '1' : '0');
}

void open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    Strings.register(_s);
    _refresh();
  }

  Future<void> _refresh() async {
    final before = remote.data;
    await remote.refresh();
    if (mounted) setState(() => _failed = identical(before, remote.data) && parseCatalog(remote.data).isEmpty);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Settings.instance,
      builder: (context, _) {
        final all = parseCatalog(remote.data);
        return SiteScaffold(
          config: config,
          actions: [
            PopupMenuButton<int>(
              itemBuilder: (_) => [
                CheckedPopupMenuItem(value: 0, checked: Library.showMature, child: Text(tr('mature'))),
              ],
              onSelected: (_) => Library.showMature = !Library.showMature,
            ),
          ],
          body: switch (_tab) {
            0 => DiscoverView(all: all, failed: _failed, onRefresh: _refresh),
            1 => MyListView(all: all),
            _ => const CreatorsView(),
          },
          bottom: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: [
              NavigationDestination(icon: const Icon(Icons.movie_outlined), selectedIcon: const Icon(Icons.movie), label: tr('discover')),
              NavigationDestination(icon: const Icon(Icons.bookmark_border), selectedIcon: const Icon(Icons.bookmark), label: tr('my_list')),
              NavigationDestination(icon: const Icon(Icons.auto_awesome_outlined), selectedIcon: const Icon(Icons.auto_awesome), label: tr('creators')),
            ],
          ),
        );
      },
    );
  }
}

class DiscoverView extends StatefulWidget {
  const DiscoverView({super.key, required this.all, required this.failed, required this.onRefresh});
  final List<Series> all;
  final bool failed;
  final Future<void> Function() onRefresh;
  @override
  State<DiscoverView> createState() => _DiscoverViewState();
}

class _DiscoverViewState extends State<DiscoverView> {
  String _q = '';
  String? _genre;

  @override
  Widget build(BuildContext context) {
    final ar = Strings.isArabic;
    final list = filterSeries(widget.all, query: _q, genre: _genre, showMature: Library.showMature);
    final used = {for (final s in widget.all) ...s.genres};
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: tr('search_hint')),
              onChanged: (v) => setState(() => _q = v),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 48,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: ChoiceChip(label: Text(tr('all')), selected: _genre == null, onSelected: (_) => setState(() => _genre = null)),
              ),
              for (final g in genres.entries.where((g) => used.contains(g.key)))
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: ChoiceChip(
                    label: Text(ar ? g.value.$2 : g.value.$1),
                    selected: _genre == g.key,
                    onSelected: (_) => setState(() => _genre = _genre == g.key ? null : g.key),
                  ),
                ),
            ]),
          ),
        ),
        if (list.isEmpty)
          SliverFillRemaining(hasScrollBody: false, child: EmptyState(failed: widget.failed))
        else
          SliverPadding(
            padding: const EdgeInsets.all(12),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 260, childAspectRatio: 0.78, crossAxisSpacing: 10, mainAxisSpacing: 10),
              delegate: SliverChildBuilderDelegate((_, i) => SeriesCard(series: list[i]), childCount: list.length),
            ),
          ),
      ]),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.failed});
  final bool failed;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.theaters_outlined, size: 64, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 12),
        Text(tr(failed ? 'loading_fail' : 'empty'), textAlign: TextAlign.center, style: t.titleMedium),
        const SizedBox(height: 16),
        Text(tr('c_title'), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        FilledButton.icon(
          icon: const Icon(Icons.upload),
          label: Text(tr('submit')),
          onPressed: () => open(remote.data['submit_url'] as String),
        ),
      ]),
    );
  }
}

class Poster extends StatelessWidget {
  const Poster({super.key, required this.series});
  final Series series;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fallback = Container(color: cs.primaryContainer, child: Icon(Icons.movie_creation_outlined, color: cs.onPrimaryContainer, size: 40));
    if (series.poster.isEmpty) return fallback;
    return Image.network(
      series.poster,
      fit: BoxFit.cover,
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

class SeriesCard extends StatelessWidget {
  const SeriesCard({super.key, required this.series});
  final Series series;
  @override
  Widget build(BuildContext context) {
    final ar = Strings.isArabic;
    final t = Theme.of(context).textTheme;
    final s = series;
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => SeriesPage(series: s))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: Stack(fit: StackFit.expand, children: [
              Poster(series: s),
              PositionedDirectional(
                top: 6,
                start: 6,
                child: Wrap(spacing: 4, children: [
                  if (s.featured) _Badge(tr('featured')),
                  if (s.mature) _Badge(tr('mature_tag')),
                ]),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.titleIn(ar), maxLines: 1, overflow: TextOverflow.ellipsis, style: t.titleSmall),
              Text(
                [if (s.creator.isNotEmpty) ltr(s.creator), if (s.episodes > 0) Strings.isArabic ? arabicCount(s.episodes, one: 'حلقة واحدة', two: 'حلقتان', few: 'حلقات', many: 'حلقة') : '${s.episodes} ${tr('episodes')}'].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.bodySmall,
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(99)),
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
      );
}

class SeriesPage extends StatefulWidget {
  const SeriesPage({super.key, required this.series});
  final Series series;
  @override
  State<SeriesPage> createState() => _SeriesPageState();
}

class _SeriesPageState extends State<SeriesPage> {
  @override
  void initState() {
    super.initState();
    Library.opened(widget.series.id);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.series;
    final ar = Strings.isArabic;
    final t = Theme.of(context).textTheme;
    final saved = Library.isSaved(s.id);
    final report = '${remote.data['report_url']}&series=${Uri.encodeQueryComponent(s.id)}';
    return SiteScaffold(
      config: config,
      showSettings: false,
      title: s.titleIn(ar),
      actions: [
        IconButton(
          tooltip: tr(saved ? 'saved' : 'save_list'),
          icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
          onPressed: () async {
            await Library.toggle(s.id);
            setState(() {});
          },
        ),
      ],
      body: ListView(children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(fit: StackFit.expand, children: [
            Poster(series: s),
            if (s.trailer.isNotEmpty)
              Center(
                child: FilledButton.icon(
                  icon: const Icon(Icons.play_arrow),
                  label: Text(tr('trailer')),
                  onPressed: () => open(youtubeWatch(s.trailer)),
                ),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.titleIn(ar), style: t.headlineSmall),
            if (s.creator.isNotEmpty)
              InkWell(
                onTap: s.creatorUrl.isEmpty ? null : () => open(s.creatorUrl),
                child: Text('${tr('by')} ${s.creator}', style: t.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
              ),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              Chip(avatar: const Icon(Icons.auto_awesome, size: 16), label: Text(tr('ai_made'))),
              for (final g in s.genres)
                if (genres[g] != null) Chip(label: Text(ar ? genres[g]!.$2 : genres[g]!.$1)),
              if (s.mature) Chip(label: Text(tr('mature_tag'))),
            ]),
            const SizedBox(height: 12),
            Text(s.synopsisIn(ar)),
            if (s.tools.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('${tr('tools')}: ${s.tools}', style: t.bodySmall),
            ],
            const SizedBox(height: 16),
            if (s.free.isNotEmpty) Text(tr('free_eps'), style: t.titleMedium),
          ]),
        ),
        for (final (i, e) in s.free.indexed)
          ListTile(
            leading: CircleAvatar(child: Text('${i + 1}')),
            title: Text(e.title.isEmpty ? '${i + 1}' : e.title),
            trailing: const Icon(Icons.play_circle_outline),
            onTap: () => open(youtubeWatch(e.youtube)),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: s.isPaid
              ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  FilledButton.icon(
                    icon: const Icon(Icons.lock_open),
                    label: Text([
                      tr('unlock'),
                      if (s.paidEpisodes > 0) '(${s.paidEpisodes})',
                      if (s.price.isNotEmpty) '· ${s.price}',
                    ].join(' ')),
                    onPressed: () => open(s.buyUrl),
                  ),
                  const SizedBox(height: 6),
                  Text(tr('paid_note'), style: t.bodySmall, textAlign: TextAlign.center),
                ])
              : Text(tr('free_series'), style: t.bodyMedium),
        ),
        Center(
          child: TextButton.icon(
            icon: const Icon(Icons.flag_outlined, size: 18),
            label: Text(tr('report')),
            onPressed: () => open(report),
          ),
        ),
        const SizedBox(height: 16),
      ]),
    );
  }
}

class MyListView extends StatelessWidget {
  const MyListView({super.key, required this.all});
  final List<Series> all;
  @override
  Widget build(BuildContext context) {
    final byId = {for (final s in all) s.id: s};
    final saved = Library.saved.map((id) => byId[id]).whereType<Series>().toList();
    final recent = Library.recent.map((id) => byId[id]).whereType<Series>().toList();
    final t = Theme.of(context).textTheme;
    if (saved.isEmpty && recent.isEmpty) {
      return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(tr('empty_list'), textAlign: TextAlign.center)));
    }
    Widget row(List<Series> l) => SizedBox(
          height: 230,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: l.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (_, i) => SizedBox(width: 170, child: SeriesCard(series: l[i])),
          ),
        );
    return ListView(padding: const EdgeInsets.symmetric(vertical: 12), children: [
      if (saved.isNotEmpty) ...[
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: Text(tr('my_list'), style: t.titleMedium)),
        row(saved),
        const SizedBox(height: 16),
      ],
      if (recent.isNotEmpty) ...[
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: Text(tr('recent'), style: t.titleMedium)),
        row(recent),
      ],
    ]);
  }
}

class CreatorsView extends StatelessWidget {
  const CreatorsView({super.key});
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final pct = (remote.data['commission_pct'] as num?)?.toDouble() ?? 20;
    final keep = creatorShare(10, commissionPct: pct);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(tr('c_title'), style: t.headlineSmall),
      const SizedBox(height: 8),
      Text(tr('c_intro')),
      const SizedBox(height: 16),
      for (final (i, k) in ['c_step1', 'c_step2', 'c_step3', 'c_step4'].indexed)
        ListTile(contentPadding: EdgeInsets.zero, leading: CircleAvatar(child: Text('${i + 1}')), title: Text(tr(k))),
      Card(
        color: cs.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${tr('c_share')}: ${pct.round()}%', style: t.titleLarge?.copyWith(color: cs.onPrimaryContainer)),
            Text(tr('c_share_note'), style: TextStyle(color: cs.onPrimaryContainer)),
            const SizedBox(height: 8),
            Text('${tr('c_example')} \$${keep.toStringAsFixed(2)} ${tr('c_example2')}', style: TextStyle(color: cs.onPrimaryContainer)),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      Text(tr('c_rules'), style: t.bodySmall),
      const SizedBox(height: 16),
      FilledButton.icon(icon: const Icon(Icons.upload), label: Text(tr('submit')), onPressed: () => open(remote.data['submit_url'] as String)),
      const SizedBox(height: 8),
      if (sitePage('creators.html') != null)
        OutlinedButton.icon(icon: const Icon(Icons.description_outlined), label: Text(tr('terms')), onPressed: () => open(sitePage('creators.html')!)),
      const SizedBox(height: 8),
      OutlinedButton.icon(icon: const Icon(Icons.mail_outline), label: Text(tr('contact')), onPressed: () => open('mailto:$contactEmail?subject=Hikaya')),
    ]);
  }
}
