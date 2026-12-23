import 'package:healthkitchen/content.dart';
import 'package:healthkitchen/home.dart';
import 'package:healthkitchen/main.dart';
import 'package:healthkitchen/texts.dart';
import 'package:site_core/site_core.dart';

import '../../../packages/site_core/test/support/languages.dart';

void main() {
  registerTexts();
  testEveryLanguage(config, const LoadingGate(), prepare: () async {
    await Settings.instance.setString('welcome', 'yes');
    await Content.load();
  });
}
