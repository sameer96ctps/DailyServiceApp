import 'package:flutter_test/flutter_test.dart';

import 'package:daily_care/main.dart';

void main() {
  testWidgets('shows reminder dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const DailyCareApp());

    expect(find.text('DailyCare'), findsOneWidget);
    expect(find.text('Reminders'), findsOneWidget);
    expect(find.text('AC filter cleaning'), findsOneWidget);
    expect(find.text('Daily essentials check'), findsOneWidget);
  });

  testWidgets('opens add reminder sheet', (WidgetTester tester) async {
    await tester.pumpWidget(const DailyCareApp());

    await tester.tap(find.text('Add'));
    await tester.pump();

    expect(find.text('Add reminder'), findsOneWidget);
    expect(find.text('Create reminder'), findsOneWidget);
  });
}
