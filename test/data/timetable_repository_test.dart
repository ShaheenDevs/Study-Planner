import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/data/local/database/local_database.dart';
import 'package:study_planner/data/repositories/timetable_repository.dart';

void main() {
  late LocalDatabase database;
  late TimetableRepository repository;
  late int subjectId;

  setUp(() async {
    database = LocalDatabase.forTesting(NativeDatabase.memory());
    repository = TimetableRepository(database);
    subjectId = await database.into(database.subjects).insert(
          SubjectsCompanion.insert(name: 'Mathematics'),
        );
  });

  tearDown(() async {
    await database.close();
  });

  test('creates and watches entries in start-time order for a weekday',
      () async {
    await repository.create(
      subjectId: subjectId,
      weekday: DateTime.monday,
      startMinutes: 11 * 60,
      endMinutes: 12 * 60,
    );
    await repository.create(
      subjectId: subjectId,
      weekday: DateTime.monday,
      startMinutes: 9 * 60,
      endMinutes: 10 * 60,
      label: 'Algebra',
    );
    await repository.create(
      subjectId: subjectId,
      weekday: DateTime.tuesday,
      startMinutes: 9 * 60,
      endMinutes: 10 * 60,
    );

    final monday = await repository.watchForWeekday(DateTime.monday).first;

    expect(monday, hasLength(2));
    expect(monday.first.startMinutes, 9 * 60);
    expect(monday.first.label, 'Algebra');
  });

  test('updates a timetable entry', () async {
    await repository.create(
      subjectId: subjectId,
      weekday: DateTime.wednesday,
      startMinutes: 9 * 60,
      endMinutes: 10 * 60,
    );
    final entry =
        (await repository.watchForWeekday(DateTime.wednesday).first).single;

    await repository.update(
      entry: entry,
      subjectId: subjectId,
      weekday: DateTime.thursday,
      startMinutes: 13 * 60,
      endMinutes: 14 * 60,
      label: 'Lab',
      location: 'Room 2',
    );

    expect(await repository.watchForWeekday(DateTime.wednesday).first, isEmpty);
    final thursday =
        await repository.watchForWeekday(DateTime.thursday).first;
    expect(thursday.single.startMinutes, 13 * 60);
    expect(thursday.single.label, 'Lab');
    expect(thursday.single.location, 'Room 2');
  });

  test('deletes a timetable entry', () async {
    final id = await repository.create(
      subjectId: subjectId,
      weekday: DateTime.friday,
      startMinutes: 9 * 60,
      endMinutes: 10 * 60,
    );

    expect(await repository.delete(id), 1);
    expect(await repository.watchForWeekday(DateTime.friday).first, isEmpty);
  });

  test('rejects overlapping periods but allows adjacent periods', () async {
    await repository.create(
      subjectId: subjectId,
      weekday: DateTime.saturday,
      startMinutes: 9 * 60,
      endMinutes: 10 * 60,
    );

    await repository.create(
      subjectId: subjectId,
      weekday: DateTime.saturday,
      startMinutes: 10 * 60,
      endMinutes: 11 * 60,
    );

    await expectLater(
      repository.create(
        subjectId: subjectId,
        weekday: DateTime.saturday,
        startMinutes: 9 * 60 + 30,
        endMinutes: 10 * 60 + 30,
      ),
      throwsA(isA<TimetableConflictException>()),
    );
  });

  test('rejects invalid time ranges', () async {
    await expectLater(
      repository.create(
        subjectId: subjectId,
        weekday: DateTime.sunday,
        startMinutes: 10 * 60,
        endMinutes: 9 * 60,
      ),
      throwsArgumentError,
    );
  });
}
