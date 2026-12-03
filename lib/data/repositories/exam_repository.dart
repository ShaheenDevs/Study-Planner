import 'package:drift/drift.dart';

import '../local/database/local_database.dart';

class ExamRepository {
  ExamRepository(this._database);

  final LocalDatabase _database;

  Stream<List<Exam>> watchAll() {
    return (_database.select(_database.exams)
          ..orderBy([(exam) => OrderingTerm.asc(exam.examAt)]))
        .watch();
  }

  Future<int> create({
    int? subjectId,
    required String title,
    required DateTime examAt,
    String? details,
  }) async {
    final normalizedTitle = _validateTitle(title);
    return _database.into(_database.exams).insert(
          ExamsCompanion.insert(
            subjectId: Value(subjectId),
            title: normalizedTitle,
            examAt: examAt,
            details: Value(_normalizeOptional(details)),
          ),
        );
  }

  Future<bool> update({
    required Exam exam,
    int? subjectId,
    required String title,
    required DateTime examAt,
    String? details,
  }) async {
    return _database.update(_database.exams).replace(
          exam.copyWith(
            subjectId: Value(subjectId),
            title: _validateTitle(title),
            examAt: examAt,
            details: Value(_normalizeOptional(details)),
          ),
        );
  }

  Future<int> delete(int examId) {
    return (_database.delete(_database.exams)
          ..where((exam) => exam.id.equals(examId)))
        .go();
  }

  String _validateTitle(String title) {
    final normalized = title.trim();
    if (normalized.isEmpty || normalized.length > 180) {
      throw ArgumentError.value(
        title,
        'title',
        'Enter an exam title up to 180 characters.',
      );
    }
    return normalized;
  }

  String? _normalizeOptional(String? value) {
    final normalized = value?.trim();
    return normalized == null || normalized.isEmpty ? null : normalized;
  }
}
