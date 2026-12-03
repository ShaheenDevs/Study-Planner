import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/exams.dart';
import 'tables/notes.dart';
import 'tables/reminders.dart';
import 'tables/study_activities.dart';
import 'tables/study_sessions.dart';
import 'tables/subjects.dart';
import 'tables/tasks.dart';
import 'tables/timetable_entries.dart';

part 'local_database.g.dart';

@DriftDatabase(
  tables: [
    Subjects,
    TimetableEntries,
    StudySessions,
    Tasks,
    Exams,
    Reminders,
    Notes,
    StudyActivities,
  ],
)
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase() : super(_openConnection());

  LocalDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) async {
          await migrator.createAll();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'study_planner.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
