import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'unlock.dart';

import 'ads.dart';
import 'app_config.dart';
import 'billing.dart';
import 'currency.dart';
import 'currency_page.dart';
import 'how_to.dart';
import 'language_page.dart';
import 'languages.dart';
import 'license.dart';
import 'offers.dart';
import 'remote_config.dart';
import 'settings.dart';
import 'strings.dart';
import 'theme.dart';

/// Loads settings, ads and billing, then runs the app.
///
/// [prepare] runs once the settings are loaded and before anything is shown,
/// for example to bring data of an older version up to date.
Future<void> runSiteApp(AppConfig config, WidgetBuilder home, {Future<void> Function()? prepare}) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Settings.load();
  Settings.instance.appId = config.appId;
  await prepare?.call();
  await Billing.instance.init(config);
  if (config.isPaidApp) License.remote.refresh().then((_) => License.revalidate(config));
  Offers.nextStart();
  runApp(SiteApp(config: config, home: home));
  // After the first screen, so that a consent form has something behind it.
  Ads.init(config);
}

class SiteApp extends StatefulWidget {
  const SiteApp({super.key, required this.config, required this.home});
  final AppConfig config;
  final WidgetBuilder home;

  @override
  State<SiteApp> createState() => _SiteAppState();
}

class _SiteAppState extends State<SiteApp> {
  AppConfig get config => widget.config;
  WidgetBuilder get home => widget.home;

  // A browser fetches fonts that are not bundled (Chinese) after the first
  // screen is laid out, and Flutter keeps some widths measured without them,
  // which cuts texts short. Phones have these fonts from the start.
  int _fontsLoaded = 0;
  Timer? _fontsTimer;

  void _onFonts() {
    _fontsTimer?.cancel();
    _fontsTimer = Timer(const Duration(milliseconds: 200), () => setState(() => _fontsLoaded++));
  }

  @override
  void initState() {
    super.initState();
    if (kIsWeb) PaintingBinding.instance.systemFonts.addListener(_onFonts);
  }

  @override
  void dispose() {
    if (kIsWeb) PaintingBinding.instance.systemFonts.removeListener(_onFonts);
    _fontsTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Settings.instance,
      builder: (context, _) {
        final lang = Settings.instance.languageCode;
        return MaterialApp(
          title: appTitle(config),
          debugShowCheckedModeBanner: false,
          theme: buildTheme(config.seedColor, Brightness.light, fontsLoaded: _fontsLoaded),
          darkTheme: buildTheme(config.seedColor, Brightness.dark, fontsLoaded: _fontsLoaded),
          locale: Locale(lang),
          supportedLocales: [for (final l in appLanguages) Locale(l.$1)],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Builder(builder: home),
          builder: (_, child) => CurrencyScope(currency: Settings.instance.currency, child: child!),
        );
      },
    );
  }
}

/// App name in the current language.
String appTitle(AppConfig c) => pick(c.appName, c.appNameAr);

/// A screen with the app bar, a settings button and the banner slot.
class SiteScaffold extends StatelessWidget {
  const SiteScaffold({
    super.key,
    required this.config,
    required this.body,
    this.title,
    this.actions = const [],
    this.floatingActionButton,
    this.showSettings = true,
    this.bottom,
  });

  final AppConfig config;
  final Widget body;
  final String? title;
  final List<Widget> actions;
  final Widget? floatingActionButton;
  final bool showSettings;

  /// Optional navigation bar shown above the banner.
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    // Pages opened from the home screen can have long titles and need the room.
    final home = showSettings && !(ModalRoute.of(context)?.canPop ?? false);
    return Scaffold(
      appBar: AppBar(
        title: home
            ? FittedBox(fit: BoxFit.scaleDown, child: Text(title ?? appTitle(config)))
            : Text(title ?? appTitle(config)),
        actions: [
          ...actions,
          if (home) const LanguageButton(),
          if (home)
            IconButton(
              tooltip: tr('how_to'),
              icon: const Icon(Icons.play_circle_outline),
              onPressed: () => HowToPage.open(context, config),
            ),
          if (showSettings)
            IconButton(
              tooltip: tr('settings'),
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => SettingsPage(config: config))),
            ),
        ],
      ),
      body: SafeArea(
        child: home
            ? Column(children: [HowToBox(config: config), Expanded(child: body)])
            : body,
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [?bottom, BannerSlot(config: config, offers: home)],
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.config, this.extra = const []});
  final AppConfig config;
  final List<Widget> extra;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // Products Google Play offers now. In a Play build, an offer that is not
  // set up in Play Console yet stays hidden instead of leading nowhere.
  final _offered = <String>{};
  bool _adChoices = false;

  bool _offers(String? id) => id != null && (!widget.config.usePlayBilling || kIsWeb || _offered.contains(id));

  @override
  void initState() {
    super.initState();
    if (widget.config.usePlayBilling && !kIsWeb) {
      for (final id in [widget.config.proProductId, widget.config.removeAdsProductId].nonNulls) {
        Billing.instance.priceOf(id).then((p) {
          if (p != null && mounted) setState(() => _offered.add(id));
        });
      }
    }
    Ads.privacyChoices.then((v) {
      if (v && mounted) setState(() => _adChoices = true);
    });
    Billing.instance.results.listen((ok) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr(ok ? 'thanks' : 'purchase_failed'))));
    });
  }

  Future<void> _buy(String id) async {
    final ok = await Billing.instance.buy(id);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('store_unavailable'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Settings.instance;
    final c = widget.config;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text(tr('settings'))),
        body: ListView(
          children: [
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(tr('language')),
              subtitle: Text(languageName(s.languageCode)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => LanguagePage.open(context),
            ),
            if (c.showCurrency)
              ListTile(
                leading: const Icon(Icons.payments_outlined),
                title: Text(tr('currency')),
                subtitle: Text(currencyLabel(s.currency)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async => s.currency = await CurrencyPage.open(context, s.currency) ?? s.currency,
              ),
            if (c.showUnits)
            ListTile(
              leading: const Icon(Icons.straighten),
              title: Text(tr('units')),
              trailing: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: true, label: Text(tr('metric'))),
                  ButtonSegment(value: false, label: Text(tr('imperial'))),
                ],
                selected: {s.metric},
                onSelectionChanged: (v) => s.metric = v.first,
              ),
            ),
            ...widget.extra,
            if (c.isPaidApp && (s.proUnlocked || _offers(c.proProductId)))
              ListTile(
                leading: const Icon(Icons.workspace_premium_outlined),
                title: Text(tr('full_version')),
                trailing: s.proUnlocked ? Text(tr('unlocked')) : null,
                onTap: s.proUnlocked ? null : () => showUnlockSheet(context, c),
              ),
            if (c.adsEnabled &&
                Ads.started &&
                _offers(c.removeAdsProductId) &&
                !s.adsRemoved)
              ListTile(
                leading: const Icon(Icons.block),
                title: Text(tr('remove_ads')),
                onTap: () => _buy(c.removeAdsProductId!),
              ),
            if (c.usePlayBilling && !kIsWeb && (c.isPaidApp || c.removeAdsProductId != null))
              ListTile(
                leading: const Icon(Icons.restore),
                title: Text(tr('restore')),
                onTap: Billing.instance.restore,
              ),
            if (_adChoices)
              ListTile(
                leading: const Icon(Icons.tune),
                title: Text(tr('ad_choices')),
                onTap: Ads.showPrivacyChoices,
              ),
            if (c.privacyPolicyUrl != null && sitePage(c.privacyPolicyUrl!) != null)
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(tr('privacy')),
                onTap: () => launchUrl(Uri.parse(sitePage(c.privacyPolicyUrl!)!),
                    mode: LaunchMode.externalApplication),
              ),
          ],
        ),
      ),
    );
  }
}
