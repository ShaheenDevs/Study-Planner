import 'package:stacked/stacked_annotations.dart';

import '../ui/views/dashboard/dashboard_view.dart';

@StackedApp(
  routes: [
    MaterialRoute(page: DashboardView, initial: true),
  ],
  dependencies: [],
)
class App {}
