import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sober_one/core/theme/app_theme.dart';
import 'package:sober_one/providers/check_in_provider.dart';
import 'package:sober_one/providers/community_provider.dart';
import 'package:sober_one/providers/settings_provider.dart';
import 'package:sober_one/providers/sobriety_provider.dart';
import 'package:sober_one/providers/sos_provider.dart';
import 'package:sober_one/screens/auth/forgot_password_flow.dart';
import 'package:sober_one/screens/auth/login_screen.dart';
import 'package:sober_one/screens/home/home_screen.dart';
import 'package:sober_one/screens/settings/about_page.dart';
import 'package:sober_one/screens/settings/account_page.dart';
import 'package:sober_one/screens/settings/appearance_sound_page.dart';
import 'package:sober_one/screens/settings/help_support_page.dart';
import 'package:sober_one/screens/settings/notifications_settings_page.dart';
import 'package:sober_one/screens/settings/password_security_page.dart';
import 'package:sober_one/screens/settings/privacy_data_page.dart';
import 'package:sober_one/screens/settings/recovery_preferences_page.dart';
import 'package:sober_one/screens/settings/settings_screen.dart';
import 'package:sober_one/screens/sos/trusted_contacts_screen.dart';
import 'package:sober_one/services/auth_service.dart';

Widget _buildTestHost({
  AuthService authService = const LocalAuthService(),
  SettingsProvider? settings,
  SobrietyProvider? sobriety,
  SosProvider? sos,
  CheckInProvider? checkIn,
  Widget home = const SettingsScreen(),
  double textScale = 1.0,
}) {
  return MultiProvider(
    providers: [
      Provider<AuthService>.value(value: authService),
      ChangeNotifierProvider<SettingsProvider>(
        create: (_) => settings ?? SettingsProvider(),
      ),
      ChangeNotifierProvider<SobrietyProvider>(
        lazy: sobriety == null,
        create: (_) => sobriety ?? SobrietyProvider(),
      ),
      ChangeNotifierProvider<SosProvider>(
        create: (_) => sos ?? SosProvider(),
      ),
      ChangeNotifierProvider<CheckInProvider>(
        create: (_) => checkIn ?? CheckInProvider(),
      ),
      ChangeNotifierProvider<CommunityProvider>(
        create: (_) => CommunityProvider(),
      ),
    ],
    child: Consumer<SettingsProvider>(
      builder: (context, s, _) => MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: s.themeMode,
        builder: (ctx, child) => MediaQuery(
          data: MediaQuery.of(ctx).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child ?? const SizedBox.shrink(),
        ),
        home: home,
      ),
    ),
  );
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalAuthService.hydrateSession();
  });

  testWidgets('Settings main page lists exact 4 groups and navigates cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestHost());
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('ACCOUNT'), findsOneWidget);
    expect(find.text('RECOVERY'), findsOneWidget);
    expect(find.text('APP SETTINGS'), findsOneWidget);
    expect(find.text('SUPPORT'), findsOneWidget);

    await tester.tap(find.text('Account').first);
    await tester.pumpAndSettle();
    expect(find.byType(AccountPage), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('About SoberOne'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('About SoberOne'));
    await tester.pumpAndSettle();
    expect(find.byType(AboutPage), findsOneWidget);
    expect(find.text('Version 1.0.0 (Build 1)'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Account edit profile validates fields and updates local name only',
      (tester) async {
    final sobriety = SobrietyProvider();
    sobriety.updateUserName('Alex');

    await tester.pumpWidget(
      _buildTestHost(
        sobriety: sobriety,
        home: const AccountPage(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();
    expect(find.byType(EditAccountPage), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Jordan Taylor');
    await tester.enterText(fields.at(1), 'invalid-email');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a valid email address.'), findsOneWidget);

    await tester.enterText(fields.at(1), 'jordan@example.com');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(sobriety.userName, 'Jordan Taylor');
    expect(find.textContaining('backend'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Password & security omits unsupported biometrics and validates Change password form',
      (tester) async {
    await tester.pumpWidget(_buildTestHost(home: const PasswordSecurityPage()));
    await tester.pumpAndSettle();

    expect(find.text('Change password'), findsOneWidget);
    expect(find.text('Biometric sign-in'), findsNothing);

    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();
    expect(find.byType(ChangePasswordPage), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'OldPass123');
    await tester.enterText(fields.at(1), 'NewPass123');
    await tester.enterText(fields.at(2), 'Mismatch123');
    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Change password'),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Change password'));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.enterText(fields.at(2), 'NewPass123');
    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Change password'),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Change password'));
    await tester.pumpAndSettle();
    expect(find.textContaining('backend authentication service'), findsOneWidget);
  });

  testWidgets('Forgot password 4-screen UI flow navigates from Login and returns to sign in',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _buildTestHost(
        home: const LoginScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.byType(ForgotPasswordEmailScreen), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'user@example.com');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.byType(ForgotPasswordCheckEmailScreen), findsOneWidget);
    expect(find.text('user@example.com'), findsOneWidget);

    await tester.tap(find.text('Resend'));
    await tester.pumpAndSettle();
    expect(find.textContaining('no backend email service'), findsOneWidget);

    await tester.tap(find.text('Continue to new password'));
    await tester.pumpAndSettle();
    expect(find.byType(ForgotPasswordNewPasswordScreen), findsOneWidget);

    final pwFields = find.byType(TextFormField);
    await tester.enterText(pwFields.at(0), 'StrongPass9');
    await tester.enterText(pwFields.at(1), 'StrongPass9');
    await tester.tap(find.text('Reset password'));
    await tester.pumpAndSettle();

    expect(find.byType(ForgotPasswordCompleteScreen), findsOneWidget);
    await tester.tap(find.text('Return to sign in'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('Quiet hours logic handles overnight and daytime ranges accurately', () {
    final settings = SettingsProvider();
    settings.setQuietHoursEnabled(true);
    settings.setQuietStartTime(const TimeOfDay(hour: 22, minute: 0));
    settings.setQuietEndTime(const TimeOfDay(hour: 7, minute: 0));

    expect(settings.isWithinQuietHours(DateTime(2026, 6, 1, 23, 30)), isTrue);
    expect(settings.isWithinQuietHours(DateTime(2026, 6, 2, 6, 15)), isTrue);
    expect(settings.isWithinQuietHours(DateTime(2026, 6, 2, 12, 0)), isFalse);

    settings.setQuietStartTime(const TimeOfDay(hour: 13, minute: 0));
    settings.setQuietEndTime(const TimeOfDay(hour: 15, minute: 0));
    expect(settings.isWithinQuietHours(DateTime(2026, 6, 2, 14, 0)), isTrue);
    expect(settings.isWithinQuietHours(DateTime(2026, 6, 2, 16, 0)), isFalse);
    settings.dispose();
  });

  testWidgets('Notifications switches and preview privacy work on Home',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final settings = SettingsProvider();
    settings.setHideNotificationPreviews(true);
    final sobriety = SobrietyProvider();
    sobriety.updateUserName('Sam');
    sobriety.updateProfile(
      habitName: 'Alcohol',
      quitDate: DateTime.now().subtract(const Duration(days: 5)),
    );

    await tester.pumpWidget(
      _buildTestHost(
        settings: settings,
        sobriety: sobriety,
        home: const HomeScreen(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('New milestone progress available'), findsOneWidget);
    expect(find.text('Details hidden while preview privacy is on.'),
        findsOneWidget);
    expect(find.textContaining('(Alcohol)'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Trusted contacts add, validate phone, edit, and confirm remove',
      (tester) async {
    final sos = SosProvider();
    await tester.pumpWidget(
      _buildTestHost(
        sos: sos,
        home: const TrustedContactsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
          "Add someone you trust so they're easy to reach when you need support."),
      findsOneWidget,
    );

    await tester.tap(find.text('Add contact'));
    await tester.pumpAndSettle();

    final inputs = find.byType(TextFormField);
    await tester.enterText(inputs.at(0), 'Jordan');
    await tester.enterText(inputs.at(1), '123');
    await tester.tap(find.text('Save contact'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid phone number.'), findsOneWidget);

    await tester.enterText(inputs.at(1), '+15559876543');
    await tester.tap(find.text('Save contact'));
    await tester.pumpAndSettle();

    expect(find.text('Jordan'), findsOneWidget);
    expect(sos.trustedContacts.length, 1);

    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Remove contact?'), findsOneWidget);
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(sos.trustedContacts, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Recovery preferences updates Quit/Reduce goal without progress stats',
      (tester) async {
    final settings = SettingsProvider();
    final sobriety = SobrietyProvider();
    sobriety.updateUserName('Taylor');
    sobriety.updateProfile(
      habitName: 'Alcohol',
      quitDate: DateTime(2026, 5, 1),
    );

    await tester.pumpWidget(
      _buildTestHost(
        settings: settings,
        sobriety: sobriety,
        home: const RecoveryPreferencesPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Quit'), findsOneWidget);
    await tester.tap(find.text('Recovery goal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reduce'));
    await tester.pumpAndSettle();
    expect(settings.recoveryGoal, RecoveryGoalMode.reduce);
    expect(find.textContaining('Longest streak'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Privacy & data UI previews Download and Delete account safely without mutating data',
      (tester) async {
    final sobriety = SobrietyProvider();
    sobriety.updateProfile(
      habitName: 'Alcohol',
      quitDate: DateTime.now().subtract(const Duration(days: 8)),
    );
    final initialDays = sobriety.profile.displayStreakDays;

    await tester.pumpWidget(
      _buildTestHost(
        sobriety: sobriety,
        home: const PrivacyDataPage(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Download my data'));
    await tester.pumpAndSettle();
    expect(find.byType(DownloadDataPage), findsOneWidget);
    await tester.tap(find.text('Request data export'));
    await tester.pumpAndSettle();
    expect(find.textContaining('not available yet'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete my account'));
    await tester.pumpAndSettle();
    expect(find.byType(DeleteAccountPage), findsOneWidget);

    await tester.tap(find.byType(CheckboxListTile));
    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Delete my account'),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete my account'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No account or data was deleted'), findsOneWidget);
    expect(sobriety.profile.displayStreakDays, initialDays);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Help & support opens FAQ, Contact support, and Report a problem UIs',
      (tester) async {
    await tester.pumpWidget(_buildTestHost(home: const HelpSupportPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Frequently asked questions'));
    await tester.pumpAndSettle();
    expect(find.byType(FaqPage), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Contact support'));
    await tester.pumpAndSettle();
    expect(find.byType(ContactSupportPage), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Report a problem'));
    await tester.pumpAndSettle();
    expect(find.byType(ReportProblemPage), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Appearance switches MaterialApp themeMode and Log out preserves recovery data',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final settings = SettingsProvider();
    final sobriety = SobrietyProvider();
    sobriety.updateUserName('Casey');
    sobriety.updateProfile(
      habitName: 'Alcohol',
      quitDate: DateTime.now().subtract(const Duration(days: 12)),
    );

    await tester.pumpWidget(
      _buildTestHost(
        settings: settings,
        sobriety: sobriety,
        home: const AppearanceSoundPage(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(settings.themeMode, ThemeMode.dark);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);

    await tester.pumpWidget(const SizedBox());
    final settings2 = SettingsProvider();
    final sobriety2 = SobrietyProvider();
    sobriety2.updateUserName('Casey');
    sobriety2.updateProfile(
      habitName: 'Alcohol',
      quitDate: DateTime.now().subtract(const Duration(days: 12)),
    );
    final streak2 = sobriety2.profile.displayStreakDays;
    await tester.pumpWidget(
      _buildTestHost(
        settings: settings2,
        sobriety: sobriety2,
        home: const SettingsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Log out'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Log out?'), findsOneWidget);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Log out'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(sobriety2.profile.displayStreakDays, streak2);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Settings pages render without overflow on 320px width and 1.4x text scale',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final page in const <Widget>[
      SettingsScreen(),
      NotificationsSettingsPage(),
      HelpSupportPage(),
      RecoveryPreferencesPage(),
      PrivacyDataPage(),
      AppearanceSoundPage(),
    ]) {
      await tester.pumpWidget(_buildTestHost(home: page, textScale: 1.4));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
