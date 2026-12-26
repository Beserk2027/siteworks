import 'package:material_ui/material_ui.dart';
import 'package:site_core/site_core.dart';
import 'package:url_launcher/url_launcher.dart';

import 'ai.dart';
import 'chat.dart';
import 'experts.dart';
import 'main.dart';
import 'store.dart';

const strings = {
  'en': {
    'experts': 'Experts', 'chats': 'Chats', 'no_chats': 'Your conversations will appear here. They stay on this phone.',
    'left_today': '{n} message left today|{n} messages left today', 'unlimited': 'Using your own key: no daily limit',
    'report': 'Report this answer', 'report_ask': 'Is this answer offensive, harmful or wrong? Your question and this answer will be sent to us to check.', 'report_send': 'Send report', 'report_ok': 'Thank you. The report was sent.', 'report_fail': 'The report could not be sent. Check your connection and try again.',
    'type_here': 'Ask in your own language…', 'send': 'Send', 'thinking': 'Thinking…',
    'err_limit': 'You have used today\'s free messages.', 'err_network': 'No connection. Check the internet and try again.',
    'err_busy': 'The AI service is busy right now. Try again in a minute.', 'err_key': 'Your key was refused. Check it in Settings → Your own AI key.',
    'err_setup': 'The free AI service is not switched on yet. Add your own free key in Settings to start now.',
    'watch_ad': 'Watch a short ad for more', 'go_pro': 'Get Pro', 'own_key': 'Your own AI key',
    'own_key_help': 'Paste a free key from one of these services for unlimited messages. The key stays on this phone and is sent only to that service.',
    'get_key': 'Get a free key', 'key': 'API key', 'remove_key': 'Remove key', 'saved': 'Saved',
    'pro_title': 'SiteAsk Pro', 'pro_points': '• More AI messages every day\n• No ads\n• Export chats as PDF',
    'export_pdf': 'Export PDF', 'new_chat': 'New chat', 'sponsored_by': 'Sponsored by',
    'disclaimer': 'AI can make mistakes. Check prices, laws and safety advice before you rely on them.',
    'delete_chat': 'Delete this chat?', 'reward_ok': 'Added more messages for today',
  },
  'ar': {
    'experts': 'الخبراء', 'chats': 'المحادثات', 'no_chats': 'ستظهر محادثاتك هنا، وهي محفوظة على هذا الهاتف فقط.',
    'unlimited': 'تستخدم مفتاحك الخاص: بلا حد يومي',
    'report': 'الإبلاغ عن هذه الإجابة', 'report_ask': 'هل هذه الإجابة مسيئة أو ضارة أو خاطئة؟ سيُرسل سؤالك وهذه الإجابة إلينا لمراجعتهما.', 'report_send': 'إرسال البلاغ', 'report_ok': 'شكراً لك. تم إرسال البلاغ.', 'report_fail': 'تعذر إرسال البلاغ. تحقق من الاتصال وحاول مرة أخرى.',
    'type_here': 'اسأل بلغتك…', 'send': 'إرسال', 'thinking': 'جارٍ التفكير…',
    'err_limit': 'استخدمت رسائلك المجانية لهذا اليوم.', 'err_network': 'لا يوجد اتصال. تحقق من الإنترنت وحاول مجدداً.',
    'err_busy': 'خدمة الذكاء الاصطناعي مشغولة الآن. حاول بعد دقيقة.', 'err_key': 'تم رفض مفتاحك. تحقق منه في الإعدادات ← مفتاحك الخاص.',
    'err_setup': 'الخدمة المجانية غير مفعّلة بعد. أضف مفتاحك المجاني في الإعدادات للبدء الآن.',
    'watch_ad': 'شاهد إعلاناً قصيراً للمزيد', 'go_pro': 'اشترك في برو', 'own_key': 'مفتاح الذكاء الاصطناعي الخاص بك',
    'own_key_help': 'الصق مفتاحاً مجانياً من إحدى هذه الخدمات لرسائل بلا حد. يبقى المفتاح على هاتفك ويُرسل فقط لتلك الخدمة.',
    'get_key': 'احصل على مفتاح مجاني', 'key': 'مفتاح API', 'remove_key': 'حذف المفتاح', 'saved': 'تم الحفظ',
    'pro_title': 'سايت آسك برو', 'pro_points': '• رسائل أكثر كل يوم\n• بدون إعلانات\n• تصدير المحادثات PDF',
    'export_pdf': 'تصدير PDF', 'new_chat': 'محادثة جديدة', 'sponsored_by': 'برعاية',
    'disclaimer': 'قد يخطئ الذكاء الاصطناعي. تحقق من الأسعار والقوانين ونصائح السلامة قبل الاعتماد عليها.',
    'delete_chat': 'حذف هذه المحادثة؟', 'reward_ok': 'تمت إضافة رسائل لهذا اليوم',
  },
};

const icons = <String, IconData>{
  'chat': Icons.chat_outlined,
  'request_quote': Icons.request_quote_outlined,
  'forum': Icons.forum_outlined,
  'translate': Icons.translate,
  'gavel': Icons.gavel_outlined,
  'calculate': Icons.calculate_outlined,
  'local_shipping': Icons.local_shipping_outlined,
  'health_and_safety': Icons.health_and_safety_outlined,
  'groups': Icons.groups_outlined,
  'campaign': Icons.campaign_outlined,
  'store': Icons.storefront_outlined,
  'build': Icons.build_outlined,
  'star': Icons.star_outline,
};

IconData iconFor(String name) => icons[name] ?? Icons.chat_outlined;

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
    Strings.register(strings);
  }

  Future<void> _open(Expert e, {Chat? chat, String? starter}) async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ChatPage(expert: e, chat: chat, starter: starter)));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Settings.instance,
      builder: (context, _) => SiteScaffold(
        config: config,
        actions: [
          IconButton(
            tooltip: tr('own_key'),
            icon: const Icon(Icons.key_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OwnKeyPage())),
          ),
        ],
        body: _tab == 0 ? _experts(context) : _chats(context),
        bottom: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.auto_awesome_outlined), label: tr('experts')),
            NavigationDestination(icon: const Icon(Icons.history), label: tr('chats')),
          ],
        ),
      ),
    );
  }

  Widget _experts(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final list = experts;
    return ListView(padding: const EdgeInsets.all(12), children: [
      const QuotaBar(),
      const SizedBox(height: 8),
      LayoutBuilder(builder: (context, box) {
        final cols = box.maxWidth > 700 ? 3 : 2;
        Widget card(Expert e) => Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _open(e),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(iconFor(e.icon), color: scheme.primary),
                  const SizedBox(height: 8),
                  Text(e.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(e.desc, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant), maxLines: 2, overflow: TextOverflow.ellipsis),
                  if (e.sponsor != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('${tr('sponsored_by')} ${e.sponsor}', style: TextStyle(fontSize: 11, color: scheme.tertiary)),
                    ),
                ]),
              ),
            ),
          );
        return Column(children: [
          for (var i = 0; i < list.length; i += cols)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (var c = 0; c < cols; c++) ...[
                    if (c > 0) const SizedBox(width: 8),
                    Expanded(child: i + c < list.length ? card(list[i + c]) : const SizedBox()),
                  ],
                ]),
              ),
            ),
        ]);
      }),
      const SizedBox(height: 12),
      Text(tr('disclaimer'), style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant), textAlign: TextAlign.center),
    ]);
  }

  Widget _chats(BuildContext context) {
    final chats = ChatStore.all();
    if (chats.isEmpty) {
      return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(tr('no_chats'), textAlign: TextAlign.center)));
    }
    final byId = {for (final e in experts) e.id: e};
    return ListView(children: [
      for (final c in chats)
        Dismissible(
          key: ValueKey(c.id),
          direction: DismissDirection.endToStart,
          background: Container(
              color: Colors.red.shade400,
              alignment: AlignmentDirectional.centerEnd,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: const Icon(Icons.delete, color: Colors.white)),
          confirmDismiss: (_) => showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              content: Text(tr('delete_chat')),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('cancel'))),
                TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('delete'))),
              ],
            ),
          ),
          onDismissed: (_) async {
            await ChatStore.delete(c.id);
            if (mounted) setState(() {});
          },
          child: ListTile(
            leading: Icon(iconFor(byId[c.expertId]?.icon ?? 'chat')),
            title: Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(byId[c.expertId]?.name ?? ''),
            onTap: () => _open(byId[c.expertId] ?? experts.first, chat: c),
          ),
        ),
    ]);
  }
}

/// Shows how many messages are left today, with the ways to get more.
class QuotaBar extends StatefulWidget {
  const QuotaBar({super.key});
  @override
  State<QuotaBar> createState() => _QuotaBarState();
}

class _QuotaBarState extends State<QuotaBar> {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (Quota.unlimited) {
      return Text(tr('unlimited'), style: TextStyle(color: scheme.primary), textAlign: TextAlign.center);
    }
    final pro = Settings.instance.proUnlocked;
    return Card(
      margin: EdgeInsets.zero,
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(Strings.isArabic
                    ? '${arabicCount(Quota.left, one: 'رسالة واحدة', two: 'رسالتان', few: 'رسائل', many: 'رسالة')} متبقية اليوم'
                    : pluralForm(tr('left_today'), Quota.left).replaceFirst('{n}', '${Quota.left}'), style: TextStyle(color: scheme.onPrimaryContainer, fontWeight: FontWeight.bold)),
            if (!pro) MoreMessagesButtons(onChanged: () => mounted ? setState(() {}) : null),
          ],
        ),
      ),
    );
  }
}

class MoreMessagesButtons extends StatelessWidget {
  const MoreMessagesButtons({super.key, this.onChanged});
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 4, children: [
      ValueListenableBuilder(
        valueListenable: Rewarded.ready,
        builder: (context, ready, _) => ready
            ? TextButton.icon(
                icon: const Icon(Icons.play_circle_outline, size: 18),
                label: Text(tr('watch_ad')),
                onPressed: () async {
                  if (await Rewarded.show()) {
                    await Quota.addBonus((remote.data['reward_bonus'] as num? ?? 10).toInt());
                    if (context.mounted) showNote(context, tr('reward_ok'));
                  }
                  onChanged?.call();
                },
              )
            : const SizedBox.shrink(),
      ),
      TextButton.icon(
        icon: const Icon(Icons.workspace_premium_outlined, size: 18),
        label: Text(tr('go_pro')),
        onPressed: () => showUnlockSheet(context, config, reason: '${tr('pro_title')}\n${tr('pro_points')}'),
      ),
    ]);
  }
}

class OwnKeyPage extends StatefulWidget {
  const OwnKeyPage({super.key});
  @override
  State<OwnKeyPage> createState() => _OwnKeyPageState();
}

class _OwnKeyPageState extends State<OwnKeyPage> {
  late String _provider = OwnKey.provider;
  late final _key = TextEditingController(text: OwnKey.key);
  bool _hidden = true;

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = providers;
    if (!list.any((p) => p['id'] == _provider) && list.isNotEmpty) _provider = list.first['id'] as String;
    final current = list.where((p) => p['id'] == _provider).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(tr('own_key'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(tr('own_key_help')),
        const SizedBox(height: 12),
        for (final p in list)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(_provider == p['id'] ? Icons.radio_button_checked : Icons.radio_button_unchecked),
            title: Text(p['name'] as String),
            onTap: () => setState(() => _provider = p['id'] as String),
          ),
        if (current?['key_url'] != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text('${tr('get_key')}: ${current!['name']}'),
              onPressed: () => launchUrl(Uri.parse(current['key_url'] as String), mode: LaunchMode.externalApplication),
            ),
          ),
        TextField(
          controller: _key,
          obscureText: _hidden,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: tr('key'),
            suffixIcon: IconButton(
              icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
              onPressed: () => setState(() => _hidden = !_hidden),
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () async {
            await OwnKey.save(_provider, _key.text);
            if (!context.mounted) return;
            showNote(context, tr('saved'));
            Navigator.pop(context);
          },
          child: Text(tr('save')),
        ),
        if (OwnKey.active)
          TextButton(
            onPressed: () async {
              await OwnKey.save(_provider, '');
              if (context.mounted) Navigator.pop(context);
            },
            child: Text(tr('remove_key')),
          ),
      ]),
    );
  }
}
