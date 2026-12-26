import 'package:material_ui/material_ui.dart';
import 'package:site_core/site_core.dart';
import 'package:url_launcher/url_launcher.dart';

import 'home.dart' show categories;
import 'main.dart';
import 'model.dart';
import 'service.dart';
import 'strings.dart';

FeedService get _svc => FeedService.instance;

/// Choose built-in sources, add your own, and set language and muted words.
class SourcesPage extends StatelessWidget {
  const SourcesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _svc,
      builder: (context, _) {
        final defaults = _svc.defaultSources;
        final custom = _svc.customSources;
        final langs = _svc.contentLangs;
        return Scaffold(
          appBar: AppBar(title: Text(tr('sources'))),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => showAddSource(context),
            icon: const Icon(Icons.add),
            label: Text(tr('add_source')),
          ),
          body: ListView(padding: const EdgeInsets.only(bottom: 88), children: [
            ListTile(
              title: Text(tr('content_lang')),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final l in _svc.availableLangs)
                    FilterChip(
                      label: Text(languageNames[l] ?? l),
                      selected: langs.contains(l),
                      onSelected: (_) => _svc.toggleLang(l),
                    ),
                ]),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.volume_off_outlined),
              title: Text(tr('muted')),
              subtitle: Text(_svc.muted.isEmpty ? tr('muted_hint') : _svc.muted.join(', '), maxLines: 2, overflow: TextOverflow.ellipsis),
              onTap: () => _editMuted(context),
            ),
            if (!Settings.instance.proUnlocked)
              ListTile(
                leading: const Icon(Icons.workspace_premium_outlined),
                title: Text(tr('pro_perks')),
                onTap: () => showUnlockSheet(context, config),
              ),
            _header(context, '${tr('my_sources')} (${custom.length}${Settings.instance.proUnlocked ? '' : '/$freeCustomSources'})'),
            for (final s in custom)
              SwitchListTile(
                value: s.on,
                onChanged: (v) => _svc.setOn(s, v),
                title: Text(s.name),
                subtitle: Text([
                  _typeLabel(s.type),
                  if (_svc.errors.containsKey(s.id)) tr('source_errors'),
                ].join(' · ')),
                secondary: IconButton(icon: const Icon(Icons.delete_outline), tooltip: tr('remove'), onPressed: () => _svc.removeCustom(s)),
              ),
            for (final cat in categories.where((c) => c != 'mine')) ...[
              if (defaults.any((s) => s.cat == cat && langs.contains(s.lang))) _header(context, tr('cat_$cat')),
              for (final s in defaults.where((s) => s.cat == cat && langs.contains(s.lang)))
                SwitchListTile(
                  value: s.on,
                  onChanged: (v) => _svc.setOn(s, v),
                  title: Text(s.name),
                  subtitle: Text('${languageNames[s.lang] ?? s.lang} · ${_typeLabel(s.type)}'),
                ),
            ],
            const Divider(),
            // Google Play asks news apps for a contact web address in the app.
            if (sitePage('privacy/globeline.html#contact') case final url?)
              ListTile(
                leading: const Icon(Icons.contact_support_outlined),
                title: Text(tr('contact')),
                onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
              ),
            ListTile(
              leading: const Icon(Icons.campaign_outlined),
              title: Text(tr('advertise')),
              onTap: () => launchUrl(Uri.parse('mailto:${_svc.advertiseEmail}?subject=Globeline%20advertising')),
            ),
          ]),
        );
      },
    );
  }

  Widget _header(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
      );

  String _typeLabel(SourceType t) => switch (t) {
        SourceType.rss => 'RSS',
        SourceType.youtube => 'YouTube',
        SourceType.bluesky => 'Bluesky',
        SourceType.mastodon => 'Mastodon',
      };

  Future<void> _editMuted(BuildContext context) async {
    final c = TextEditingController(text: _svc.muted.join('\n'));
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('muted')),
        content: TextField(controller: c, maxLines: 6, decoration: InputDecoration(helperText: tr('muted_hint'), helperMaxLines: 2)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('save'))),
        ],
      ),
    );
    if (ok == true) _svc.muted = c.text.split('\n');
  }
}

/// Asks for a website, feed, YouTube channel, Bluesky or Mastodon account and
/// adds it as a source.
Future<void> showAddSource(BuildContext context) async {
  if (!_svc.canAddCustom) {
    await showUnlockSheet(context, config, reason: tr('custom_limit'));
    if (!_svc.canAddCustom) return;
  }
  if (!context.mounted) return;
  final input = TextEditingController();
  final name = TextEditingController();
  String? error;
  var busy = false;
  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => AlertDialog(
        title: Text(tr('add_source')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: input,
            autofocus: true,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(helperText: tr('source_hint'), helperMaxLines: 3, errorText: error, errorMaxLines: 3),
          ),
          TextField(controller: name, decoration: InputDecoration(labelText: tr('source_name'))),
          if (busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('cancel'))),
          FilledButton(
            onPressed: busy
                ? null
                : () async {
                    set(() {
                      busy = true;
                      error = null;
                    });
                    final err = await _svc.addCustom(input.text, name: name.text);
                    if (!ctx.mounted) return;
                    if (err == null) {
                      Navigator.pop(ctx);
                      showNote(context, tr('added'));
                    } else {
                      set(() {
                        busy = false;
                        error = tr(err);
                      });
                    }
                  },
            child: Text(busy ? tr('adding') : tr('add')),
          ),
        ],
      ),
    ),
  );
}
