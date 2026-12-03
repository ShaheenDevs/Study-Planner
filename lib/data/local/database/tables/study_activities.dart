import 'package:drift/drift.dart';

class StudyActivities extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get activityDate => dateTime()();
  IntColumn get totalMinutes => integer().withDefault(const Constant(0))();
  IntColumn get completedSessions => integer().withDefault(const Constant(0))();
  BoolColumn get streakEligible => boolean().withDefault(const Constant(false))();

  @override
  List<String> get customConstraints => [
        'CHECK (total_minutes >= 0)',
        'CHECK (completed_sessions >= 0)',
        'UNIQUE (activity_date)',
      ];
}
