import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sober_one/models/check_in.dart';
import 'package:sober_one/providers/check_in_provider.dart';
import 'package:sober_one/screens/tracker/check_in_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget createTestWidget(CheckInProvider provider) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<CheckInProvider>.value(value: provider),
      ],
      child: const MaterialApp(
        home: CheckInScreen(),
      ),
    );
  }

  testWidgets('CheckInScreen shows streamlined mood selection with 3-second CTA',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = CheckInProvider();
    await tester.pumpWidget(createTestWidget(provider));
    await tester.pumpAndSettle();

    expect(find.text('Daily Check-In'), findsOneWidget);
    expect(find.text('How are you feeling today?'), findsOneWidget);
    expect(find.text('Great'), findsOneWidget);
    expect(find.text('Good'), findsOneWidget);
    expect(find.text('Neutral'), findsOneWidget);
    expect(find.text('Low'), findsOneWidget);
    expect(find.text('Struggling'), findsOneWidget);
    expect(find.text('Check in'), findsOneWidget);

    // Bulky fields are removed
    expect(find.text('Craving Intensity'), findsNothing);
    expect(find.text('Journal Reflections'), findsNothing);
    expect(find.text('Gratitude of the Day'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    provider.dispose();
  });

  testWidgets('Fast check-in: tapping mood -> Check in -> No saves immediately',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = CheckInProvider();
    await tester.pumpWidget(createTestWidget(provider));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Great'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Check in'));
    await tester.pumpAndSettle();

    expect(find.text('Any triggers today?'), findsOneWidget);
    await tester.tap(find.text('No, check in now'));
    await tester.pumpAndSettle();

    expect(provider.todayCheckIn?.mood, MoodLevel.great);
    expect(provider.todayCheckIn?.triggers, isEmpty);

    await tester.pumpWidget(const SizedBox());
    provider.dispose();
  });

  testWidgets('Trigger popup: Yes allows selecting & adding a new custom trigger',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = CheckInProvider();
    await tester.pumpWidget(createTestWidget(provider));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Low'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Check in'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Yes, select triggers'));
    await tester.pumpAndSettle();

    expect(find.text('Select triggers'), findsOneWidget);
    await tester.tap(find.text('Stress'));
    await tester.pump();

    // Add a custom trigger
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'Late night');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Complete Check-in'));
    await tester.tap(find.text('Complete Check-in'));
    await tester.pumpAndSettle();

    expect(provider.todayCheckIn?.mood, MoodLevel.low);
    expect(provider.todayCheckIn?.triggers, containsAll(['Stress', 'Late night']));

    await tester.pumpWidget(const SizedBox());
    provider.dispose();
  });
}
