import 'package:drift/drift.dart';

import '../local/database/local_database.dart';

class NoteRepository {
  NoteRepository(this._database);

  final LocalDatabase _database;

  Stream<List<Note>> watchAll() {
    return (_database.select(_database.notes)
          ..orderBy([(note) => OrderingTerm.desc(note.updatedAt)]))
        .watch();
  }

  Future<int> create({
    int? subjectId,
    required String title,
    required String content,
  }) async {
    final now = DateTime.now();
    return _database.into(_database.notes).insert(
          NotesCompanion.insert(
            subjectId: Value(subjectId),
            title: _validateTitle(title),
            content: content.trim(),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  Future<bool> update({
    required Note note,
    int? subjectId,
    required String title,
    required String content,
  }) {
    return _database.update(_database.notes).replace(
          note.copyWith(
            subjectId: Value(subjectId),
            title: _validateTitle(title),
            content: content.trim(),
            updatedAt: DateTime.now(),
          ),
        );
  }

  Future<int> delete(int noteId) {
    return (_database.delete(_database.notes)
          ..where((note) => note.id.equals(noteId)))
        .go();
  }

  String _validateTitle(String title) {
    final normalized = title.trim();
    if (normalized.isEmpty || normalized.length > 180) {
      throw ArgumentError.value(
        title,
        'title',
        'Enter a note title up to 180 characters.',
      );
    }
    return normalized;
  }
}
