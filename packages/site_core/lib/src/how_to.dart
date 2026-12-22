import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import 'app_config.dart';
import 'remote_config.dart';
import 'strings.dart';

/// "How to use" page: a short video from the website, with the same steps
/// written below it. The steps are built in, so they also work offline.
class HowToPage extends StatefulWidget {
  const HowToPage({super.key, required this.config});
  final AppConfig config;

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
      if (mounted) setState(() => _ready = true);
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
