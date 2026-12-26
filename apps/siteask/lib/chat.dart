import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:site_core/site_core.dart';
import 'package:url_launcher/url_launcher.dart';

import 'ai.dart';
import 'experts.dart';
import 'home.dart';
import 'main.dart';
import 'store.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key, required this.expert, this.chat, this.starter});
  final Expert expert;
  final Chat? chat;
  final String? starter;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late Chat _chat = widget.chat ?? _fresh();
  final _input = TextEditingController();
  final _scroll = ScrollController();
  bool _busy = false;
  String? _error;

  Chat _fresh() => Chat(id: newId(), expertId: widget.expert.id, title: '', updated: 0, messages: []);

  @override
  void initState() {
    super.initState();
    if (widget.starter != null) _input.text = widget.starter!;
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _send([String? text]) async {
    final t = (text ?? _input.text).trim();
    if (t.isEmpty || _busy) return;
    setState(() {
      _error = null;
      _busy = true;
      _chat.messages.add(ChatMessage('user', t));
      if (_chat.title.isEmpty) _chat.title = t.length > 60 ? '${t.substring(0, 60)}…' : t;
      _input.clear();
    });
    _toEnd();
    try {
      final answer = await AiClient.reply(widget.expert, _chat.messages);
      _chat.messages.add(ChatMessage('assistant', answer));
      await ChatStore.save(_chat);
    } on AiError catch (e) {
      // Put the question back so nothing typed is lost.
      _chat.messages.removeLast();
      _input.text = t;
      _error = e.code;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    _toEnd();
  }

  Future<void> _report(ChatMessage answer, String question) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('report')),
        content: Text(tr('report_ask')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('report_send'))),
        ],
      ),
    );
    if (yes != true) return;
    final ok = await AiClient.report(expert: widget.expert.id, question: question, answer: answer.text);
    if (mounted) showNote(context, tr(ok ? 'report_ok' : 'report_fail'));
  }

  Future<void> _exportPdf() async {
    if (!await requirePro(context, config)) return;
    final theme = await PdfFonts.theme();
    final bytes = await buildPdfBytes(() => pw.Document(theme: theme)..addPage(pw.MultiPage(
      textDirection: Strings.isRtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
      build: (_) => [
        pw.Header(level: 0, child: pdfText('${widget.expert.name}: ${_chat.title}', style: const pw.TextStyle(fontSize: 18))),
        for (final m in _chat.messages) ...[
          pdfText(m.role == 'user' ? pick('Question', 'السؤال') : 'SiteAsk', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          for (final l in m.text.split('\n')) pdfText(l),
          pw.SizedBox(height: 10),
        ],
      ],
    )));
    await sharePdf(bytes, 'siteask-${_chat.id}.pdf');
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.expert;
    final msgs = _chat.messages;
    final lastAnswer = msgs.isNotEmpty && msgs.last.role == 'assistant' ? msgs.last.text : null;
    final sponsor = lastAnswer == null
        ? null
        : sponsorFor('${msgs.length >= 2 ? msgs[msgs.length - 2].text : ''} $lastAnswer');
    return SiteScaffold(
      config: config,
      showSettings: false,
      title: e.name,
      actions: [
        if (msgs.isNotEmpty) ...[
          IconButton(tooltip: tr('export_pdf'), icon: const Icon(Icons.picture_as_pdf_outlined), onPressed: _exportPdf),
          IconButton(
            tooltip: tr('new_chat'),
            icon: const Icon(Icons.add_comment_outlined),
            onPressed: () => setState(() {
              _chat = _fresh();
              _error = null;
            }),
          ),
        ],
      ],
      body: Column(children: [
        Expanded(
          child: ListView(controller: _scroll, padding: const EdgeInsets.all(12), children: [
            if (msgs.isEmpty) ..._intro(context, e),
            for (final (i, m) in msgs.indexed)
              _Bubble(message: m, onReport: () => _report(m, i > 0 ? msgs[i - 1].text : '')),
            if (sponsor != null) SponsorCard(sponsor: sponsor),
            if (_busy)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Row(children: [
                  const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                  const SizedBox(width: 8),
                  Text(tr('thinking')),
                ]),
              ),
            if (_error != null) _ErrorCard(code: _error!, onRetry: () => _send(), onChanged: () => setState(() {})),
          ]),
        ),
        _composer(context),
      ]),
    );
  }

  List<Widget> _intro(BuildContext context, Expert e) {
    final scheme = Theme.of(context).colorScheme;
    return [
      const SizedBox(height: 12),
      Icon(iconFor(e.icon), size: 40, color: scheme.primary),
      const SizedBox(height: 8),
      Text(e.desc, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
      if (e.sponsor != null)
        TextButton(
          onPressed: e.sponsorUrl == null
              ? null
              : () => launchUrl(Uri.parse(e.sponsorUrl!), mode: LaunchMode.externalApplication),
          child: Text('${tr('sponsored_by')} ${e.sponsor}'),
        ),
      const SizedBox(height: 16),
      for (final s in e.starters)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(alignment: AlignmentDirectional.centerStart, padding: const EdgeInsets.all(12)),
            onPressed: () => _send(s),
            child: Text(s),
          ),
        ),
      const SizedBox(height: 8),
      const QuotaBar(),
    ];
  }

  Widget _composer(BuildContext context) {
    return Material(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: TextField(
              controller: _input,
              minLines: 1,
              maxLines: 6,
              maxLength: 4000,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(hintText: tr('type_here'), counterText: '', border: InputBorder.none),
            ),
          ),
          IconButton.filled(
            tooltip: tr('send'),
            onPressed: _busy ? null : () => _send(),
            icon: const Icon(Icons.send),
          ),
        ]),
      ),
    );
  }
}

bool _rtl(String t) => RegExp(r'[\u0600-\u06FF]').hasMatch(t.length > 80 ? t.substring(0, 80) : t);

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.onReport});
  final ChatMessage message;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final mine = message.role == 'user';
    return Align(
      alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * (mine ? .8 : .95)),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          decoration: BoxDecoration(
            color: mine ? scheme.primaryContainer : scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SelectableText.rich(
              _rich(message.text, DefaultTextStyle.of(context).style),
              textDirection: _rtl(message.text) ? TextDirection.rtl : TextDirection.ltr,
            ),
            if (!mine)
              Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: tr('copy'),
                  icon: const Icon(Icons.copy, size: 18),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: _plain(message.text)));
                    showNote(context, tr('copied'));
                  },
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: tr('share'),
                  icon: const Icon(Icons.share_outlined, size: 18),
                  onPressed: () => shareText(_plain(message.text)),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: tr('report'),
                  icon: const Icon(Icons.flag_outlined, size: 18),
                  onPressed: onReport,
                ),
              ]),
          ]),
        ),
      ),
    );
  }
}

/// Shows **bold** and headings from the answer's light Markdown.
TextSpan _rich(String text, TextStyle base) {
  final spans = <TextSpan>[];
  final lines = _plainKeepBold(text).split('\n');
  for (var i = 0; i < lines.length; i++) {
    final parts = lines[i].split('**');
    for (var j = 0; j < parts.length; j++) {
      if (parts[j].isEmpty) continue;
      spans.add(TextSpan(text: parts[j], style: j.isOdd ? const TextStyle(fontWeight: FontWeight.bold) : null));
    }
    if (i < lines.length - 1) spans.add(const TextSpan(text: '\n'));
  }
  return TextSpan(style: base.copyWith(height: 1.4), children: spans);
}

String _plainKeepBold(String t) => t
    .replaceAllMapped(RegExp(r'^#{1,6}\s*(.*)$', multiLine: true), (m) => '**${m[1]}**')
    .replaceAllMapped(RegExp(r'^\s*[-*]\s+', multiLine: true), (_) => '• ')
    .replaceAll('****', '');

/// Answers use Markdown; show them as clean text that pastes well into
/// WhatsApp and email.
String _plain(String t) => t
    .replaceAllMapped(RegExp(r'\*\*(.+?)\*\*'), (m) => m[1]!)
    .replaceAllMapped(RegExp(r'^#{1,6}\s*', multiLine: true), (_) => '')
    .replaceAllMapped(RegExp(r'^\s*[-*]\s+', multiLine: true), (_) => '• ');

/// A clearly labelled sponsored or partner suggestion matched to the topic.
class SponsorCard extends StatelessWidget {
  const SponsorCard({super.key, required this.sponsor});
  final Map<String, dynamic> sponsor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    String text(String k) => pick(sponsor['${k}_en'] as String? ?? '', sponsor['${k}_ar'] as String? ?? '');
    final url = (sponsor['url'] as String?) ?? '';
    final label = pick(remote.data['disclosure'] as String? ?? '', remote.data['disclosure_ar'] as String? ?? '');
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: scheme.tertiaryContainer,
      child: InkWell(
        onTap: url.isEmpty
            ? null
            : () => launchUrl(Uri.parse(sitePage(url) ?? url), mode: LaunchMode.externalApplication),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: TextStyle(fontSize: 11, color: scheme.onTertiaryContainer)),
            const SizedBox(height: 4),
            Text(text('title'), style: TextStyle(fontWeight: FontWeight.bold, color: scheme.onTertiaryContainer)),
            if (text('text').isNotEmpty) Text(text('text'), style: TextStyle(color: scheme.onTertiaryContainer)),
          ]),
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.code, required this.onRetry, required this.onChanged});
  final String code;
  final VoidCallback onRetry;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr('err_$code'), style: TextStyle(color: scheme.onErrorContainer)),
          const SizedBox(height: 4),
          Wrap(spacing: 4, children: [
            if (code == 'limit') MoreMessagesButtons(onChanged: onChanged),
            if (code == 'network' || code == 'busy') TextButton(onPressed: onRetry, child: Text(tr('send'))),
            if (code == 'key' || code == 'setup' || code == 'limit')
              TextButton(
                onPressed: () async {
                  await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OwnKeyPage()));
                  onChanged();
                },
                child: Text(tr('own_key')),
              ),
          ]),
        ]),
      ),
    );
  }
}
