import 'package:finlist/screens/note-pages/note_add_screen.dart';
import 'package:finlist/screens/note-pages/note_screen.dart';
import 'package:finlist/widgets/NoteWidget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'delete buttons fit phone cards and delete only the selected note',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(home: NoteScreen()));

      for (final content in ['Keep this note', 'Delete this note']) {
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField), 'Same title');
        await tester.enterText(find.byType(TextField).last, content);
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      final selectedCard = find.ancestor(
        of: find.text('Delete this note'),
        matching: find.byType(NoteWidget),
      );
      await tester.tap(
        find.descendant(of: selectedCard, matching: find.byIcon(Icons.delete)),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(NoteAddScreen), findsNothing);
      expect(find.text('Delete this note'), findsNothing);
      expect(find.text('Keep this note'), findsOneWidget);
      expect(find.byType(NoteWidget), findsOneWidget);

      await tester.tap(find.byIcon(Icons.delete));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(NoteWidget), findsNothing);
      expect(find.text('No Note yet'), findsOneWidget);
    },
  );
}
