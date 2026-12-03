import 'package:drift/drift.dart';

import '../local/database/local_database.dart';

class ReminderRepository {
  ReminderRepository(this._database);

  final LocalDatabase _database;

  Stream<List<Reminder>> watchAll() {
    return (_database.select(_database.reminders)
          ..orderBy([(reminder) => OrderingTerm.asc(reminder.scheduledAt)]))
        .watch();
  }

  Future<int> create({
    required String targetType,
    required int targetId,
    int? subjectId,
    required DateTime scheduledAt,
    String repeatRule = 'none',
  }) async {
    if (targetType != 'task' && targetType != 'exam') {
      throw ArgumentError.value(targetType, 'targetType', 'Unsupported reminder target.');
    }
    if (targetId <= 0) {
      throw ArgumentError.value(targetId, 'targetId', 'Choose a valid reminder target.');
    }
    if (!scheduledAt.isAfter(DateTime.now())) {
      throw ArgumentError.value(scheduledAt, 'scheduledAt', 'Choose a future date and time.');
    }
    if (!const {'none', 'daily', 'weekly'}.contains(repeatRule)) {
      throw ArgumentError.value(repeatRule, 'repeatRule', 'Choose none, daily or weekly.');
    }

    final targetExists = targetType == 'task'
        ? await (_database.select(_database.tasks)
              ..where((task) => task.id.equals(targetId)))
            .getSingleOrNull()
        : await (_database.select(_database.exams)
              ..where((exam) => exam.id.equals(targetId)))
            .getSingleOrNull();
    if (targetExists == null) {
      throw ArgumentError.value(targetId, 'targetId', 'The selected task or exam no longer exists.');
    }

    return _database.into(_database.reminders).insert(
          RemindersCompanion.insert(
            subjectId: Value(subjectId),
            targetType: targetType,
            targetId: Value(targetId),
            scheduledAt: scheduledAt,
            repeatRule: Value(repeatRule == 'none' ? null : repeatRule),
            isEnabled: const Value(true),
          ),
        );
  }

  Future<int> delete(int reminderId) {
    return (_database.delete(_database.reminders)
          ..where((reminder) => reminder.id.equals(reminderId)))
        .go();
  }

  Future<List<int>> deleteForTarget(String targetType, int targetId) async {
    final matching = await (_database.select(_database.reminders)
          ..where((reminder) =>
              reminder.targetType.equals(targetType) &
              reminder.targetId.equals(targetId)))
        .get();
    await (_database.delete(_database.reminders)
          ..where((reminder) =>
              reminder.targetType.equals(targetType) &
              reminder.targetId.equals(targetId)))
        .go();
    return matching.map((reminder) => reminder.id).toList();
  }
}
