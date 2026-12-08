import 'package:flutter_test/flutter_test.dart';
import 'package:homeworkforkidsola/lesson_schedule.dart';

void main() {
  test('calendar week starts on Monday and handles year boundaries', () {
    expect(
      localWeekStart(DateTime(2027, 1, 3, 23, 59)),
      DateTime(2026, 12, 28),
    );
    expect(localWeekStart(DateTime(2027, 1, 4)), DateTime(2027, 1, 4));
    expect(nextLocalWeek(DateTime(2026, 12, 28)), DateTime(2027, 1, 4));
  });
}
