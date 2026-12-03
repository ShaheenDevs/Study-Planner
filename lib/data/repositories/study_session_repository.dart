import 'package:drift/drift.dart';

import '../local/database/local_database.dart';

class StudySessionRepository {
  StudySessionRepository(this._database);

  final LocalDatabase _database;

  static const planned = 'planned';
  static const running = 'running';
  static const completed = 'completed';
  static const cancelled = 'cancelled';

  Stream<List<StudySession>> watchAll() {
    return (_database.select(_database.studySessions)
          ..orderBy([(session) => OrderingTerm.desc(session.plannedStart)]))
        .watch();
  }

  Future<int> schedule({
    int? subjectId,
    required String title,
    required DateTime plannedStart,
    required DateTime plannedEnd,
    String? notes,
  }) async {
    final normalizedTitle = title.trim();
    if (normalizedTitle.isEmpty || normalizedTitle.length > 160) {
      throw ArgumentError.value(title, 'title', 'Enter a title up to 160 characters.');
    }
    if (!plannedEnd.isAfter(plannedStart)) {
      throw ArgumentError('Planned end must be later than planned start.');
    }

    return _database.into(_database.studySessions).insert(
          StudySessionsCompanion.insert(
            subjectId: Value(subjectId),
            title: normalizedTitle,
            plannedStart: plannedStart,
            plannedEnd: plannedEnd,
            notes: Value(_normalizeOptional(notes)),
          ),
        );
  }

  Future<void> start(int sessionId, {DateTime? startedAt}) async {
    final session = await _findSession(sessionId);
    if (session.status != planned) {
      throw StateError('Only a planned study session can be started.');
    }
    await (_database.update(_database.studySessions)
          ..where((row) => row.id.equals(sessionId)))
        .write(
      StudySessionsCompanion(
        actualStart: Value(startedAt ?? DateTime.now()),
        status: const Value(running),
      ),
    );
  }

  Future<int> complete(int sessionId, {DateTime? endedAt}) async {
    final session = await _findSession(sessionId);
    if (session.status != running || session.actualStart == null) {
      throw StateError('Start the study session before completing it.');
    }
    final actualEnd = endedAt ?? DateTime.now();
    if (actualEnd.isBefore(session.actualStart!)) {
      throw ArgumentError('Completion time cannot be before the actual start.');
    }
    final duration = actualEnd.difference(session.actualStart!).inMinutes;
    await _database.transaction(() async {
      await (_database.update(_database.studySessions)
            ..where((row) => row.id.equals(sessionId)))
          .write(
        StudySessionsCompanion(
          actualEnd: Value(actualEnd),
          durationMinutes: Value(duration),
          status: const Value(completed),
        ),
      );

      final activityDate = DateTime(
        actualEnd.year,
        actualEnd.month,
        actualEnd.day,
      );
      final existingActivity = await (_database.select(_database.studyActivities)
            ..where((activity) => activity.activityDate.equals(activityDate)))
          .getSingleOrNull();
      if (existingActivity == null) {
        await _database.into(_database.studyActivities).insert(
              StudyActivitiesCompanion.insert(
                activityDate: activityDate,
                totalMinutes: Value(duration),
                completedSessions: const Value(1),
                streakEligible: const Value(true),
              ),
            );
      } else {
        await (_database.update(_database.studyActivities)
              ..where((activity) => activity.id.equals(existingActivity.id)))
            .write(
          StudyActivitiesCompanion(
            totalMinutes: Value(existingActivity.totalMinutes + duration),
            completedSessions: Value(existingActivity.completedSessions + 1),
            streakEligible: const Value(true),
          ),
        );
      }
    });
    return duration;
  }

  Future<void> cancel(int sessionId) async {
    final session = await _findSession(sessionId);
    if (session.status != planned) {
      throw StateError('Only a planned study session can be cancelled.');
    }
    await (_database.update(_database.studySessions)
          ..where((row) => row.id.equals(sessionId)))
        .write(const StudySessionsCompanion(status: Value(cancelled)));
  }

  Future<StudySession> _findSession(int id) {
    return (_database.select(_database.studySessions)
          ..where((session) => session.id.equals(id)))
        .getSingle();
  }

  String? _normalizeOptional(String? value) {
    final normalized = value?.trim();
    return normalized == null || normalized.isEmpty ? null : normalized;
  }
}
