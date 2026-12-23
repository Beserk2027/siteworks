import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:site_core/site_core.dart';
import 'package:url_launcher/url_launcher.dart';

import 'main.dart';
import 'model.dart';
import 'service.dart';
import 'sources_page.dart';
import 'strings.dart';

FeedService get _svc => FeedService.instance;

const categories = ['world', 'mideast', 'asia', 'europe', 'americas', 'africa', 'business', 'tech', 'sports', 'science', 'video', 'mine'];

/// Languages written right to left.
const rtlLangs = {'ar', 'fa', 'ur', 'he'};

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
    Strings.register(globelineStrings);
    _svc.init().then((_) => _svc.refresh());
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _svc,
      builder: (context, _) {
        // Not const, so each view rebuilds when the feed changes.
        final pages = [FeedView(key: const ValueKey(0)), TopView(), SocialView(), SavedView()];
        return SiteScaffold(
          config: config,
          actions: [
            IconButton(
              tooltip: tr('sources'),
              icon: const Icon(Icons.rss_feed),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SourcesPage())),
            ),
          ],
          body: pages[_tab],
          bottom: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: [
              NavigationDestination(icon: const Icon(Icons.view_agenda_outlined), label: tr('feed')),
              NavigationDestination(icon: const Icon(Icons.local_fire_department_outlined), label: tr('top')),
              NavigationDestination(icon: const Icon(Icons.people_outline), label: tr('social')),
              NavigationDestination(icon: const Icon(Icons.bookmark_outline), label: tr('saved')),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------

String timeAgo(DateTime? t) {
  if (t == null) return '';
  final d = DateTime.now().toUtc().difference(t);
  if (d.inMinutes < 1) return tr('just_now');
  if (d.inHours < 1) return '${tr('ago')}${d.inMinutes}${tr('m_ago')}';
  if (d.inDays < 1) return '${tr('ago')}${d.inHours}${tr('h_ago')}';
  return '${tr('ago')}${d.inDays}${tr('d_ago')}';
}

Future<void> openLink(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return;
  if (!await launchUrl(uri, mode: LaunchMode.inAppBrowserView)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class FeedView extends StatefulWidget {
  const FeedView({super.key, this.sourceId});
  final String? sourceId;
  @override
  State<FeedView> createState() => _FeedViewState();
}

class _FeedViewState extends State<FeedView> {
  String? _cat;

  @override
  Widget build(BuildContext context) {
    final items = _svc.timeline(cat: _cat, sourceId: widget.sourceId);
    final featured = _svc.featured;
    final failing = _svc.errors.length;
    return Column(children: [
      if (widget.sourceId == null)
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(label: Text(tr('all')), selected: _cat == null, onSelected: (_) => setState(() => _cat = null)),
              ),
              for (final c in categories)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(label: Text(tr('cat_$c')), selected: _cat == c, onSelected: (_) => setState(() => _cat = c)),
                ),
            ],
          ),
        ),
      if (_svc.loading) const LinearProgressIndicator(minHeight: 2),
      Expanded(
        child: RefreshIndicator(
          onRefresh: _svc.refresh,
          child: items.isEmpty
              ? ListView(children: [
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: _svc.loading
                        ? const Center(child: CircularProgressIndicator())
                        : Text(tr('empty_feed'), textAlign: TextAlign.center),
                  ),
                ])
              : ListView.builder(
                  itemCount: items.length + (featured.isNotEmpty ? 1 : 0) + 1,
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                        child: Text(
                          [
                            if (_svc.updated != null) '${tr('updated')}: ${timeAgo(_svc.updated!.toUtc())}',
                            if (failing > 0) '${tr('feed_failed')} ($failing)',
                          ].join(' · '),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      );
                    }
                    var idx = i - 1;
                    if (featured.isNotEmpty) {
                      final adAt = items.length < 4 ? items.length : 4;
                      if (idx == adAt) return SponsoredCard(data: featured[DateTime.now().hour % featured.length]);
                      if (idx > adAt) idx -= 1;
                    }
                    return StoryCard(item: items[idx]);
                  },
                ),
        ),
      ),
    ]);
  }
}

class StoryCard extends StatelessWidget {
  const StoryCard({super.key, required this.item, this.dense = false});
  final FeedItem item;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final src = _svc.sourceById(item.sourceId);
    final theme = Theme.of(context);
    final rtl = rtlLangs.contains(src?.lang);
    final meta = '${src?.name ?? ''}  ·  ${timeAgo(item.published)}';
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openLink(item.link),
        onLongPress: () => _menu(context),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(meta, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary)),
                  const SizedBox(height: 4),
                  Text(item.title, style: theme.textTheme.titleMedium, maxLines: 3, overflow: TextOverflow.ellipsis),
                  if (!dense && item.summary.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(item.summary, style: theme.textTheme.bodySmall, maxLines: 3, overflow: TextOverflow.ellipsis),
                  ],
                ]),
              ),
              if (item.image != null && !dense) ...[
                const SizedBox(width: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(item.image!, width: 88, height: 88, fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox(width: 0, height: 0)),
                ),
              ],
              Column(children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: Icon(_svc.isSaved(item) ? Icons.bookmark : Icons.bookmark_border, size: 20),
                  tooltip: tr('save_story'),
                  onPressed: () => toggleSave(context, item),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.share_outlined, size: 20),
                  tooltip: tr('share'),
                  onPressed: () => SharePlus.instance.share(ShareParams(text: '${item.title}\n${item.link}')),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  void _menu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: const Icon(Icons.open_in_new), title: Text(tr('open')), onTap: () {
            Navigator.pop(ctx);
            openLink(item.link);
          }),
          ListTile(leading: const Icon(Icons.copy), title: Text(tr('copy')), onTap: () {
            Clipboard.setData(ClipboardData(text: item.link));
            Navigator.pop(ctx);
          }),
          ListTile(leading: const Icon(Icons.filter_list), title: Text(tr('more_from')), onTap: () {
            Navigator.pop(ctx);
            final s = _svc.sourceById(item.sourceId);
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => SiteScaffold(config: config, title: s?.name, showSettings: false, body: ListenableBuilder(listenable: _svc, builder: (_, _) => FeedView(sourceId: item.sourceId))),
            ));
          }),
        ]),
      ),
    );
  }
}

Future<void> toggleSave(BuildContext context, FeedItem item) async {
  if (!_svc.isSaved(item) && !_svc.canSave) {
    await showUnlockSheet(context, config, reason: tr('saved_limit'));
    if (!_svc.canSave) return;
  }
  await _svc.toggleSaved(item);
}

class SponsoredCard extends StatelessWidget {
  const SponsoredCard({super.key, required this.data});
  final Map<String, dynamic> data;
  @override
  Widget build(BuildContext context) {
    final ar = Strings.isArabic;
    final title = (ar ? data['title_ar'] : null) ?? data['title'] ?? '';
    final body = (ar ? data['body_ar'] : null) ?? data['body'] ?? '';
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      color: theme.colorScheme.secondaryContainer,
      child: ListTile(
        onTap: data['url'] == null ? null : () => launchUrl(Uri.parse(data['url'] as String), mode: LaunchMode.externalApplication),
        leading: data['image'] == null
            ? null
            : ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.network(data['image'] as String, width: 48, height: 48, fit: BoxFit.cover)),
        title: Text('$title'),
        subtitle: Text('${tr('sponsored')}${body.toString().isEmpty ? '' : ' · $body'}'),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class TopView extends StatelessWidget {
  const TopView({super.key});
  @override
  Widget build(BuildContext context) {
    final stories = topStories(_svc.timeline()).take(40).toList();
    return RefreshIndicator(
      onRefresh: _svc.refresh,
      child: stories.isEmpty
          ? ListView(children: [Padding(padding: const EdgeInsets.all(32), child: Text(tr('empty_top'), textAlign: TextAlign.center))])
          : ListView.builder(
              itemCount: stories.length,
              itemBuilder: (context, i) {
                final s = stories[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  child: ExpansionTile(
                    shape: const Border(),
                    leading: CircleAvatar(child: Text('${s.outlets}')),
                    title: Text(s.lead.title, maxLines: 3, overflow: TextOverflow.ellipsis),
                    subtitle: Text('${Strings.isArabic ? arabicCount(s.outlets, one: 'مصدر واحد', two: 'مصدران', few: 'مصادر', many: 'مصدراً') : '${s.outlets} ${tr('outlets')}'} · ${timeAgo(s.lead.published)}'),
                    children: [for (final it in s.items) StoryCard(item: it, dense: true)],
                  ),
                );
              },
            ),
    );
  }
}

// ---------------------------------------------------------------------------

class SocialView extends StatelessWidget {
  const SocialView({super.key});
  @override
  Widget build(BuildContext context) {
    final list = _svc.social;
    final socialSources = _svc.customSources.where((s) => s.type != SourceType.rss).length;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context),
        icon: const Icon(Icons.person_add_alt),
        label: Text(tr('add_account')),
      ),
      body: ListView(padding: const EdgeInsets.only(bottom: 88), children: [
        if (list.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(tr('empty_social'), textAlign: TextAlign.center)),
        for (var i = 0; i < list.length; i++)
          ListTile(
            leading: CircleAvatar(child: Text(platformById(list[i]['p'] as String).name.substring(0, 1))),
            title: Text((list[i]['n'] as String?)?.isNotEmpty == true ? list[i]['n'] as String : list[i]['u'] as String),
            subtitle: Text(platformById(list[i]['p'] as String).name),
            onTap: () => launchUrl(Uri.parse(platformById(list[i]['p'] as String).profileUrl(list[i]['u'] as String)),
                mode: LaunchMode.externalApplication),
            trailing: IconButton(icon: const Icon(Icons.close), tooltip: tr('remove'), onPressed: () => _svc.removeSocial(i)),
          ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.dynamic_feed),
          title: Text(tr('follow_tip')),
          subtitle: socialSources > 0 ? Text('${tr('cat_mine')}: $socialSources') : null,
          onTap: () => showAddSource(context),
        ),
      ]),
    );
  }

  Future<void> _add(BuildContext context) async {
    var platform = platforms.first.id;
    final user = TextEditingController();
    final label = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(tr('add_account')),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
              initialValue: platform,
              decoration: InputDecoration(labelText: tr('platform')),
              items: [for (final p in platforms) DropdownMenuItem(value: p.id, child: Text(p.name))],
              onChanged: (v) => set(() => platform = v ?? platform),
            ),
            TextField(controller: user, decoration: InputDecoration(labelText: tr('username'))),
            TextField(controller: label, decoration: InputDecoration(labelText: tr('label'))),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('cancel'))),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('add'))),
          ],
        ),
      ),
    );
    if (ok == true && user.text.trim().isNotEmpty) await _svc.addSocial(platform, user.text, label.text);
  }
}

// ---------------------------------------------------------------------------

class SavedView extends StatelessWidget {
  const SavedView({super.key});
  @override
  Widget build(BuildContext context) {
    final list = _svc.saved;
    if (list.isEmpty) return Center(child: Padding(padding: const EdgeInsets.all(32), child: Text(tr('empty_saved'), textAlign: TextAlign.center)));
    return ListView(children: [for (final it in list) StoryCard(item: it)]);
  }
}
