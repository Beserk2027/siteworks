import 'package:material_ui/material_ui.dart';
import 'package:site_core/site_core.dart';
import 'package:url_launcher/url_launcher.dart';

import 'model.dart';
import 'service.dart';

FeedService get _svc => FeedService.instance;

/// Short marks drawn on each network's tile.
const _glyph = {
  'x': 'X',
  'facebook': 'f',
  'instagram': 'IG',
  'tiktok': 'TT',
  'youtube': '▶',
  'snapchat': 'SC',
  'whatsapp': 'WA',
  'telegram': 'TG',
  'threads': '@',
  'linkedin': 'in',
  'pinterest': 'P',
  'reddit': 'R',
  'bluesky': 'BS',
  'mastodon': 'M',
  'twitch': 'TW',
  'kick': 'K',
  'discord': 'DC',
  'tumblr': 't',
  'substack': 'S',
  'medium': 'Me',
};

Future<void> _open(String url, {bool inApp = false}) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return;
  if (inApp && await launchUrl(uri, mode: LaunchMode.inAppBrowserView)) return;
  if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    await launchUrl(uri);
  }
}

class PlatformAvatar extends StatelessWidget {
  const PlatformAvatar({super.key, required this.platform, this.size = 40});
  final SocialPlatform platform;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: Color(platform.color), shape: BoxShape.circle),
    child: Text(
      _glyph[platform.id] ?? platform.name.substring(0, 1),
      textDirection: TextDirection.ltr,
      style: TextStyle(color: platform.dark ? Colors.black : Colors.white, fontWeight: FontWeight.bold, fontSize: size * 0.36),
    ),
  );
}

/// Every social network in one place: open any of them, keep the accounts
/// you follow one tap away, and bring posts from open networks into the feed.
class SocialView extends StatelessWidget {
  const SocialView({super.key});

  @override
  Widget build(BuildContext context) {
    final ar = Strings.isArabic;
    final list = _svc.social;
    final suggestions = _svc.suggestions.take(12).toList();
    final theme = Theme.of(context);
    Widget header(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
      child: Text(t, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
    );
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddAccount(context),
        icon: const Icon(Icons.person_add_alt),
        label: Text(tr('add_account')),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          header(tr('networks')),
          SizedBox(
            height: 172,
            child: GridView.count(
              scrollDirection: Axis.horizontal,
              crossAxisCount: 2,
              childAspectRatio: 86 / 74,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                for (final p in platforms)
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _open(p.home),
                    onLongPress: () => showAddAccount(context, platform: p.id),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          PlatformAvatar(platform: p, size: 44),
                          const SizedBox(height: 4),
                          Text(p.label(ar), maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.labelSmall),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (list.isNotEmpty) header('${tr('your_accounts')} (${list.length})'),
          for (var i = 0; i < list.length; i++) _accountTile(context, i, list[i], ar),
          if (list.isEmpty) Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: Text(tr('empty_social'))),
          if (suggestions.isNotEmpty) ...[
            header(tr('suggested')),
            for (final s in suggestions)
              ListTile(
                leading: PlatformAvatar(platform: platformById('${s['p']}')),
                title: Text('${(ar ? s['n_ar'] : null) ?? s['n'] ?? s['u']}'),
                subtitle: Text('${platformById('${s['p']}').label(ar)} · ${platformById('${s['p']}').cleanUser('${s['u']}')}'),
                onTap: () => _open(platformById('${s['p']}').profileUrl('${s['u']}')),
                trailing: TextButton(
                  onPressed: () async {
                    final note = await _svc.addSocial(
                      '${s['p']}',
                      '${s['u']}',
                      '${(ar ? s['n_ar'] : null) ?? s['n'] ?? ''}',
                      inFeed: platformById('${s['p']}').feedable,
                    );
                    if (note != null && context.mounted) showNote(context, tr(note));
                  },
                  child: Text(tr('follow')),
                ),
              ),
          ],
          Card(
            margin: const EdgeInsets.fromLTRB(12, 20, 12, 0),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(child: Text(tr('social_info'), style: theme.textTheme.bodySmall)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _accountTile(BuildContext context, int i, Map<String, dynamic> a, bool ar) {
    final p = platformById('${a['p']}');
    final name = '${a['n'] ?? ''}'.isNotEmpty ? '${a['n']}' : p.cleanUser('${a['u']}');
    final url = p.profileUrl('${a['u']}');
    return ListTile(
      leading: PlatformAvatar(platform: p),
      title: Text(name),
      subtitle: Text([p.label(ar), if (a['src'] != null) tr('in_feed')].join(' · ')),
      onTap: () => _open(url),
      trailing: PopupMenuButton<String>(
        onSelected: (v) {
          if (v == 'browser') _open(url, inApp: true);
          if (v == 'remove') _svc.removeSocial(i);
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'browser', child: Text(tr('open_browser'))),
          PopupMenuItem(value: 'remove', child: Text(tr('remove'))),
        ],
      ),
    );
  }
}

/// Asks for a network and an account, and saves it. For networks with public
/// feeds, the reader can choose to see the account's posts in the feed.
Future<void> showAddAccount(BuildContext context, {String? platform}) async {
  var pid = platform ?? platforms.first.id;
  var inFeed = true;
  final user = TextEditingController();
  final label = TextEditingController();
  final ar = Strings.isArabic;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) {
        final p = platformById(pid);
        return AlertDialog(
          title: Text(tr('add_account')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: pid,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: tr('platform')),
                  items: [
                    for (final x in platforms)
                      DropdownMenuItem(
                        value: x.id,
                        child: Row(
                          children: [
                            PlatformAvatar(platform: x, size: 24),
                            const SizedBox(width: 10),
                            Text(x.label(ar)),
                          ],
                        ),
                      ),
                  ],
                  onChanged: (v) => set(() => pid = v ?? pid),
                ),
                TextField(
                  controller: user,
                  autofocus: platform != null,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(labelText: tr('username'), helperText: tr('hint_${p.hint}'), helperMaxLines: 2),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: label,
                  decoration: InputDecoration(labelText: tr('label')),
                ),
                if (p.feedable)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: inFeed,
                    onChanged: (v) => set(() => inFeed = v),
                    title: Text(tr('show_in_feed')),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('cancel'))),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('add'))),
          ],
        );
      },
    ),
  );
  if (ok != true || user.text.trim().isEmpty) return;
  final note = await _svc.addSocial(pid, user.text, label.text, inFeed: inFeed);
  if (context.mounted) showNote(context, tr(note ?? 'account_added'));
}
