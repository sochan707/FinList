import 'package:finlist/screens/task-screens/task_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

void main() {
  testWidgets('task screen displays its English date without locale setup', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: TaskScreen()));

    expect(tester.takeException(), isNull);
    expect(find.text('Today'), findsOneWidget);
    expect(
      find.text(DateFormat('EEEE, d MMMM', 'en_US').format(DateTime.now())),
      findsOneWidget,
    );
  });
}
