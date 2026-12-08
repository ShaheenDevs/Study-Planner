import 'package:drift/drift.dart';

import '../local/database/local_database.dart';

class TimetableRepository {
  TimetableRepository(this._database);

  final LocalDatabase _database;

  Stream<List<TimetableEntry>> watchForWeekday(int weekday) {
    _validateWeekday(weekday);
    return (_database.select(_database.timetableEntries)
          ..where((entry) =>
              entry.weekday.equals(weekday) & entry.isActive.equals(true))
          ..orderBy([(entry) => OrderingTerm.asc(entry.startMinutes)]))
        .watch();
  }

  Future<int> create({
    required int subjectId,
    required int weekday,
    required int startMinutes,
    required int endMinutes,
    String? label,
    String? location,
  }) async {
    _validateEntry(weekday, startMinutes, endMinutes);
    await _ensureNoOverlap(
      weekday: weekday,
      startMinutes: startMinutes,
      endMinutes: endMinutes,
    );

    return _database.into(_database.timetableEntries).insert(
          TimetableEntriesCompanion.insert(
            subjectId: subjectId,
            weekday: weekday,
            startMinutes: startMinutes,
            endMinutes: endMinutes,
            label: Value(label),
            location: Value(location),
          ),
        );
  }

  Future<bool> update({
    required TimetableEntry entry,
    required int subjectId,
    required int weekday,
    required int startMinutes,
    required int endMinutes,
    String? label,
    String? location,
  }) async {
    _validateEntry(weekday, startMinutes, endMinutes);
    await _ensureNoOverlap(
      weekday: weekday,
      startMinutes: startMinutes,
      endMinutes: endMinutes,
      excludingId: entry.id,
    );

    return _database.update(_database.timetableEntries).replace(
          entry.copyWith(
            subjectId: subjectId,
            weekday: weekday,
            startMinutes: startMinutes,
            endMinutes: endMinutes,
            label: Value(label),
            location: Value(location),
          ),
        );
  }

  Future<int> delete(int entryId) {
    return (_database.delete(_database.timetableEntries)
          ..where((entry) => entry.id.equals(entryId)))
        .go();
  }

  Future<void> _ensureNoOverlap({
    required int weekday,
    required int startMinutes,
    required int endMinutes,
    int? excludingId,
  }) async {
    final entries = await (_database.select(_database.timetableEntries)
          ..where((entry) =>
              entry.weekday.equals(weekday) & entry.isActive.equals(true)))
        .get();

    for (final existing in entries) {
      if (existing.id == excludingId) continue;
      final overlaps =
          startMinutes < existing.endMinutes && endMinutes > existing.startMinutes;
      if (overlaps) {
        throw const TimetableConflictException(
          'This time overlaps another study period on the selected day.',
        );
      }
    }
  }

  void _validateEntry(int weekday, int startMinutes, int endMinutes) {
    _validateWeekday(weekday);
    if (startMinutes < 0 || startMinutes >= 1440) {
      throw ArgumentError.value(startMinutes, 'startMinutes');
    }
    if (endMinutes <= 0 || endMinutes > 1440) {
      throw ArgumentError.value(endMinutes, 'endMinutes');
    }
    if (endMinutes <= startMinutes) {
      throw ArgumentError('End time must be later than start time.');
    }
  }

  void _validateWeekday(int weekday) {
    if (weekday < DateTime.monday || weekday > DateTime.sunday) {
      throw ArgumentError.value(weekday, 'weekday', 'Must be between 1 and 7.');
    }
  }
}

class TimetableConflictException implements Exception {
  const TimetableConflictException(this.message);

  final String message;

  @override
  String toString() => message;
}
