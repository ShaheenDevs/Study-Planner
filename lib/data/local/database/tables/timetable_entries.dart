import 'package:drift/drift.dart';

import 'subjects.dart';

class TimetableEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get subjectId => integer().references(Subjects, #id, onDelete: KeyAction.cascade)();
  IntColumn get weekday => integer()();
  IntColumn get startMinutes => integer()();
  IntColumn get endMinutes => integer()();
  TextColumn get label => text().nullable()();
  TextColumn get location => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
        'CHECK (weekday BETWEEN 1 AND 7)',
        'CHECK (start_minutes BETWEEN 0 AND 1439)',
        'CHECK (end_minutes BETWEEN 1 AND 1440)',
        'CHECK (end_minutes > start_minutes)',
      ];
}
