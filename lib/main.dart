import 'package:flutter/material.dart';

import 'app/app.dart';
import 'ui/common/app_theme.dart';
import 'ui/views/dashboard/dashboard_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
      home: const DashboardView(),
    );
  }
}
