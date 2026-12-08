/// The device's local calendar determines which lessons belong to a week.
DateTime localWeekStart(DateTime instant) {
  final local = instant.toLocal();
  return DateTime(local.year, local.month, local.day - local.weekday + 1);
}

DateTime nextLocalWeek(DateTime weekStart) =>
    DateTime(weekStart.year, weekStart.month, weekStart.day + 7);

class ScheduledLesson {
  const ScheduledLesson({required this.id, required this.data});
  final String id;
  final Map<String, dynamic> data;
}
