import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:homeworkforkidsola/main.dart';
import 'package:homeworkforkidsola/homework_builder.dart';

void main() {
  testWidgets(
    'Chat shows the sent message and a readable reply with visible controls',
    (tester) async {
      tester.view.physicalSize = const Size(1100, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final sent = <Map<String, dynamic>>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeworkBuilder(
              lessonId: 'lesson',
              lessonTitle: 'Past Simple',
              sendMessage: (messages) async {
                sent.addAll(messages);
                return '## Hello\n**What topic?**';
              },
            ),
          ),
        ),
      );
      expect(find.text('Attach photo'), findsOneWidget);
      expect(find.text('Send'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Hello');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      expect(sent.single['text'], 'Hello');
      expect(find.text('Hello'), findsOneWidget);
      expect(find.text('Hello\nWhat topic?'), findsOneWidget);
      expect(find.text('Send'), findsOneWidget);
    },
  );
  for (final size in [const Size(390, 844), const Size(1200, 900)]) {
    testWidgets('Homework studio shows chat and publishing status at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeworkScreen(
            canManage: true,
            lessonId: 'lesson',
            lessonTitle: 'Present Continuous',
          ),
        ),
      );
      expect(find.text('Create with AI'), findsOneWidget);
      expect(find.text('Present Continuous'), findsOneWidget);
      await tester.ensureVisible(find.text('Publish homework'));
      expect(find.text('0 / 5'), findsNothing);
      expect(find.text('Your draft'), findsNothing);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Publish homework'),
            )
            .onPressed,
        isNull,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
