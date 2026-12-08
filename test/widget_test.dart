import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeworkforkidsola/main.dart';
import 'package:homeworkforkidsola/lesson_schedule.dart';
import 'package:homeworkforkidsola/lesson_history.dart';

void main() {
  testWidgets('Desktop lesson edit opens a name and date editor for admin', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final lesson = {
      'scheduledAt': Timestamp.fromDate(
        DateTime.now().add(const Duration(days: 3)),
      ),
      'title': 'Past Simple',
    };
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DesktopHome(
            name: 'Admin',
            isTeacher: false,
            isAdmin: true,
            lessons: [ScheduledLesson(id: 'lesson-1', data: lesson)],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit lesson'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Past Simple'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Enter a lesson name.'), findsOneWidget);
  });
  testWidgets('Only a teacher sees date editing on a future lesson', (
    tester,
  ) async {
    final lesson = {
      'weekday': 6,
      'scheduledAt': Timestamp.fromDate(
        DateTime.now().add(const Duration(days: 3)),
      ),
      'title': 'Past Simple',
    };
    Widget card(bool teacher) => MaterialApp(
      home: Scaffold(
        body: LessonCard(
          lessonId: 'lesson-1',
          isTeacher: teacher,
          lesson: lesson,
          color: const Color(0xffece8ff),
          decorationAsset: 'assets/home_saturday.svg',
        ),
      ),
    );
    await tester.pumpWidget(card(false));
    expect(find.text('Edit date & time'), findsNothing);
    await tester.pumpWidget(card(true));
    expect(find.text('Edit date & time'), findsOneWidget);
    await tester.tap(find.text('Edit date & time'));
    await tester.pumpAndSettle();
    expect(
      find.text('Choose a future date and time in your local time zone.'),
      findsOneWidget,
    );
    await tester.tap(find.byIcon(Icons.calendar_today_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
  });
  testWidgets('Past lessons show materials and no homework builder', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PastLessonScreen(
          id: 'lesson-1',
          title: 'Past Simple',
          date: DateTime(2026, 12, 6),
        ),
      ),
    );
    expect(find.text('Past Simple'), findsOneWidget);
    expect(find.text('Lesson materials'), findsOneWidget);
    expect(find.text('Past homework'), findsOneWidget);
    expect(find.text('Homework builder'), findsNothing);
  });

  testWidgets('Teachers can open the student homework list', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PastLessonScreen(
          id: 'lesson-1',
          title: 'Past Simple',
          date: DateTime(2026, 12, 6),
          canManage: true,
        ),
      ),
    );
    expect(find.text('Students’ homework'), findsOneWidget);
    expect(find.text('Homework builder'), findsNothing);
  });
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
            lessons: [
              ScheduledLesson(
                id: 'weekly_saturday',
                data: {...lesson, 'weekday': 6},
              ),
              ScheduledLesson(
                id: 'weekly_sunday',
                data: {...lesson, 'weekday': 7},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hi, Vasilisa!'), findsOneWidget);
    expect(find.text('SATURDAY  •  10:30–12:00'), findsOneWidget);
    expect(find.text('SUNDAY  •  10:30–12:00'), findsOneWidget);
    expect(find.text('Lessons'), findsOneWidget);
    expect(find.text('Homework'), findsNWidgets(2));
  });

  testWidgets('Admin opens the teacher homework screen from a lesson', (
    tester,
  ) async {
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
            name: 'Admin',
            isTeacher: false,
            isAdmin: true,
            lessons: [
              ScheduledLesson(
                id: 'weekly_saturday',
                data: {...lesson, 'weekday': 6},
              ),
              ScheduledLesson(
                id: 'weekly_sunday',
                data: {...lesson, 'weekday': 7},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Homework').first);
    await tester.pumpAndSettle();
    final screen = tester.widget<HomeworkScreen>(find.byType(HomeworkScreen));
    expect(screen.canManage, isTrue);
    expect(screen.lessonId, 'weekly_saturday');
  });

  testWidgets('Homework screen reflects the user role', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeworkScreen(
          canManage: false,
          lessonId: 'saturday',
          lessonTitle: 'Past Simple',
          loadStudentHomework: () async => {'available': false},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No homework yet.'), findsOneWidget);
    expect(find.text('Create with AI'), findsNothing);

    await tester.pumpWidget(
      const MaterialApp(
        home: HomeworkScreen(
          canManage: true,
          lessonId: 'saturday',
          lessonTitle: 'Past Simple',
        ),
      ),
    );
    expect(find.text('Create with AI'), findsOneWidget);
    expect(find.text('No homework yet.'), findsNothing);
  });

  testWidgets('Lesson homework opens the selected lesson for a teacher', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LessonCard(
            lessonId: 'weekly_saturday',
            isTeacher: true,
            canManageHomework: true,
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
    expect(find.text('Materials'), findsOneWidget);
    await tester.tap(find.text('Homework'));
    await tester.pumpAndSettle();
    expect(find.text('Create with AI'), findsOneWidget);
    final screen = tester.widget<HomeworkScreen>(find.byType(HomeworkScreen));
    expect(screen.lessonId, 'weekly_saturday');
    expect(screen.lessonTitle, 'Past Simple');
  });
}
