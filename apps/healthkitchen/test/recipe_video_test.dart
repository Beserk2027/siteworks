import 'package:flutter_test/flutter_test.dart';
import 'package:healthkitchen/content.dart';
import 'package:healthkitchen/recipe.dart';
import 'package:healthkitchen/texts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:site_core/site_core.dart';

void main() {
  testWidgets('a recipe opens with its own video at the top and the written steps below', (t) async {
    SharedPreferences.setMockInitialValues({'lang': 'en'});
    await Settings.load();
    registerTexts();
    await t.runAsync(Content.load);
    t.view.physicalSize = const Size(1366, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final r = Content.instance.recipes.firstWhere((r) => r.id == 'shakshuka');
    expect(r.videoUrl, 'https://www.youtube.com/watch?v=${r.video}');
    await t.pumpWidget(MaterialApp(home: RecipePage(recipe: r)));
    await t.pump();
    final video = t.getRect(find.byType(RecipeVideo));
    expect(video.width, 720);
    final play = find.descendant(of: find.byType(RecipeVideo), matching: find.byIcon(Icons.play_arrow_rounded));
    expect(t.getRect(play).bottom, lessThan(720));
    await t.scrollUntilVisible(find.text(r.steps.first), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text(r.steps.first), findsOneWidget);
  });
}
