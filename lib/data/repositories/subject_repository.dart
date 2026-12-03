import 'package:drift/drift.dart';

import '../local/database/local_database.dart';

class SubjectRepository {
  SubjectRepository(this._database);

  final LocalDatabase _database;

  Stream<List<Subject>> watchActive() {
    return (_database.select(_database.subjects)
          ..where((subject) => subject.isArchived.equals(false))
          ..orderBy([(subject) => OrderingTerm.asc(subject.name)]))
        .watch();
  }

  Future<int> create({
    required String name,
    String? description,
    int colorValue = 0xFF8E9BFF,
  }) {
    final now = DateTime.now();
    return _database.into(_database.subjects).insert(
          SubjectsCompanion.insert(
            name: name.trim(),
            description: Value(description),
            colorValue: Value(colorValue),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  Future<bool> update(Subject subject) {
    return _database.update(_database.subjects).replace(
          subject.copyWith(
            name: subject.name.trim(),
            updatedAt: DateTime.now(),
          ),
        );
  }

  Future<int> archive(int subjectId) {
    return (_database.update(_database.subjects)
          ..where((subject) => subject.id.equals(subjectId)))
        .write(
      SubjectsCompanion(
        isArchived: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<int> delete(int subjectId) {
    return (_database.delete(_database.subjects)
          ..where((subject) => subject.id.equals(subjectId)))
        .go();
  }
}
