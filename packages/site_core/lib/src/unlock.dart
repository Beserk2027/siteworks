import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_config.dart';
import 'billing.dart';
import 'license.dart';
import 'settings.dart';
import 'strings.dart';

/// Shows the ways to unlock the paid version: Google Play (when enabled on
/// Android), or buying on the web and entering the licence key.
Future<void> showUnlockSheet(BuildContext context, AppConfig config,
    {String? reason}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
      child: _UnlockBody(config: config, reason: reason),
    ),
  );
}

/// True when the user may use a paid feature; otherwise opens the unlock
/// sheet and returns false.
Future<bool> requirePro(BuildContext context, AppConfig config) async {
  if (Settings.instance.proUnlocked) return true;
  await showUnlockSheet(context, config, reason: tr('free_limit'));
  return Settings.instance.proUnlocked;
}

class _UnlockBody extends StatefulWidget {
  const _UnlockBody({required this.config, this.reason});
  final AppConfig config;
  final String? reason;
  @override
  State<_UnlockBody> createState() => _UnlockBodyState();
}

class _UnlockBodyState extends State<_UnlockBody> {
  final _key = TextEditingController();
  bool _busy = false;
  String? _msg;

  // Google Play: the price of the product, once Play has answered.
  String? _price;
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
    Billing.instance.priceOf(widget.config.proProductId!).then((p) {
      if (!mounted) return;
      setState(() {
        _price = p;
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
        if (_msg != null) ...[
          const SizedBox(height: 8),
          Text(_msg!),
        ],
      ],
    );
  }
}
