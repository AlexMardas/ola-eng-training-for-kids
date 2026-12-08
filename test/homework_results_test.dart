import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:homeworkforkidsola/homework_results.dart';

void main() {
  testWidgets('Report distinguishes first-try success and corrected errors', (
    tester,
  ) async {
    final events = [
      {
        'exerciseIndex': 0,
        'focus': 'see',
        'question': 'Past of see?',
        'response': 'saw',
        'reply': 'Correct',
        'isAttempt': true,
        'isCorrect': true,
        'usedHint': false,
        'observation': '',
      },
      {
        'exerciseIndex': 1,
        'focus': 'go',
        'question': 'Past of go?',
        'response': 'goed',
        'reply': 'Try again',
        'isAttempt': true,
        'isCorrect': false,
        'usedHint': false,
        'observation': '',
      },
      {
        'exerciseIndex': 1,
        'focus': 'go',
        'question': 'Past of go?',
        'response': 'went',
        'reply': 'Correct',
        'isAttempt': true,
        'isCorrect': true,
        'usedHint': false,
        'observation': '',
      },
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: StudentHomeworkResultScreen(
          studentId: 'student',
          name: 'Student',
          loadResult: () async => {
            'available': true,
            'topic': 'Past Simple',
            'total': 2,
            'attempts': events,
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Exercise 1: see'), findsOneWidget);
    expect(find.text('Exercise 2: go'), findsOneWidget);
    await tester.ensureVisible(
      find.text('Corrected after 1 incorrect attempt'),
    );
    expect(find.text('Student: goed'), findsOneWidget);
    expect(find.text('Student: went'), findsOneWidget);
  });
}
