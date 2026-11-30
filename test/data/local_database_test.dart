import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/data/local/database/local_database.dart';
import 'package:study_planner/data/repositories/subject_repository.dart';

void main() {
  late LocalDatabase database;
  late SubjectRepository repository;

  setUp(() {
    database = LocalDatabase.forTesting(NativeDatabase.memory());
    repository = SubjectRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('creates and watches active subjects', () async {
    await repository.create(name: 'Mathematics');

    final subjects = await repository.watchActive().first;

    expect(subjects, hasLength(1));
    expect(subjects.single.name, 'Mathematics');
    expect(subjects.single.isArchived, isFalse);
  });

  test('archives a subject so it is excluded from active subjects', () async {
    final id = await repository.create(name: 'Physics');

    await repository.archive(id);
    final subjects = await repository.watchActive().first;

    expect(subjects, isEmpty);
  });

  test('updates a subject name and description', () async {
    final id = await repository.create(name: 'Biology');
    final subject = await (database.select(database.subjects)
          ..where((row) => row.id.equals(id)))
        .getSingleOrNull();
    await repository.update(subject!.copyWith(
      name: 'Advanced Biology',
      description: const Value('Cellular science'),
    ));
    final subjects = await repository.watchActive().first;
    expect(subjects.single.name, 'Advanced Biology');
    expect(subjects.single.description, 'Cellular science');
  });

  test('deletes a subject permanently', () async {
    final id = await repository.create(name: 'History');
    await repository.delete(id);
    expect(await repository.watchActive().first, isEmpty);
  });

  test('trims subject names before saving', () async {
    await repository.create(name: '  Chemistry  ');

    final subjects = await repository.watchActive().first;

    expect(subjects.single.name, 'Chemistry');
  });
}
