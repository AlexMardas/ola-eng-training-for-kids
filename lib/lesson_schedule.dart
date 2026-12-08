import 'dart:async';

import 'package:flutter/widgets.dart';

/// The device's local calendar determines which lessons belong to a week.
DateTime localWeekStart(DateTime instant) {
  final local = instant.toLocal();
  return DateTime(local.year, local.month, local.day - local.weekday + 1);
}

DateTime nextLocalWeek(DateTime weekStart) =>
    DateTime(weekStart.year, weekStart.month, weekStart.day + 7);

/// Refreshes the query boundary at local midnight and when the app resumes.
/// The periodic check also catches device clock or time-zone changes.
class LocalWeekController extends ChangeNotifier with WidgetsBindingObserver {
  LocalWeekController({DateTime Function()? now}) : _now = now ?? DateTime.now {
    _weekStart = localWeekStart(_now());
    WidgetsBinding.instance.addObserver(this);
    _clockCheck = Timer.periodic(const Duration(minutes: 1), (_) => refresh());
    _scheduleBoundary();
  }

  final DateTime Function() _now;
  late DateTime _weekStart;
  Timer? _boundary;
  Timer? _clockCheck;
  DateTime get weekStart => _weekStart;

  void _scheduleBoundary() {
    _boundary?.cancel();
    final delay = nextLocalWeek(_weekStart).difference(_now());
    _boundary = Timer(delay.isNegative ? Duration.zero : delay, refresh);
  }

  void refresh() {
    final current = localWeekStart(_now());
    if (current != _weekStart) {
      _weekStart = current;
      _scheduleBoundary();
      notifyListeners();
    } else {
      // Re-arm in case the wall clock or timezone changed without changing week.
      _scheduleBoundary();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _boundary?.cancel();
    _clockCheck?.cancel();
    super.dispose();
  }
}

class ScheduledLesson {
  const ScheduledLesson({required this.id, required this.data});
  final String id;
  final Map<String, dynamic> data;
}
