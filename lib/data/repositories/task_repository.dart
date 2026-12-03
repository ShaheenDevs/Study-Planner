import 'package:drift/drift.dart';

import '../local/database/local_database.dart';

class TaskRepository {
  TaskRepository(this._database);

  final LocalDatabase _database;

  Stream<List<Task>> watchAll() {
    return (_database.select(_database.tasks)
          ..orderBy([
            (task) => OrderingTerm.asc(task.isCompleted),
            (task) => OrderingTerm.asc(task.dueAt),
            (task) => OrderingTerm.desc(task.createdAt),
          ]))
        .watch();
  }

  Future<int> create({
    int? subjectId,
    required String title,
    String? description,
    DateTime? dueAt,
    int priority = 1,
  }) async {
    final normalizedTitle = _validateTitle(title);
    _validatePriority(priority);
    final now = DateTime.now();
    return _database.into(_database.tasks).insert(
          TasksCompanion.insert(
            subjectId: Value(subjectId),
            title: normalizedTitle,
            description: Value(_normalizeOptional(description)),
            dueAt: Value(dueAt),
            priority: Value(priority),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  Future<bool> update({
    required Task task,
    int? subjectId,
    required String title,
    String? description,
    DateTime? dueAt,
    required int priority,
  }) async {
    final normalizedTitle = _validateTitle(title);
    _validatePriority(priority);
    return _database.update(_database.tasks).replace(
          task.copyWith(
            subjectId: Value(subjectId),
            title: normalizedTitle,
            description: Value(_normalizeOptional(description)),
            dueAt: Value(dueAt),
            priority: priority,
            updatedAt: DateTime.now(),
          ),
        );
  }

  Future<void> setCompleted(int taskId, {required bool completed}) async {
    final now = DateTime.now();
    await (_database.update(_database.tasks)
          ..where((task) => task.id.equals(taskId)))
        .write(
      TasksCompanion(
        isCompleted: Value(completed),
        completedAt: Value(completed ? now : null),
        updatedAt: Value(now),
      ),
    );
  }

  Future<int> delete(int taskId) {
    return (_database.delete(_database.tasks)
          ..where((task) => task.id.equals(taskId)))
        .go();
  }

  String _validateTitle(String title) {
    final normalized = title.trim();
    if (normalized.isEmpty || normalized.length > 180) {
      throw ArgumentError.value(
        title,
        'title',
        'Enter a title up to 180 characters.',
      );
    }
    return normalized;
  }

  void _validatePriority(int priority) {
    if (priority < 0 || priority > 2) {
      throw ArgumentError.value(priority, 'priority', 'Must be 0, 1 or 2.');
    }
  }

  String? _normalizeOptional(String? value) {
    final normalized = value?.trim();
    return normalized == null || normalized.isEmpty ? null : normalized;
  }
}
