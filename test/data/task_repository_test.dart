import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/data/local/database/local_database.dart';
import 'package:study_planner/data/repositories/task_repository.dart';
import 'package:study_planner/data/repositories/subject_repository.dart';

void main() {
  late LocalDatabase database;
  late TaskRepository repository;

  setUp(() async {
    database = LocalDatabase.forTesting(NativeDatabase.memory());
    repository = TaskRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('creates a task and trims its title and description', () async {
    final id = await repository.create(
      title: '  Submit assignment  ',
      description: '  Complete questions 1–5  ',
      priority: 2,
    );

    final task = (await repository.watchAll().first).single;
    expect(task.id, id);
    expect(task.title, 'Submit assignment');
    expect(task.description, 'Complete questions 1–5');
    expect(task.priority, 2);
    expect(task.isCompleted, isFalse);
  });

  test('supports subject links and clears them when a subject is deleted', () async {
    final subjectRepository = SubjectRepository(database);
    final subjectId = await subjectRepository.create(name: 'Mathematics');
    await repository.create(title: 'Practice algebra', subjectId: subjectId);

    expect((await repository.watchAll().first).single.subjectId, subjectId);

    await subjectRepository.delete(subjectId);

    expect((await repository.watchAll().first).single.subjectId, isNull);
  });

  test('updates task details, due date and priority', () async {
    await repository.create(title: 'Draft report');
    final task = (await repository.watchAll().first).single;
    final dueAt = DateTime(2026, 12, 5, 23, 59);

    await repository.update(
      task: task,
      title: '  Final report  ',
      description: '  Include references  ',
      dueAt: dueAt,
      priority: 0,
    );

    final updated = (await repository.watchAll().first).single;
    expect(updated.title, 'Final report');
    expect(updated.description, 'Include references');
    expect(updated.dueAt, dueAt);
    expect(updated.priority, 0);
  });

  test('marks a task complete and allows reopening it', () async {
    await repository.create(title: 'Read chapter');
    final task = (await repository.watchAll().first).single;

    await repository.setCompleted(task.id, completed: true);
    var updated = (await repository.watchAll().first).single;
    expect(updated.isCompleted, isTrue);
    expect(updated.completedAt, isNotNull);

    await repository.setCompleted(task.id, completed: false);
    updated = (await repository.watchAll().first).single;
    expect(updated.isCompleted, isFalse);
    expect(updated.completedAt, isNull);
  });

  test('deletes a task', () async {
    await repository.create(title: 'Temporary task');
    final task = (await repository.watchAll().first).single;

    expect(await repository.delete(task.id), 1);
    expect(await repository.watchAll().first, isEmpty);
  });

  test('rejects empty titles, overlong titles and invalid priorities', () async {
    await expectLater(
      repository.create(title: '   '),
      throwsArgumentError,
    );
    await expectLater(
      repository.create(title: List.filled(181, 'x').join()),
      throwsArgumentError,
    );
    await expectLater(
      repository.create(title: 'Valid', priority: 3),
      throwsArgumentError,
    );
  });
}
