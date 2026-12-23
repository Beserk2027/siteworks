import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import 'app_config.dart';
import 'remote_config.dart';
import 'settings.dart';
import 'strings.dart';

/// The box at the top of an app's first screen that opens the "How to use"
/// video. It stays until the user closes it; the play button in the app bar
/// opens the same page afterwards.
class HowToBox extends StatelessWidget {
  const HowToBox({super.key, required this.config});
  final AppConfig config;

  /// Settings key; any value means the box was closed.
  static const closedKey = 'howto_closed';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Settings.instance,
      builder: (context, _) {
        if (Settings.instance.getString(closedKey) != null) return const SizedBox.shrink();
        final t = Theme.of(context);
        final cs = t.colorScheme;
        final wide = MediaQuery.sizeOf(context).width >= 600;
        void open() => HowToPage.open(context, config);
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: Material(
            color: cs.primary,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: open,
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(12, wide ? 14 : 8, 4, wide ? 14 : 8),
                child: Row(children: [
                  Container(
                    width: wide ? 56 : 44,
                    height: wide ? 56 : 44,
                    decoration: BoxDecoration(color: cs.onPrimary, shape: BoxShape.circle),
                    child: Icon(Icons.play_arrow_rounded, size: wide ? 42 : 34, color: cs.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(tr('how_watch'),
                          style: (wide ? t.textTheme.titleLarge : t.textTheme.titleMedium)
                              ?.copyWith(color: cs.onPrimary, fontWeight: FontWeight.w700)),
                      Text(tr('how_watch_sub'), style: t.textTheme.bodySmall?.copyWith(color: cs.onPrimary)),
                    ]),
                  ),
                  if (wide)
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: cs.onPrimary, foregroundColor: cs.primary),
                      onPressed: open,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(tr('how_play')),
                    ),
                  IconButton(
                    tooltip: tr('close'),
                    color: cs.onPrimary,
                    icon: const Icon(Icons.close),
                    onPressed: () => Settings.instance.setString(closedKey, 'yes'),
                  ),
                ]),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// "How to use" page: a short video from the website, with the same steps
/// written below it. The steps are built in, so they also work offline.
class HowToPage extends StatefulWidget {
  const HowToPage({super.key, required this.config});
  final AppConfig config;

  static Future<void> open(BuildContext context, AppConfig config) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => HowToPage(config: config)));

  /// The written steps of an app, as (English, Arabic).
  static Future<List<(String, String)>> steps(String appId) async {
    final all = jsonDecode(await rootBundle.loadString('packages/site_core/assets/howto.json')) as Map<String, dynamic>;
    return [for (final s in (all[appId] as List? ?? const [])) ((s as List)[0] as String, s[1] as String)];
  }

  @override
  State<HowToPage> createState() => _HowToPageState();
}

class _HowToPageState extends State<HowToPage> {
  VideoPlayerController? _video;
  bool _ready = false;
  bool _failed = false;
  List<(String, String)> _steps = [];

  @override
  void initState() {
    super.initState();
    HowToPage.steps(widget.config.appId).then((s) {
      if (mounted) setState(() => _steps = s);
    });
    _load();
  }

  Future<void> _load() async {
    final url = sitePage('howto/${widget.config.appId}.mp4');
    if (url == null) {
      setState(() => _failed = true);
      return;
    }
    final v = _video = VideoPlayerController.networkUrl(Uri.parse(url));
    try {
      await v.initialize();
      if (!mounted) return;
      setState(() => _ready = true);
      await v.play(); // the user has just asked to watch it
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _retry() {
    _video?.dispose();
    setState(() => _failed = false);
    _load();
  }

  @override
  void dispose() {
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final ar = Strings.isArabic;
    final v = _video;
    return Scaffold(
      appBar: AppBar(title: Text(tr('how_to'))),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .62),
              child: AspectRatio(
                aspectRatio: _ready ? v!.value.aspectRatio : 4 / 5,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: ColoredBox(
                    color: t.colorScheme.surfaceContainerHighest,
                    child: _ready
                        ? _Player(video: v!)
                        : _failed
                            ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                Padding(padding: const EdgeInsets.all(16), child: Text(tr('video_offline'), textAlign: TextAlign.center)),
                                TextButton.icon(onPressed: _retry, icon: const Icon(Icons.refresh), label: Text(tr('try_again'))),
                              ])
                            : const Center(child: CircularProgressIndicator()),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(tr('read_steps'), style: t.textTheme.titleMedium),
          const SizedBox(height: 4),
          for (var i = 0; i < _steps.length; i++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(child: Text('${i + 1}')),
              title: Text(ar ? _steps[i].$2 : _steps[i].$1),
            ),
        ]),
      ),
    );
  }
}

/// The video with a play button, tap to pause and a progress bar.
class _Player extends StatelessWidget {
  const _Player({required this.video});
  final VideoPlayerController video;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: video,
      builder: (context, value, _) => Semantics(
        button: true,
        label: tr(value.isPlaying ? 'pause' : 'play'),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => value.isPlaying ? video.pause() : video.play(),
          child: Stack(alignment: Alignment.center, children: [
            // In a browser the video would otherwise keep the taps for itself.
            Positioned.fill(child: IgnorePointer(child: VideoPlayer(video))),
            if (!value.isPlaying)
              const CircleAvatar(radius: 34, backgroundColor: Colors.black54, foregroundColor: Colors.white, child: Icon(Icons.play_arrow, size: 42)),
            Positioned(left: 0, right: 0, bottom: 0, child: VideoProgressIndicator(video, allowScrubbing: true)),
          ]),
        ),
      ),
    );
  }
}
