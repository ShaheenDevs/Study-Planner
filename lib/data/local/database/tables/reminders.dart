import 'package:drift/drift.dart';

import 'subjects.dart';

class Reminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get subjectId => integer().nullable().references(Subjects, #id, onDelete: KeyAction.setNull)();
  TextColumn get targetType => text()();
  IntColumn get targetId => integer().nullable()();
  DateTimeColumn get scheduledAt => dateTime()();
  TextColumn get repeatRule => text().nullable()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
