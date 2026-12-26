import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'ads.dart';
import 'app_config.dart';
import 'billing.dart';
import 'json_store.dart';
import 'license.dart';
import 'settings.dart';
import 'strings.dart';

/// Shows the ways to unlock the paid version: Google Play (when enabled on
/// Android), or buying on the web and entering the licence key.
///
/// With [bonus], a person can also watch an ad to continue once; the sheet
/// then returns true.
Future<bool?> showUnlockSheet(BuildContext context, AppConfig config,
    {String? reason, AdBonus? bonus}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
      child: _UnlockBody(config: config, reason: reason, bonus: bonus),
    ),
  );
}

/// True when the user may use a paid feature; otherwise opens the unlock
/// sheet and returns false, or true when the user earned a [bonus] there.
Future<bool> requirePro(BuildContext context, AppConfig config, {AdBonus? bonus}) async {
  if (Settings.instance.proUnlocked) return true;
  final earned = await showUnlockSheet(context, config, reason: tr('free_limit'), bonus: bonus);
  return earned == true || Settings.instance.proUnlocked;
}

class _UnlockBody extends StatefulWidget {
  const _UnlockBody({required this.config, this.reason, this.bonus});
  final AppConfig config;
  final String? reason;
  final AdBonus? bonus;
  @override
  State<_UnlockBody> createState() => _UnlockBodyState();
}

class _UnlockBodyState extends State<_UnlockBody> {
  final _key = TextEditingController();
  bool _busy = false;
  String? _msg;

  // Google Play: the price of the product, once Play has answered.
  String? _price;
  bool _yearly = false;
  bool _asked = false;
  StreamSubscription<bool>? _sub;

  bool get _play =>
      widget.config.usePlayBilling &&
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android &&
      widget.config.proProductId != null;

  @override
  void initState() {
    super.initState();
    if (!_play) return;
    _sub = Billing.instance.results.listen((ok) {
      if (!mounted) return;
      if (Settings.instance.proUnlocked) {
        Navigator.of(context).pop();
      } else if (!ok) {
        setState(() => _msg = tr('purchase_failed'));
      }
    });
    Billing.instance.priceOf(widget.config.proProductId!).then((p) async {
      final yearly = p != null && await Billing.instance.isYearly(widget.config.proProductId!);
      if (!mounted) return;
      setState(() {
        _price = p;
        _yearly = yearly;
        _asked = true;
        if (p == null) _msg = tr('store_unavailable');
      });
    });
  }

  Future<void> _buy() async {
    if (!await Billing.instance.buy(widget.config.proProductId!) && mounted) {
      setState(() => _msg = tr('store_unavailable'));
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _key.dispose();
    super.dispose();
  }

  Future<void> _watch() async {
    if (!await Rewarded.show()) return;
    await widget.bonus!.add();
    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _activate() async {
    setState(() => _busy = true);
    final r = await License.activate(widget.config, _key.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _msg = switch (r) {
        LicenseResult.ok => tr('key_ok'),
        LicenseResult.invalid => tr('key_invalid'),
        LicenseResult.wrongProduct => tr('key_wrong'),
        LicenseResult.network => tr('key_network'),
      };
    });
    if (r == LicenseResult.ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.config;
    final play = _play;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(tr('full_version'), style: Theme.of(context).textTheme.titleLarge),
        if (widget.reason != null) ...[
          const SizedBox(height: 8),
          Text(widget.reason!),
        ],
        const SizedBox(height: 16),
        if (play)
          FilledButton(
            onPressed: _price == null ? null : _buy,
            child: Text(_price == null
                ? (_asked ? tr('buy_full') : '…')
                : '${tr('buy_full')} · $_price'),
          )
        else if (License.buyUrl(c) != null)
          FilledButton(
            onPressed: () => launchUrl(Uri.parse(License.buyUrl(c)!),
                mode: LaunchMode.externalApplication),
            child: Text(tr('buy_full')),
          ),
        // Google Play wants the price, the period and how to cancel shown
        // before a plan is bought.
        if (play && _yearly && _price != null) ...[
          const SizedBox(height: 8),
          Text(tr('yearly_terms').replaceFirst('{price}', _price!),
              style: Theme.of(context).textTheme.bodySmall),
        ],
        if (!play) ...[
          const SizedBox(height: 16),
          TextField(
            controller: _key,
            decoration: InputDecoration(labelText: tr('licence_key')),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _busy ? null : _activate,
            child: Text(tr('activate')),
          ),
        ],
        if (widget.bonus?.available ?? false)
          ValueListenableBuilder(
            valueListenable: Rewarded.ready,
            builder: (context, ready, _) => ready
                ? Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: TextButton.icon(
                      icon: const Icon(Icons.play_circle_outline),
                      label: Text(tr('watch_one_more')),
                      onPressed: _watch,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        if (_msg != null) ...[
          const SizedBox(height: 8),
          Text(_msg!),
        ],
      ],
    );
  }
}
