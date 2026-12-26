import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_config.dart';
import 'remote_config.dart';
import 'settings.dart';
import 'strings.dart';

/// One line in the space under the home screen: one of our own apps, or a
/// partner we earn from.
class Offer {
  const Offer(this.id, this.en, this.ar, this.textEn, this.textAr, this.icon, this.color, {this.url, this.partner = false});
  final String id, en, ar, textEn, textAr;
  final IconData icon;
  final int color;

  /// Null for our own apps, which open their page on the website.
  final String? url;
  final bool partner;
}

/// Our own apps. Selling one of these is what the free apps earn before
/// Google shows ads in them.
const ownApps = <Offer>[
  Offer('sitequote', 'SiteQuote', 'سايت كوت للعروض', 'Make a quotation PDF in a minute', 'اصنع عرض سعر PDF في دقيقة',
      Icons.request_quote_outlined, 0xFF1E5AA8),
  Offer('crewclock', 'CrewClock', 'كرو كلوك للحضور', 'Attendance and wage sheets in seconds', 'كشوف الحضور والأجور في ثوانٍ',
      Icons.groups_outlined, 0xFF2E7D32),
  Offer('punchpro', 'PunchPro', 'بانش برو للملاحظات', 'Snag lists with photos on the plan', 'قوائم ملاحظات مع صور على المخطط',
      Icons.checklist, 0xFFC0392B),
  Offer('sitebook', 'SiteBook', 'سايت بوك ليوميات الموقع', 'Your daily site diary in two minutes', 'يومية الموقع في دقيقتين',
      Icons.menu_book_outlined, 0xFF37474F),
  Offer('siteask', 'SiteAsk AI', 'سايت آسك للذكاء الاصطناعي', 'AI help with quotes, emails and site questions',
      'مساعد ذكي للعروض والرسائل وأسئلة الموقع', Icons.chat_outlined, 0xFF5E35B1),
  Offer('healthkitchen', 'Health Kitchen', 'مطبخ الصحة', 'Healthy recipes with photos and videos', 'وصفات صحية مع صور وفيديوهات',
      Icons.restaurant_menu, 0xFF2E7D32),
];

/// The apps suggested to people who are not using a work app.
const _everyday = {'healthkitchen', 'siteask'};
const _everydayApps = {'globeline', 'hikaya', 'healthkitchen'};

/// Partner offers and Google Play links live on the website (offers.json), so
/// they can change without a new app version.
class Offers {
  static RemoteConfig remote = RemoteConfig(configUrl('offers.json'), {'partners': <dynamic>[], 'play_links': <String, dynamic>{}});

  static const _countKey = 'offer_count', _hideKey = 'offer_hidden_until';

  /// Moves on to the next offer; called once at each start of an app.
  static Future<void> nextStart() async {
    await Settings.instance.setInt(_countKey, Settings.instance.getInt(_countKey) + 1);
    await remote.refresh();
  }

  /// What may be shown in [appId]. A Google Play build ([play]) only links to
  /// Google Play and to partners marked for it, never to our website, where
  /// apps are sold with another checkout.
  static List<Offer> forApp(String appId, {bool play = playBuild}) {
    final links = (remote.data['play_links'] as Map?) ?? const {};
    final everyday = _everydayApps.contains(appId);
    return [
      for (final raw in (remote.data['partners'] as List?) ?? const [])
        if (raw is Map &&
            '${raw['url'] ?? ''}'.startsWith('https://') &&
            ((raw['apps'] as List?) ?? const []).contains(appId) &&
            (!play || raw['play'] == true))
          Offer('partner', '${raw['title_en'] ?? ''}', '${raw['title_ar'] ?? ''}', '${raw['text_en'] ?? ''}',
              '${raw['text_ar'] ?? ''}', Icons.handshake_outlined, 0xFF00796B,
              url: raw['url'] as String, partner: true),
      for (final a in ownApps)
        if (a.id != appId && (everyday ? _everyday.contains(a.id) : a.id != 'healthkitchen'))
          if (!play)
            a
          else if ('${links[a.id] ?? ''}'.startsWith('https://play.google.com/'))
            Offer(a.id, a.en, a.ar, a.textEn, a.textAr, a.icon, a.color, url: links[a.id] as String),
    ];
  }

  static bool get hidden => DateTime.now().millisecondsSinceEpoch < Settings.instance.getInt(_hideKey);

  /// Closing an offer keeps all of them away for a week.
  static Future<void> hide() => Settings.instance
      .setInt(_hideKey, DateTime.now().add(const Duration(days: 7)).millisecondsSinceEpoch);

  static Offer? pickFor(String appId) {
    final all = forApp(appId);
    return hidden || all.isEmpty ? null : all[Settings.instance.getInt(_countKey) % all.length];
  }

  static String? link(Offer o) => o.url ?? sitePage('about/${o.id}.html');
}

class OfferCard extends StatefulWidget {
  const OfferCard({super.key, required this.config});
  final AppConfig config;

  @override
  State<OfferCard> createState() => _OfferCardState();
}

class _OfferCardState extends State<OfferCard> {
  @override
  Widget build(BuildContext context) {
    final offer = Offers.pickFor(widget.config.appId);
    final link = offer == null ? null : Offers.link(offer);
    if (offer == null || link == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Material(
        color: theme.colorScheme.surfaceContainerHigh,
        child: ListTile(
          dense: true,
          contentPadding: const EdgeInsetsDirectional.only(start: 12),
          leading: CircleAvatar(
            radius: 18,
            backgroundColor: Color(offer.color),
            child: Icon(offer.icon, size: 20, color: Colors.white),
          ),
          title: Text(pick(offer.en, offer.ar), maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            '${tr(offer.partner ? 'offer_partner' : 'offer_own')} · ${pick(offer.textEn, offer.textAr)}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: IconButton(
            tooltip: tr('close'),
            icon: const Icon(Icons.close, size: 18),
            onPressed: () async {
              await Offers.hide();
              if (mounted) setState(() {});
            },
          ),
          onTap: () => launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication),
        ),
      ),
    );
  }
}
