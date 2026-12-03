import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/data/local/database/local_database.dart';
import 'package:study_planner/data/repositories/exam_repository.dart';
import 'package:study_planner/data/repositories/reminder_repository.dart';
import 'package:study_planner/data/repositories/task_repository.dart';

void main() {
  late LocalDatabase database;
  late ReminderRepository repository;

  setUp(() async {
    database = LocalDatabase.forTesting(NativeDatabase.memory());
    repository = ReminderRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('creates task and exam reminders in scheduled order', () async {
    final taskId = await TaskRepository(database).create(title: 'Read chapter');
    final examId = await ExamRepository(database).create(
      title: 'Chemistry exam',
      examAt: DateTime.now().add(const Duration(days: 3)),
    );
    final later = DateTime.now().add(const Duration(hours: 3));
    final earlier = DateTime.now().add(const Duration(hours: 1));

    await repository.create(
      targetType: 'task',
      targetId: taskId,
      scheduledAt: later,
    );
    await repository.create(
      targetType: 'exam',
      targetId: examId,
      scheduledAt: earlier,
      repeatRule: 'weekly',
    );

    final reminders = await repository.watchAll().first;
    expect(reminders, hasLength(2));
    expect(reminders.first.targetType, 'exam');
    expect(reminders.first.repeatRule, 'weekly');
    expect(reminders.last.targetType, 'task');
  });

  test('deletes a reminder and can remove reminders for a deleted target', () async {
    final taskId = await TaskRepository(database).create(title: 'Submit work');
    final examId = await ExamRepository(database).create(
      title: 'Math exam',
      examAt: DateTime.now().add(const Duration(days: 4)),
    );
    final scheduledAt = DateTime.now().add(const Duration(hours: 2));

    final firstId = await repository.create(
      targetType: 'task',
      targetId: taskId,
      scheduledAt: scheduledAt,
    );
    await repository.create(
      targetType: 'exam',
      targetId: examId,
      scheduledAt: scheduledAt,
    );

    expect(await repository.delete(firstId), 1);
    final removedIds = await repository.deleteForTarget('exam', examId);
    expect(removedIds, hasLength(1));
    expect(await repository.watchAll().first, isEmpty);
  });

  test('rejects invalid targets, missing records, past times and repeat rules', () async {
    final taskId = await TaskRepository(database).create(title: 'Valid task');

    await expectLater(
      repository.create(
        targetType: 'other',
        targetId: taskId,
        scheduledAt: DateTime.now().add(const Duration(hours: 1)),
      ),
      throwsArgumentError,
    );
    await expectLater(
      repository.create(
        targetType: 'task',
        targetId: 999,
        scheduledAt: DateTime.now().add(const Duration(hours: 1)),
      ),
      throwsArgumentError,
    );
    await expectLater(
      repository.create(
        targetType: 'task',
        targetId: taskId,
        scheduledAt: DateTime.now().subtract(const Duration(minutes: 1)),
      ),
      throwsArgumentError,
    );
    await expectLater(
      repository.create(
        targetType: 'task',
        targetId: taskId,
        scheduledAt: DateTime.now().add(const Duration(hours: 1)),
        repeatRule: 'monthly',
      ),
      throwsArgumentError,
    );
  });
}
