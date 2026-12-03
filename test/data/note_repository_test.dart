import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/data/local/database/local_database.dart';
import 'package:study_planner/data/repositories/note_repository.dart';
import 'package:study_planner/data/repositories/subject_repository.dart';

void main() {
  late LocalDatabase database;
  late NoteRepository repository;

  setUp(() async {
    database = LocalDatabase.forTesting(NativeDatabase.memory());
    repository = NoteRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('creates a note with normalized title and content', () async {
    final id = await repository.create(
      title: '  Biology revision  ',
      content: '  Cell structure and functions  ',
    );
    final note = (await repository.watchAll().first).single;

    expect(note.id, id);
    expect(note.title, 'Biology revision');
    expect(note.content, 'Cell structure and functions');
    expect(note.subjectId, isNull);
  });

  test('supports subject links and clears them when a subject is deleted', () async {
    final subjects = SubjectRepository(database);
    final subjectId = await subjects.create(name: 'Physics');
    await repository.create(
      subjectId: subjectId,
      title: 'Formulae',
      content: 'Motion and energy',
    );

    expect((await repository.watchAll().first).single.subjectId, subjectId);
    await subjects.delete(subjectId);
    expect((await repository.watchAll().first).single.subjectId, isNull);
  });

  test('updates and deletes notes', () async {
    await repository.create(title: 'Old title', content: 'Old content');
    final note = (await repository.watchAll().first).single;

    await repository.update(
      note: note,
      title: '  New title ',
      content: ' New content ',
    );
    var updated = (await repository.watchAll().first).single;
    expect(updated.title, 'New title');
    expect(updated.content, 'New content');

    expect(await repository.delete(updated.id), 1);
    expect(await repository.watchAll().first, isEmpty);
  });

  test('rejects empty and overlong note titles', () async {
    await expectLater(
      repository.create(title: ' ', content: ''),
      throwsArgumentError,
    );
    await expectLater(
      repository.create(title: List.filled(181, 'x').join(), content: ''),
      throwsArgumentError,
    );
  });
}
