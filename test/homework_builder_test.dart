import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:homeworkforkidsola/main.dart';

void main() {
  for (final size in [const Size(390, 844), const Size(1200, 900)]) {
    testWidgets('Homework studio displays the exercise plan at $size', (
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
      await tester.ensureVisible(find.text('Match the pairs'));
      expect(find.text('0 / 5'), findsNWidgets(4));
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Review & publish'),
            )
            .onPressed,
        isNull,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
