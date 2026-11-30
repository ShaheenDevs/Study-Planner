import 'package:stacked/stacked_annotations.dart';

import '../data/local/database/local_database.dart';
import '../data/repositories/subject_repository.dart';
import '../ui/views/dashboard/dashboard_view.dart';

@StackedApp(
  routes: [
    MaterialRoute(page: DashboardView, initial: true),
  ],
  dependencies: [
    LazySingleton(classType: LocalDatabase),
    LazySingleton(classType: SubjectRepository),
  ],
)
class App {}
