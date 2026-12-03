import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/app/app.locator.dart';
import 'package:study_planner/data/local/database/local_database.dart';
import 'package:study_planner/data/repositories/subject_repository.dart';
import 'package:study_planner/data/repositories/timetable_repository.dart';
import 'package:study_planner/data/repositories/study_session_repository.dart';
import 'package:study_planner/data/repositories/task_repository.dart';
import 'package:study_planner/data/repositories/exam_repository.dart';
import 'package:study_planner/data/repositories/note_repository.dart';
import 'package:study_planner/data/repositories/reminder_repository.dart';
import 'package:study_planner/data/repositories/study_progress_repository.dart';
import 'package:study_planner/services/local_notification_service.dart';
import 'package:study_planner/main.dart';

void main() {
  late LocalDatabase database;

  setUpAll(() async {
    await setupLocator();
    database = LocalDatabase.forTesting(NativeDatabase.memory());
    locator.registerLazySingleton<LocalDatabase>(() => database);
    locator.registerLazySingleton<SubjectRepository>(
      () => SubjectRepository(locator<LocalDatabase>()),
    );
    locator.registerLazySingleton<TimetableRepository>(
      () => TimetableRepository(locator<LocalDatabase>()),
    );
    locator.registerLazySingleton<StudySessionRepository>(
      () => StudySessionRepository(locator<LocalDatabase>()),
    );
    locator.registerLazySingleton<TaskRepository>(
      () => TaskRepository(locator<LocalDatabase>()),
    );
    locator.registerLazySingleton<ExamRepository>(
      () => ExamRepository(locator<LocalDatabase>()),
    );
    locator.registerLazySingleton<NoteRepository>(
      () => NoteRepository(locator<LocalDatabase>()),
    );
    locator.registerLazySingleton<ReminderRepository>(
      () => ReminderRepository(locator<LocalDatabase>()),
    );
    locator.registerLazySingleton<StudyProgressRepository>(
      () => StudyProgressRepository(locator<LocalDatabase>()),
    );
    locator.registerLazySingleton<LocalNotificationService>(
      () => LocalNotificationService(),
    );
  });

  tearDownAll(() async {
    await database.close();
    await locator.reset();
  });

  testWidgets('Study Planner launches with its design foundation and subjects',
      (tester) async {
    await tester.pumpWidget(const StudyPlannerApp());
    await tester.pump();

    expect(find.text('Study Planner'), findsOneWidget);
    expect(find.text('Your study space'), findsOneWidget);
    expect(find.text('A little progress\nevery day adds up.'), findsOneWidget);
    expect(find.text('My subjects'), findsOneWidget);
    expect(find.text('Add subject'), findsOneWidget);
    expect(find.text('Weekly timetable'), findsOneWidget);
    expect(find.text('Add session'), findsOneWidget);
    expect(find.text('Study sessions'), findsOneWidget);
    expect(find.text('Plan session'), findsOneWidget);
    expect(find.text('Tasks & assignments'), findsOneWidget);
    expect(find.text('Add task'), findsOneWidget);
    expect(find.text('Exams & countdowns'), findsOneWidget);
    expect(find.text('Add exam'), findsOneWidget);
    expect(find.text('Study calendar'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Add note'), findsOneWidget);
    expect(find.text('Reminders'), findsOneWidget);
    expect(find.text('Add reminder'), findsOneWidget);
    expect(find.text('Study progress'), findsOneWidget);

    // Dispose the dashboard's repeating illustration animation before teardown.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
  testWidgets('dashboard remains accessible on a narrow phone layout', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpWidget(const StudyPlannerApp());
      await tester.pump();
      expect(find.text('Study Planner'), findsOneWidget);
      expect(find.bySemanticsLabel('Works offline'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    } finally {
      semantics.dispose();
    }
  });
}
