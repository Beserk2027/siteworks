import 'package:pricewatch/home.dart';
import 'package:pricewatch/logic.dart';
import 'package:pricewatch/main.dart';
import 'package:site_core/site_core.dart';

import '../../../packages/site_core/test/support/languages.dart';

void main() {
  testEveryLanguage(config, const HomePage(), prepare: () => const JsonStore('pw_prices').save([
        for (final (day, price) in [(1, 600.0), (8, 640.0), (15, 610.0)])
          PriceEntry('Rebar', 'Sample Steel', price, 't', DateTime(2026, 12, day)).toJson(),
      ]));
}
