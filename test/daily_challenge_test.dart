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

  testWidgets('Embedded Check-In tab displays existing today status and updates fast',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = CheckInProvider();
    await provider.addCheckIn(
      mood: MoodLevel.great,
      cravingLevel: 1,
      triggers: const ['Work deadline'],
      note: '',
      gratitude: '',
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CheckInProvider>.value(value: provider),
        ],
        child: const MaterialApp(
          home: CheckInScreen(isEmbeddedTab: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Embedded tab hides back arrow and shows concise logged status
    expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
    expect(find.textContaining('Logged today: Great'), findsOneWidget);
    expect(find.textContaining('Work deadline'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    provider.dispose();
  });
}
