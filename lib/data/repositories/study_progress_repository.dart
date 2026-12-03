import 'package:drift/drift.dart';

import '../local/database/local_database.dart';

class DailyStudyProgress {
  const DailyStudyProgress({
    required this.date,
    required this.totalMinutes,
    required this.completedSessions,
  });

  final DateTime date;
  final int totalMinutes;
  final int completedSessions;
}

class StudyProgressSnapshot {
  const StudyProgressSnapshot({
    required this.todayMinutes,
    required this.todaySessions,
    required this.weekMinutes,
    required this.weekSessions,
    required this.totalMinutes,
    required this.totalSessions,
    required this.currentStreak,
    required this.longestStreak,
    required this.weekDays,
  });

  final int todayMinutes;
  final int todaySessions;
  final int weekMinutes;
  final int weekSessions;
  final int totalMinutes;
  final int totalSessions;
  final int currentStreak;
  final int longestStreak;
  final List<DailyStudyProgress> weekDays;
}

class StudyProgressRepository {
  StudyProgressRepository(this._database);

  final LocalDatabase _database;

  Stream<StudyProgressSnapshot> watchProgress({DateTime? now}) {
    return (_database.select(_database.studyActivities)
          ..orderBy([(activity) => OrderingTerm.asc(activity.activityDate)]))
        .watch()
        .map((activities) => _buildSnapshot(
              activities,
              DateTime(now?.year ?? DateTime.now().year,
                  now?.month ?? DateTime.now().month,
                  now?.day ?? DateTime.now().day),
            ));
  }

  StudyProgressSnapshot _buildSnapshot(
    List<StudyActivity> activities,
    DateTime today,
  ) {
    DateTime dateOnly(DateTime value) =>
        DateTime(value.year, value.month, value.day);
    String dateKey(DateTime value) {
      final date = dateOnly(value);
      return '${date.year}-${date.month}-${date.day}';
    }

    final byDate = <String, StudyActivity>{
      for (final activity in activities) dateKey(activity.activityDate): activity,
    };
    final todayActivity = byDate[dateKey(today)];
    final weekStart = dateOnly(today).subtract(
      Duration(days: today.weekday - DateTime.monday),
    );
    final weekDays = List<DailyStudyProgress>.generate(7, (index) {
      final date = weekStart.add(Duration(days: index));
      final activity = byDate[dateKey(date)];
      return DailyStudyProgress(
        date: date,
        totalMinutes: activity?.totalMinutes ?? 0,
        completedSessions: activity?.completedSessions ?? 0,
      );
    });

    final weekMinutes =
        weekDays.fold<int>(0, (total, day) => total + day.totalMinutes);
    final weekSessions =
        weekDays.fold<int>(0, (total, day) => total + day.completedSessions);
    final eligibleDates = activities
        .where((activity) =>
            activity.streakEligible &&
            activity.completedSessions > 0 &&
            !dateOnly(activity.activityDate).isAfter(dateOnly(today)))
        .map((activity) => dateOnly(activity.activityDate))
        .toSet()
        .toList()
      ..sort();

    var longestStreak = 0;
    var runLength = 0;
    DateTime? previousDate;
    for (final date in eligibleDates) {
      if (previousDate != null && date.difference(previousDate).inDays == 1) {
        runLength++;
      } else {
        runLength = 1;
      }
      if (runLength > longestStreak) longestStreak = runLength;
      previousDate = date;
    }

    var currentStreak = 0;
    var cursor = dateOnly(today);
    if (!eligibleDates.any((date) => date == cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    final eligibleSet = eligibleDates.toSet();
    while (eligibleSet.contains(cursor)) {
      currentStreak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return StudyProgressSnapshot(
      todayMinutes: todayActivity?.totalMinutes ?? 0,
      todaySessions: todayActivity?.completedSessions ?? 0,
      weekMinutes: weekMinutes,
      weekSessions: weekSessions,
      totalMinutes:
          activities.fold<int>(0, (total, item) => total + item.totalMinutes),
      totalSessions: activities.fold<int>(
          0, (total, item) => total + item.completedSessions),
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      weekDays: weekDays,
    );
  }
}
