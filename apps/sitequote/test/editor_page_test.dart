import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:site_core/site_core.dart';
import 'package:sitequote/home.dart';
import 'package:sitequote/model.dart';

void main() {
  testWidgets('the boxes below the items keep their text when an item is added', (t) async {
    t.view.physicalSize = const Size(400, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({'lang': 'en'});
    await Settings.load();
    final doc = QuoteDoc(id: 'x', kind: DocKind.quote, number: 'Q-1', currency: 'AED', date: DateTime(2026, 12, 23), notes: 'Ring the bell');
    // The first page registers the texts.
    await t.pumpWidget(const MaterialApp(home: HomePage()));
    await t.pumpWidget(MaterialApp(key: UniqueKey(), home: EditorPage(doc: doc)));
    String text(String label) => t.widget<EditableText>(find.descendant(of: find.widgetWithText(TextFormField, label), matching: find.byType(EditableText))).controller.text;
    expect(text('Valid for (days)'), '15');

    await t.tap(find.byIcon(Icons.add_circle_outline));
    await t.pumpAndSettle();
    await t.tap(find.text('Add item'));
    await t.pumpAndSettle();
    await t.enterText(find.widgetWithText(TextField, 'Description'), 'Floor tiles');
    await t.pump();
    await t.tap(find.widgetWithText(FilledButton, 'Save'));
    await t.pumpAndSettle();

    expect(find.text('Floor tiles'), findsOneWidget);
    expect(text('Valid for (days)'), '15');
    expect(text('Notes'), 'Ring the bell');
  });
}
