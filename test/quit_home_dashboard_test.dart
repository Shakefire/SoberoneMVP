import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sober_one/core/theme/app_theme.dart';
import 'package:sober_one/models/check_in.dart';
import 'package:sober_one/models/milestone.dart';
import 'package:sober_one/models/sobriety_profile.dart';
import 'package:sober_one/providers/check_in_provider.dart';
import 'package:sober_one/providers/community_provider.dart';
import 'package:sober_one/providers/sobriety_provider.dart';
import 'package:sober_one/providers/sos_provider.dart';
import 'package:sober_one/screens/home/widgets/sobriety_arc_gauge.dart';
import 'package:sober_one/screens/main_navigation_screen.dart';
import 'package:sober_one/services/auth_service.dart';

Widget _buildDashboardHost({
  required SobrietyProvider sobriety,
  CheckInProvider? checkIn,
  bool disableAnimations = false,
}) {
  return MultiProvider(
    providers: [
      Provider<AuthService>.value(value: const LocalAuthService()),
      ChangeNotifierProvider<SobrietyProvider>.value(value: sobriety),
      ChangeNotifierProvider<SosProvider>(
        create: (_) => SosProvider(),
      ),
      ChangeNotifierProvider<CheckInProvider>(
        create: (_) => checkIn ?? CheckInProvider(),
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
        ),
        child: child ?? const SizedBox.shrink(),
      ),
      home: const MainNavigationScreen(),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('SobrietyProfile merges overlapping intervals for total abstinent days',
      () {
    final base = DateTime(2026, 1, 1);
    final uniqueDays = SobrietyProfile.calculateUniqueAbstinentDays([
      AbstinenceInterval(
        start: base,
        end: base.add(const Duration(days: 10)),
      ),
      // Overlapping 5 days with first interval + 5 new days -> 15 unique days
      AbstinenceInterval(
        start: base.add(const Duration(days: 5)),
        end: base.add(const Duration(days: 15)),
      ),
      // Separate 6-day streak -> total 21 unique days
      AbstinenceInterval(
        start: base.add(const Duration(days: 20)),
        end: base.add(const Duration(days: 26)),
      ),
    ]);
    expect(uniqueDays, 21);
  });

  testWidgets(
      'Quit Mode Home displays user data, greeting, milestone, stats, reasons, and 5-slot nav',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sobriety = SobrietyProvider();
    sobriety.updateUserName('Sarah');
    sobriety.updateCurrency(code: 'GBP', symbol: '£');
    // Record a prior 38-day streak ending 60 days ago, then a current 43-day streak -> 81 total days
    final earlierEnd = DateTime.now().subtract(const Duration(days: 60));
    sobriety.updateProfile(
      habitName: 'Alcohol',
      quitDate: earlierEnd.subtract(const Duration(days: 38)),
      dailyCost: 8.0,
      recoveryReasons: const ['Physical health', 'Sleep & energy', 'My kids'],
    );
    sobriety.recordLapse(lapseTime: earlierEnd);
    sobriety.updateProfile(
      quitDate: DateTime.now().subtract(const Duration(days: 43, hours: 1)),
    );

    await tester.pumpWidget(_buildDashboardHost(sobriety: sobriety));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));

    expect(find.textContaining('Sarah'), findsOneWidget);
    expect(find.text('Alcohol'), findsOneWidget);
    expect(find.text('43'), findsNWidgets(2)); // Hero counter + Longest streak
    expect(find.text('days alcohol-free'), findsOneWidget);
    expect(find.text('17 days to 2 months'), findsOneWidget);
    expect(find.text('81'), findsOneWidget);
    expect(find.text('Total days'), findsOneWidget);
    expect(find.text('Longest streak'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('£344'), findsOneWidget);
    expect(find.text('Physical health'), findsOneWidget);
    expect(find.text('Sleep & energy'), findsOneWidget);
    expect(find.text('My kids'), findsOneWidget);

    // Exact 5-item bottom navigation & icons
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('SOS'), findsOneWidget);
    expect(find.text('Community'), findsOneWidget);
    expect(find.text('Support'), findsOneWidget);
    expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    expect(find.byIcon(Icons.event_available_outlined), findsWidgets);
    expect(find.byIcon(Icons.nightlight_outlined), findsOneWidget);
    expect(find.byIcon(Icons.people_outline_rounded), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    sobriety.dispose();
  });

  testWidgets(
      'Substance selector switches trackers independently without merging histories',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sobriety = SobrietyProvider();
    sobriety.updateProfile(
      habitName: 'Alcohol',
      quitDate: DateTime.now().subtract(const Duration(days: 20)),
    );
    sobriety.addTracker(
      'Cannabis',
      quitDate: DateTime.now().subtract(const Duration(days: 5)),
      dailyCost: 0.0,
    );
    sobriety.switchTracker('Alcohol');

    await tester.pumpWidget(_buildDashboardHost(sobriety: sobriety));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('days alcohol-free'), findsOneWidget);
    expect(find.text('20'), findsNWidgets(3)); // hero, total, longest

    // Open substance selector and switch to Cannabis
    await tester.tap(find.text('Alcohol'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Your Trackers'), findsOneWidget);
    await tester.ensureVisible(find.text('Cannabis'));
    await tester.tap(find.text('Cannabis'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('days cannabis-free'), findsOneWidget);
    expect(find.text('5'), findsNWidgets(3));
    // Missing spending baseline shows setup prompt rather than invented number
    expect(find.text('Set up'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    sobriety.dispose();
  });

  testWidgets(
      'Lapse preserves total abstinent days and longest streak while starting display at Day 1',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sobriety = SobrietyProvider();
    sobriety.updateProfile(
      habitName: 'Alcohol',
      quitDate: DateTime.now().subtract(const Duration(days: 25, hours: 1)),
    );

    expect(sobriety.profile.currentStreakDays, 25);
    expect(sobriety.profile.totalAbstinentDays, 25);
    expect(sobriety.profile.longestStreakDays, 25);

    sobriety.recordLapse();
    expect(sobriety.profile.currentStreakDays, 0);
    expect(sobriety.profile.displayStreakDays, 1);
    expect(sobriety.profile.totalAbstinentDays, 25);
    expect(sobriety.profile.longestStreakDays, 25);

    await tester.pumpWidget(_buildDashboardHost(sobriety: sobriety));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('1'), findsOneWidget);
    expect(find.text('day alcohol-free'), findsOneWidget);
    expect(find.text('25'), findsNWidgets(2)); // Total days + Longest streak

    await tester.pumpWidget(const SizedBox());
    sobriety.dispose();
  });

  testWidgets(
      'Notifications bell shows top notifications without settings and Profile opens structured ProfileScreen',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sobriety = SobrietyProvider();

    await tester.pumpWidget(_buildDashboardHost(sobriety: sobriety));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    // Open top-anchored Notifications panel via bell button
    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Notifications'), findsOneWidget);
    // Settings switches must NOT appear inside notifications
    expect(find.byType(Switch), findsNothing);
    // Top alignment check: Notifications header sits in top half of screen
    expect(
      tester.getTopLeft(find.text('Notifications')).dy,
      lessThan(200),
    );

    // Dismiss notifications panel
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    // Open Settings via top-right profile/settings button
    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Password & security'), findsOneWidget);
    expect(find.text('Recovery preferences'), findsOneWidget);
    expect(find.text('Trusted contacts'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Privacy & data'), findsOneWidget);
    expect(find.text('Appearance & sound'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Log out'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Help & support'), findsOneWidget);
    expect(find.text('About SoberOne'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    sobriety.dispose();
  });

  testWidgets(
      'Navigation tabs switch cleanly and floating SOS button opens SOS toolkit',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sobriety = SobrietyProvider();

    await tester.pumpWidget(_buildDashboardHost(sobriety: sobriety));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Today tab
    await tester.tap(find.text('Today'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Daily Check-In'), findsOneWidget);

    // Community tab
    await tester.tap(find.text('Community'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Live Chat'), findsOneWidget);
    expect(find.text('Groups'), findsOneWidget);

    // Support tab
    await tester.tap(find.text('Support'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Talk to an Expert'), findsOneWidget);
    expect(find.text('AI Assistant'), findsOneWidget);

    // Central floating SOS button
    await tester.tap(find.text('SOS'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text("This will pass. Let's ride it out together."),
        findsOneWidget);
    expect(find.text('Slow breathing'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    sobriety.dispose();
  });

  testWidgets('Check-in completion state prevents accidental duplicate prompts',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sobriety = SobrietyProvider();
    final checkIn = CheckInProvider();
    await checkIn.addCheckIn(
      mood: MoodLevel.good,
      cravingLevel: 2,
      triggers: const ['Stress'],
      note: 'Calm evening walk.',
      gratitude: 'Sleep quality.',
    );
    await tester.pumpWidget(
      _buildDashboardHost(sobriety: sobriety, checkIn: checkIn),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('check-in completed'), findsOneWidget);
    await tester.tap(find.textContaining('check-in completed'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text("Today's Check-In Logged"), findsOneWidget);
    expect(find.text('Update Entry'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    sobriety.dispose();
  });

  testWidgets(
      'SobrietyArcGauge animates cleanly, respects reduced motion, and handles small screens/text scaling',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Normal motion: draws from 0 to target
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: false),
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: SobrietyArcGauge(
                progress: 0.6,
                days: 18,
                subtitle: 'days alcohol-free',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('18'), findsOneWidget);

    // Reduced motion: immediately reaches final progress without crash/leak
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(
          disableAnimations: true,
          textScaler: TextScaler.linear(1.4),
        ),
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: SobrietyArcGauge(
                progress: 0.85,
                days: 55,
                subtitle: 'days nicotine-free',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('55'), findsOneWidget);
    expect(find.text('days nicotine-free'), findsOneWidget);
  });

  test('Milestone intervals compute configurable remaining time accurately', () {
    final sobriety = SobrietyProvider();
    sobriety.configureMilestones(const [
      Milestone(
        id: '1_week',
        title: '1 week',
        description: '7 days',
        targetDuration: Duration(days: 7),
        icon: Icons.star,
      ),
      Milestone(
        id: '1_month',
        title: '1 month',
        description: '30 days',
        targetDuration: Duration(days: 30),
        icon: Icons.star,
      ),
    ]);
    sobriety.updateProfile(
      habitName: 'Nicotine',
      quitDate: DateTime.now().subtract(const Duration(days: 18, hours: 1)),
    );

    final info = sobriety.milestoneProgressInfo;
    expect(info.nextMilestone?.id, '1_month');
    expect(info.remainingText, '12 days to 1 month');
    expect(info.progress, closeTo(11 / 23, 0.05));
    sobriety.dispose();
  });
}
