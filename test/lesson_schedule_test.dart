import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:homeworkforkidsola/lesson_schedule.dart';

void main() {
  testWidgets('Week boundary changes automatically and app resume catches up', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 13, 23, 59, 50);
    final controller = LocalWeekController(now: () => now);
    var changes = 0;
    controller.addListener(() => changes++);
    expect(controller.weekStart, DateTime(2026, 12, 7));
    now = DateTime(2026, 12, 14);
    await tester.pump(const Duration(seconds: 10));
    expect(controller.weekStart, DateTime(2026, 12, 14));
    expect(changes, 1);
    now = DateTime(2026, 12, 28, 12);
    controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
    expect(controller.weekStart, DateTime(2026, 12, 28));
    expect(changes, 2);
    controller.dispose();
  });
  test('calendar week starts on Monday and handles year boundaries', () {
    expect(
      localWeekStart(DateTime(2027, 1, 3, 23, 59)),
      DateTime(2026, 12, 28),
    );
    expect(localWeekStart(DateTime(2027, 1, 4)), DateTime(2027, 1, 4));
    expect(nextLocalWeek(DateTime(2026, 12, 28)), DateTime(2027, 1, 4));
  });
}
