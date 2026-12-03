import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/data/local/database/local_database.dart';
import 'package:study_planner/data/repositories/study_progress_repository.dart';
import 'package:study_planner/data/repositories/study_session_repository.dart';

void main() {
  late LocalDatabase database;
  late StudySessionRepository sessions;
  late StudyProgressRepository progress;

  setUp(() async {
    database = LocalDatabase.forTesting(NativeDatabase.memory());
    sessions = StudySessionRepository(database);
    progress = StudyProgressRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> completeSession(DateTime date, int minutes) async {
    final id = await sessions.schedule(
      title: 'Study',
      plannedStart: date,
      plannedEnd: date.add(const Duration(hours: 1)),
    );
    await sessions.start(id, startedAt: date);
    await sessions.complete(id, endedAt: date.add(Duration(minutes: minutes)));
  }

  test('records daily totals and weekly activity from completed sessions', () async {
    final today = DateTime(2026, 12, 3);
    await completeSession(today.add(const Duration(hours: 8)), 45);
    await completeSession(today.add(const Duration(hours: 10)), 30);
    await completeSession(today.subtract(const Duration(days: 1)).add(const Duration(hours: 9)), 60);

    final snapshot = await progress.watchProgress(now: today).first;

    expect(snapshot.todayMinutes, 75);
    expect(snapshot.todaySessions, 2);
    expect(snapshot.weekMinutes, 135);
    expect(snapshot.weekSessions, 3);
    expect(snapshot.totalMinutes, 135);
    expect(snapshot.totalSessions, 3);
    expect(snapshot.weekDays, hasLength(7));
  });

  test('calculates current and longest consecutive study streaks', () async {
    final today = DateTime(2026, 12, 3);
    for (var daysAgo = 4; daysAgo >= 0; daysAgo--) {
      await completeSession(
        today.subtract(Duration(days: daysAgo)).add(const Duration(hours: 9)),
        25,
      );
    }

    final snapshot = await progress.watchProgress(now: today).first;
    expect(snapshot.currentStreak, 5);
    expect(snapshot.longestStreak, 5);
  });

  test('current streak allows yesterday as the latest active day', () async {
    final today = DateTime(2026, 12, 3);
    await completeSession(
      today.subtract(const Duration(days: 1)).add(const Duration(hours: 9)),
      30,
    );

    final snapshot = await progress.watchProgress(now: today).first;
    expect(snapshot.currentStreak, 1);
    expect(snapshot.longestStreak, 1);
  });

  test('breaks current streak after a missed day', () async {
    final today = DateTime(2026, 12, 3);
    await completeSession(
      today.subtract(const Duration(days: 2)).add(const Duration(hours: 9)),
      30,
    );

    final snapshot = await progress.watchProgress(now: today).first;
    expect(snapshot.currentStreak, 0);
    expect(snapshot.longestStreak, 1);
  });
}
