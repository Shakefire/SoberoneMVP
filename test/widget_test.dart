import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sober_one/core/theme/app_theme.dart';
import 'package:sober_one/main.dart';
import 'package:sober_one/providers/check_in_provider.dart';
import 'package:sober_one/providers/community_provider.dart';
import 'package:sober_one/providers/sobriety_provider.dart';
import 'package:sober_one/screens/onboarding/onboarding_screen.dart';

void main() {
  testWidgets(
      'Welcome screen renders clean branding, hierarchy, and strict CTA order',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SoberOneApp());
    await tester.pumpAndSettle();

    // Existing logo and brand identity
    expect(find.bySemanticsLabel('SoberOne logo'), findsOneWidget);
    expect(find.text('SOBERONE'), findsOneWidget);

    // Heading & supporting text
    expect(find.text('A better day starts here.'), findsOneWidget);
    expect(
      find.text('Support for your recovery, one step at a time.'),
      findsOneWidget,
    );

    // Three actions in exact order: Sign in -> Create account -> Explore without an account
    final signInFinder = find.text('Sign in');
    final createAccountFinder = find.text('Create account');
    final exploreFinder = find.text('Explore without an account');

    expect(signInFinder, findsOneWidget);
    expect(createAccountFinder, findsOneWidget);
    expect(exploreFinder, findsOneWidget);

    final signInY = tester.getTopLeft(signInFinder).dy;
    final createAccountY = tester.getTopLeft(createAccountFinder).dy;
    final exploreY = tester.getTopLeft(exploreFinder).dy;

    expect(signInY, lessThan(createAccountY));
    expect(createAccountY, lessThan(exploreY));

    // Verify generous button touch targets (>= 56px for primary/secondary CTAs, >= 48px for guest)
    final signInBtnBox =
        tester.getSize(find.ancestor(of: signInFinder, matching: find.byType(ElevatedButton)));
    final createBtnBox =
        tester.getSize(find.ancestor(of: createAccountFinder, matching: find.byType(ElevatedButton)));
    final exploreBtnBox =
        tester.getSize(find.ancestor(of: exploreFinder, matching: find.byType(TextButton)));

    expect(signInBtnBox.height, greaterThanOrEqualTo(56.0));
    expect(createBtnBox.height, greaterThanOrEqualTo(56.0));
    expect(exploreBtnBox.height, greaterThanOrEqualTo(48.0));

    // Verify unwanted clutter, extra copy, and support links are removed
    expect(find.text('Already need support?'), findsNothing);
    expect(find.text('Access recovery support'), findsNothing);
    expect(find.text('You can explore without registering.'), findsNothing);
    expect(find.text('Small steps. Real progress. A healthier future.'), findsNothing);
  });

  testWidgets('Sign in opens dedicated LoginScreen', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SoberOneApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back.'), findsOneWidget);
    expect(find.text('Your journey continues here.'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });

  testWidgets('Create account opens dedicated SignUpScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SoberOneApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Create your account.'), findsOneWidget);
    expect(find.text('A fresh start begins here.'), findsOneWidget);
    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });

  testWidgets('Welcome screen adapts to small phones and large text scaling',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const OnboardingScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('A better day starts here.'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Explore without an account'), findsOneWidget);
  });

  testWidgets('Welcome screen renders cleanly in dark mode',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SobrietyProvider()),
          ChangeNotifierProvider(create: (_) => CheckInProvider()),
          ChangeNotifierProvider(create: (_) => CommunityProvider()),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const OnboardingScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('A better day starts here.'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('Explore without an account opens usable guest experience',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SoberOneApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Explore without an account'));
    await tester.tap(find.text('Explore without an account'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Total days'), findsOneWidget);
    expect(find.text('Longest streak'), findsOneWidget);
  });
}
