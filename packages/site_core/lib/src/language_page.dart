import 'package:material_ui/material_ui.dart';

import 'languages.dart';
import 'settings.dart';
import 'strings.dart';

/// The list of languages, each written in its own language so readers can
/// recognise theirs whatever the app is set to.
class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LanguagePage()));

  @override
  Widget build(BuildContext context) {
    final s = Settings.instance;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text(tr('language'))),
        body: SafeArea(
          child: ListView(children: [
            for (final (code, name, english) in appLanguages)
              ListTile(
                key: ValueKey('lang-$code'),
                selected: code == s.languageCode,
                title: Text(name),
                subtitle: code == 'en' ? null : Text(english),
                trailing: code == s.languageCode ? const Icon(Icons.check) : null,
                onTap: () => s.languageCode = code,
              ),
          ]),
        ),
      ),
    );
  }
}

/// A globe button that opens the list of languages.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: tr('language'),
        icon: const Icon(Icons.language),
        onPressed: () => LanguagePage.open(context),
      );
}
