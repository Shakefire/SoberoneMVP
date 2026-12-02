import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sober_one/core/theme/app_colors.dart';
import 'package:sober_one/core/theme/app_theme.dart';
import 'package:sober_one/models/sos_models.dart';
import 'package:sober_one/providers/check_in_provider.dart';
import 'package:sober_one/providers/community_provider.dart';
import 'package:sober_one/providers/sobriety_provider.dart';
import 'package:sober_one/providers/sos_provider.dart';
import 'package:sober_one/screens/main_navigation_screen.dart';
import 'package:sober_one/screens/sos/sos_start_screen.dart';
import 'package:sober_one/services/auth_service.dart';
import 'package:sober_one/services/emergency_service.dart';

class _FakeDeviceActionLauncher implements DeviceActionLauncher {
  final List<String> dialedNumbers = [];
  bool shouldSucceed;

  _FakeDeviceActionLauncher({this.shouldSucceed = true});

  @override
  Future<DeviceActionResult> callPhone(String phoneNumber) async {
    dialedNumbers.add(phoneNumber);
    if (!shouldSucceed) {
      return DeviceActionResult(
        launched: false,
        message:
            'Phone calling is unavailable on this device. Please dial $phoneNumber manually.',
      );
    }
    return DeviceActionResult(
      launched: true,
      message: 'Opening phone dialer for $phoneNumber.',
    );
  }

  @override
  Future<DeviceActionResult> sendSms(String phoneNumber, {String? body}) async {
    return DeviceActionResult(
      launched: shouldSucceed,
      message: shouldSucceed
          ? 'Opening messaging app for $phoneNumber.'
          : 'SMS unavailable.',
    );
  }
}

Widget _buildHost({
  SobrietyProvider? sobriety,
  SosProvider? sos,
  Widget? home,
  bool disableAnimations = false,
  double textScale = 1.0,
}) {
  return MultiProvider(
    providers: [
      Provider<AuthService>.value(value: const LocalAuthService()),
      if (sobriety != null)
        ChangeNotifierProvider<SobrietyProvider>.value(value: sobriety)
      else
        ChangeNotifierProvider<SobrietyProvider>(
          create: (_) => SobrietyProvider(),
        ),
      if (sos != null)
        ChangeNotifierProvider<SosProvider>.value(value: sos)
      else
        ChangeNotifierProvider<SosProvider>(
          create: (_) => SosProvider(),
        ),
      ChangeNotifierProvider<CheckInProvider>(
        create: (_) => CheckInProvider(),
      ),
      ChangeNotifierProvider<CommunityProvider>(
        create: (_) => CommunityProvider(),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: disableAnimations,
          textScaler: TextScaler.linear(textScale),
        ),
        child: child ?? const SizedBox.shrink(),
      ),
      home: home ?? const MainNavigationScreen(),
    ),
  );
}

Future<void> _pumpTransition(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      '1-3: SOS opens in light branding from floating Home button & nav bar, omits trusted contact option, and closes back to prior screen',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sobriety = SobrietyProvider();
    final sos = SosProvider();
    await tester.pumpWidget(_buildHost(sobriety: sobriety, sos: sos));
    await _pumpTransition(tester);

    // 1. Open from Home floating SOS button
    await tester.tap(find.text('SOS'));
    await _pumpTransition(tester);

    expect(find.text("This will pass. Let's ride it out together."), findsOneWidget);
    expect(find.text('Not safe? Get urgent help'), findsOneWidget);
    // Trusted contact option removed from SOS actions
    expect(find.text('Contact someone I trust'), findsNothing);
    // Uses SoberOne light surface background
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).last);
    expect(scaffold.backgroundColor, AppColors.softSurfaceGray);
    // Bottom nav destinations should not be visible/interactive on full-screen SOS route
    expect(find.text('Community').hitTestable(), findsNothing);

    // 3a. Close returns to Home
    await tester.tap(find.byIcon(Icons.close_rounded));
    await _pumpTransition(tester);
    expect(find.text('Total days'), findsOneWidget);

    // Switch to Today tab then open SOS from navigation bar destination (2)
    await tester.tap(find.text('Today'));
    await _pumpTransition(tester);
    expect(find.text('Daily Check-In'), findsOneWidget);

    await tester.tap(find.text('SOS'));
    await _pumpTransition(tester);
    expect(find.text("This will pass. Let's ride it out together."), findsOneWidget);

    // 3b. Close returns to Today tab
    await tester.tap(find.byIcon(Icons.close_rounded));
    await _pumpTransition(tester);
    expect(find.text('Daily Check-In'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    sobriety.dispose();
    sos.dispose();
  });

  testWidgets(
      '4-7, 21-22: Default craving selection, situation switching, optional 0-10 intensity, and zero automatic relapse',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sobriety = SobrietyProvider();
    sobriety.updateProfile(
      habitName: 'Alcohol',
      quitDate: DateTime.now().subtract(const Duration(days: 12)),
    );
    final sos = SosProvider();

    await tester.pumpWidget(_buildHost(
      sobriety: sobriety,
      sos: sos,
      home: const SosStartScreen(),
    ));
    await _pumpTransition(tester);

    expect(sos.activeSession?.situation, SosSituation.craving);
    expect(sos.activeSession?.cravingIntensity, isNull);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('0: Barely there.'), findsOneWidget);
    expect(find.text('10: Overwhelming.'), findsOneWidget);

    // Tap intensity 8 -> not committed until user explicitly saves it
    await tester.ensureVisible(find.text('8'));
    await tester.tap(find.text('8'));
    await tester.pump();
    expect(sos.activeSession?.cravingIntensity, isNull);
    expect(find.text('Save intensity check (8/10)'), findsOneWidget);

    await tester.tap(find.text('Save intensity check (8/10)'));
    await tester.pump();
    expect(sos.activeSession?.cravingIntensity, 8);

    // Switch situations
    await tester.ensureVisible(find.text("I'm overwhelmed."));
    await tester.tap(find.text("I'm overwhelmed."));
    await tester.pump();
    expect(sos.activeSession?.situation, SosSituation.overwhelmed);
    expect(find.textContaining('You do not have to solve everything today.'),
        findsOneWidget);

    await tester.ensureVisible(find.text("I've already used."));
    await tester.tap(find.text("I've already used."));
    await tester.pump();
    expect(find.text('There is no shame here. Your safety comes first.'),
        findsOneWidget);
    expect(sobriety.profile.lapseDates, isEmpty);
    expect(sobriety.profile.currentStreakDays, 12);

    await tester.ensureVisible(find.text("I don't feel safe."));
    await tester.tap(find.text("I don't feel safe."));
    await tester.pump();
    expect(find.text('Immediate safety options'), findsOneWidget);
    expect(find.text('How strong is it right now?'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    sobriety.dispose();
    sos.dispose();
  });

  testWidgets(
      '8-11: Redesigned Slow breathing (during + You rode it out after screen), Surf the urge, and Grounding work offline',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sos = SosProvider();
    await tester.pumpWidget(_buildHost(sos: sos, home: const SosStartScreen()));
    await _pumpTransition(tester);

    // Pick optional before intensity 8
    await tester.ensureVisible(find.text('8'));
    await tester.tap(find.text('8'));
    await tester.pump();

    // Open redesigned Slow breathing screen
    await tester.ensureVisible(find.text('Slow breathing'));
    await tester.tap(find.text('Slow breathing'));
    await _pumpTransition(tester);

    // During screen: Slow breathing title, Pause, I'm done, Urgent help bar
    expect(find.text('Slow breathing'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text("I'm done"), findsOneWidget);

    // Pause -> Resume
    await tester.tap(find.text('Pause'));
    await tester.pump();
    expect(find.text('Resume'), findsOneWidget);
    expect(find.text('Paused'), findsOneWidget);

    // Tapping X shows leave confirmation while active
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    expect(find.text('Leave Slow breathing?'), findsOneWidget);
    await tester.tap(find.text('Stay'));
    await tester.pump();

    // Tap "I'm done" -> smooth transition to "You rode it out." completion screen
    await tester.tap(find.text("I'm done"));
    await _pumpTransition(tester);

    expect(find.text('You rode it out.'), findsOneWidget);
    expect(find.text('8'), findsWidgets);
    expect(find.text('before'), findsOneWidget);
    expect(find.text('now'), findsOneWidget);
    expect(find.text('Save & close'), findsOneWidget);
    expect(find.text('Still strong, try another tool'), findsOneWidget);

    // Tap now score 3 -> updates before > now comparison
    await tester.tap(find.text('3'));
    await tester.pump();
    expect(find.text('3'), findsWidgets);

    await tester.tap(find.text('Save & close'));
    await _pumpTransition(tester);
    expect(sos.activeSession?.lastOutcome, 'slow_breathing:completed');

    // Open Surf the urge
    await tester.ensureVisible(find.text('Surf the urge'));
    await tester.tap(find.text('Surf the urge'));
    await _pumpTransition(tester);
    expect(find.text('1. Notice without fighting'), findsOneWidget);
    await tester.ensureVisible(find.text('Next prompt'));
    await tester.tap(find.text('Next prompt'));
    await tester.pump();
    expect(find.text('2. Name physical sensations'), findsOneWidget);
    await tester.ensureVisible(find.text('Finish'));
    await tester.tap(find.text('Finish'));
    await _pumpTransition(tester);

    // Open Ground yourself and skip steps
    await tester.ensureVisible(find.text('Ground yourself'));
    await tester.tap(find.text('Ground yourself'));
    await _pumpTransition(tester);
    expect(find.text('Notice 5 things you can see'), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      await tester.ensureVisible(find.text('Skip this step'));
      await tester.tap(find.text('Skip this step'));
      await _pumpTransition(tester);
    }
    expect(sos.activeSession?.lastOutcome, 'grounding:completed');

    await tester.pumpWidget(const SizedBox());
    sos.dispose();
  });

  testWidgets(
      '14-17: Urgent help screen never invents emergency numbers when unverified, resolves verified country numbers, and works offline without AI',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sobriety = SobrietyProvider();
    sobriety.updateProfile(habitName: 'Alcohol');
    final fakeLauncher = _FakeDeviceActionLauncher(shouldSucceed: false);
    final sos = SosProvider(deviceLauncher: fakeLauncher);

    await tester.pumpWidget(_buildHost(
      sobriety: sobriety,
      sos: sos,
      home: const SosStartScreen(),
    ));
    await _pumpTransition(tester);

    await tester.tap(find.text('Not safe? Get urgent help'));
    await _pumpTransition(tester);

    // Unverified country must NOT invent 911
    expect(find.text('Verify local emergency number'), findsOneWidget);
    expect(find.textContaining('Call 911'), findsNothing);
    expect(find.text('Find available medical assistance'), findsOneWidget);
    expect(find.text('Urgent medical guidance'), findsOneWidget);
    expect(find.text('Suspected opioid overdose'), findsOneWidget);
    expect(find.text('Severe alcohol or benzodiazepine withdrawal symptoms'),
        findsOneWidget);

    // Select Nigeria -> verifies 112 dynamically
    await tester.ensureVisible(find.text('Select country to verify number'));
    await tester.tap(find.text('Select country to verify number'));
    await _pumpTransition(tester);
    await tester.tap(find.text('Nigeria').last);
    await _pumpTransition(tester);
    expect(find.text('Call 112'), findsOneWidget);

    await tester.ensureVisible(find.text('Call 112'));
    await tester.tap(find.text('Call 112'));
    await tester.pump();
    expect(find.textContaining('Phone calling is unavailable on this device'),
        findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    sobriety.dispose();
    sos.dispose();
  });

  testWidgets(
      '18-20: Reduced motion, compact 360x640 screen, and 1.4x text scaling render cleanly without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sos = SosProvider();
    await tester.pumpWidget(_buildHost(
      sos: sos,
      home: const SosStartScreen(),
      disableAnimations: true,
      textScale: 1.4,
    ));
    await tester.pump();
    expect(find.text("This will pass. Let's ride it out together."), findsOneWidget);
    expect(find.text('Not safe? Get urgent help'), findsOneWidget);

    await tester.ensureVisible(find.text('Slow breathing'));
    await tester.tap(find.text('Slow breathing'));
    await _pumpTransition(tester);
    expect(find.text("I'm done"), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    sos.dispose();
  });
}
