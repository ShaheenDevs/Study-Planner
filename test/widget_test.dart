import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/main.dart';

void main() {
  testWidgets('Study Planner launches with its design foundation',
      (tester) async {
    await tester.pumpWidget(const StudyPlannerApp());

    expect(find.text('Study Planner'), findsOneWidget);
    expect(find.text('Your study space'), findsOneWidget);
    expect(find.text('A little progress\nevery day adds up.'), findsOneWidget);
  });
}
