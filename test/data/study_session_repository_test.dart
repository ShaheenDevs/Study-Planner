import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/data/local/database/local_database.dart';
import 'package:study_planner/data/repositories/study_session_repository.dart';

void main() {
  late LocalDatabase database;
  late StudySessionRepository repository;

  setUp(() async {
    database = LocalDatabase.forTesting(NativeDatabase.memory());
    repository = StudySessionRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('schedules a session and normalizes optional notes', () async {
    final start = DateTime(2026, 12, 2, 9);
    final id = await repository.schedule(
      title: '  Physics revision  ',
      plannedStart: start,
      plannedEnd: start.add(const Duration(hours: 1)),
      notes: '  Chapter 4  ',
    );

    final session = (await repository.watchAll().first).single;
    expect(session.id, id);
    expect(session.title, 'Physics revision');
    expect(session.notes, 'Chapter 4');
    expect(session.status, StudySessionRepository.planned);
  });

  test('starts and completes a session while recording actual duration', () async {
    final start = DateTime(2026, 12, 2, 9);
    final id = await repository.schedule(
      title: 'Chemistry',
      plannedStart: start,
      plannedEnd: start.add(const Duration(hours: 1)),
    );
    final actualStart = DateTime(2026, 12, 2, 9, 5);
    final actualEnd = DateTime(2026, 12, 2, 9, 50);

    await repository.start(id, startedAt: actualStart);
    final duration = await repository.complete(id, endedAt: actualEnd);
    final session = (await repository.watchAll().first).single;

    expect(duration, 45);
    expect(session.actualStart, actualStart);
    expect(session.actualEnd, actualEnd);
    expect(session.durationMinutes, 45);
    expect(session.status, StudySessionRepository.completed);
  });

  test('cancels a planned session', () async {
    final start = DateTime(2026, 12, 2, 9);
    final id = await repository.schedule(
      title: 'Reading',
      plannedStart: start,
      plannedEnd: start.add(const Duration(minutes: 30)),
    );

    await repository.cancel(id);

    expect((await repository.watchAll().first).single.status,
        StudySessionRepository.cancelled);
  });

  test('rejects empty titles and invalid planned ranges', () async {
    final start = DateTime(2026, 12, 2, 9);
    await expectLater(
      repository.schedule(
        title: '   ',
        plannedStart: start,
        plannedEnd: start.add(const Duration(minutes: 30)),
      ),
      throwsArgumentError,
    );
    await expectLater(
      repository.schedule(
        title: 'Invalid',
        plannedStart: start,
        plannedEnd: start,
      ),
      throwsArgumentError,
    );
  });

  test('requires a running session before completion', () async {
    final start = DateTime(2026, 12, 2, 9);
    final id = await repository.schedule(
      title: 'Biology',
      plannedStart: start,
      plannedEnd: start.add(const Duration(minutes: 30)),
    );

    await expectLater(repository.complete(id), throwsStateError);
  });
}
