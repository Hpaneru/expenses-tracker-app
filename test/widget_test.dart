// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expenses_tracker_app/core/di/injector.dart';
import 'package:expenses_tracker_app/main.dart';

void main() {
  testWidgets('Expense tracker app loads correctly', (tester) async {
    // Ensure a clean locator for tests
    await GetIt.instance.reset();

    // Mock SharedPreferences before DI setup
    SharedPreferences.setMockInitialValues({});

    await setupDependencies();

    await tester.pumpWidget(const MyApp());

    expect(find.text('Expense Tracker'), findsOneWidget);
  });
}
