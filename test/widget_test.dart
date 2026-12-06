import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeworkforkidsola/main.dart';

void main() {
  testWidgets('Sign in requires login and password', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignInScreen()));
    await tester.ensureVisible(find.text('Let’s go  →'));
    await tester.tap(find.text('Let’s go  →'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your login'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
  });

  testWidgets('Lesson card displays the scheduled time and topic', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LessonCard(
            lessonId: 'weekly_saturday',
            isTeacher: false,
            lesson: {
              'weekday': 6,
              'startTime': '10:30',
              'endTime': '12:00',
              'title': 'Past Simple',
            },
            color: Color(0xffece8ff),
            decorationAsset: 'assets/home_saturday.svg',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('SATURDAY  •  10:30–12:00'), findsOneWidget);
    expect(find.text('Past Simple'), findsOneWidget);
  });

  testWidgets('Desktop home shows both lessons and navigation', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const lesson = {
      'startTime': '10:30',
      'endTime': '12:00',
      'title': 'Past Simple',
    };
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DesktopHome(
            name: 'Vasilisa',
            isTeacher: false,
            saturday: lesson,
            sunday: lesson,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hi, Vasilisa!'), findsOneWidget);
    expect(find.text('SATURDAY  •  10:30–12:00'), findsOneWidget);
    expect(find.text('SUNDAY  •  10:30–12:00'), findsOneWidget);
    expect(find.text('Lessons'), findsOneWidget);
  });
}
