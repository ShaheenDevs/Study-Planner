import 'package:flutter/material.dart';
import 'package:stacked_services/stacked_services.dart';

import 'app/app.locator.dart';
import 'app/app.router.dart';
import 'data/local/database/local_database.dart';
import 'data/repositories/subject_repository.dart';
import 'data/repositories/timetable_repository.dart';
import 'data/repositories/study_session_repository.dart';
import 'data/repositories/task_repository.dart';
import 'data/repositories/exam_repository.dart';
import 'data/repositories/note_repository.dart';
import 'data/repositories/reminder_repository.dart';
import 'data/repositories/study_progress_repository.dart';
import 'services/local_notification_service.dart';
import 'ui/common/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();

  // These services have constructor dependencies and are registered explicitly
  // to keep the generated Stacked locator compatible with the reference setup.
  locator.registerLazySingleton<LocalDatabase>(() => LocalDatabase());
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
  await locator<LocalNotificationService>().initialize();

  runApp(const StudyPlannerApp());
}

class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Study Planner',
      debugShowCheckedModeBanner: false,
      theme: StudyPlannerTheme.light,
      initialRoute: Routes.dashboardView,
      onGenerateRoute: StackedRouter().onGenerateRoute,
      navigatorKey: StackedService.navigatorKey,
      navigatorObservers: [StackedService.routeObserver],
    );
  }
}
