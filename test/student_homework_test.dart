import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:homeworkforkidsola/student_homework.dart';

void main() {
  testWidgets(
    'Student sends an answer and sees completion and extra practice',
    (tester) async {
      var completed = false;
      String? sent;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StudentHomework(
              lessonId: 'lesson',
              loadHomework: () async => {
                'available': true,
                'topic': 'Past Simple',
                'total': 1,
                'index': completed ? 1 : 0,
                'completed': completed,
                'firstQuestion': 'What is the past of go?',
                'messages': completed
                    ? [
                        {'role': 'user', 'text': 'went'},
                        {
                          'role': 'assistant',
                          'text': 'Great work! Your homework is complete.',
                        },
                      ]
                    : [],
              },
              sendTurn: (text, requestId) async {
                sent = text;
                completed = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('What is the past of go?'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'went');
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      expect(sent, 'went');
      expect(find.text('Completed! You can keep practising.'), findsOneWidget);
      expect(
        find.text('Great work! Your homework is complete.'),
        findsOneWidget,
      );
      expect(find.byType(TextField), findsOneWidget);
    },
  );
}
