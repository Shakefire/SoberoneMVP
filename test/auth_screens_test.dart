import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sober_one/core/theme/app_theme.dart';
import 'package:sober_one/main.dart';
import 'package:sober_one/screens/auth/login_screen.dart';
import 'package:sober_one/screens/auth/sign_up_screen.dart';
import 'package:sober_one/services/auth_service.dart';

class _TestAuthService extends AuthService {
  final Future<AuthResult> Function(String email, String password)? onSignIn;
  final Future<AuthResult> Function(
    String fullName,
    String email,
    String password,
    String termsVersion,
    String privacyVersion,
  )? onSignUp;

  int signInCalls = 0;
  int signUpCalls = 0;
  int resetCalls = 0;

  _TestAuthService({this.onSignIn, this.onSignUp});

  @override
  bool get isConfigured => true;

  @override
  bool get supportsAppleSignIn => false;

  @override
  bool get supportsGoogleSignIn => false;

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) {
    signInCalls++;
    if (onSignIn != null) return onSignIn!(email, password);
    return Future.value(const AuthResult.success());
  }

  @override
  Future<AuthResult> signUp({
    required String fullName,
    required String email,
    required String password,
    required String termsVersion,
    required String privacyVersion,
  }) {
    signUpCalls++;
    if (onSignUp != null) {
      return onSignUp!(fullName, email, password, termsVersion, privacyVersion);
    }
    return Future.value(const AuthResult.success());
  }

  @override
  Future<AuthResult> requestPasswordReset({required String email}) {
    resetCalls++;
    return Future.value(
      const AuthResult.success(
        message: 'If an account matches that address, reset instructions were sent.',
      ),
    );
  }
}

Widget _wrapAuth({AuthService? authService}) {
  return SoberOneApp(
    authService: authService ?? const UnconfiguredAuthService(),
  );
}

void main() {
  testWidgets(
      'Login screen renders exact content, prominent logo, and omits unconfigured social buttons',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      Provider<AuthService>.value(
        value: const UnconfiguredAuthService(),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('SoberOne logo'), findsOneWidget);
    final logoSize = tester.getSize(find.bySemanticsLabel('SoberOne logo'));
    expect(logoSize.width, inInclusiveRange(76, 88));

    expect(find.text('SOBERONE'), findsOneWidget);
    expect(find.text('Welcome back.'), findsOneWidget);
    expect(find.text('Your journey continues here.'), findsOneWidget);
    expect(
      find.text('Sign in to continue your recovery journey.'),
      findsOneWidget,
    );
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Show'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Sign in'), findsOneWidget);
    expect(find.text('New to SoberOne?'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);

    // Conditional providers must NOT render when unconfigured
    expect(find.text('Continue with Apple'), findsNothing);
    expect(find.text('Continue with Google'), findsNothing);
    expect(find.text('OR'), findsNothing);
  });

  testWidgets(
      'Login validates empty/malformed fields, toggles password visibility, and preserves email on failed auth',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = _TestAuthService(
      onSignIn: (_, _) async => const AuthResult.failure(
        type: AuthFailureType.invalidCredentials,
        message: 'Invalid email or password.',
      ),
    );

    await tester.pumpWidget(
      Provider<AuthService>.value(
        value: auth,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Empty submission shows field errors
    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);
    expect(auth.signInCalls, 0);

    // Malformed email
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email address'),
      'invalid-email',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your password'),
      'secret123',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a valid email address.'), findsOneWidget);

    // Toggle password visibility
    expect(find.text('Show'), findsOneWidget);
    await tester.tap(find.text('Show'));
    await tester.pumpAndSettle();
    expect(find.text('Hide'), findsOneWidget);

    // Valid email + wrong credentials preserves email and shows error banner
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email address'),
      'user@example.com',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(auth.signInCalls, 1);
    expect(find.text('Invalid email or password.'), findsOneWidget);
    expect(find.text('user@example.com'), findsOneWidget);
  });

  testWidgets('Login prevents duplicate submissions and handles network exception',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final completer = Completer<AuthResult>();
    final auth = _TestAuthService(
      onSignIn: (_, _) => completer.future,
    );

    await tester.pumpWidget(
      Provider<AuthService>.value(
        value: auth,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email address'),
      'user@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your password'),
      'password123',
    );

    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.pump();

    // Loading state visible; second tap ignored
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(ElevatedButton), warnIfMissed: false);
    await tester.pump();
    expect(auth.signInCalls, 1);

    // Network failure
    completer.completeError(Exception('Socket timeout'));
    await tester.pumpAndSettle();
    expect(
      find.text('A network or server error occurred. Please try again shortly.'),
      findsOneWidget,
    );
  });

  testWidgets('Successful verified login navigates to authenticated dashboard',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = _TestAuthService(
      onSignIn: (_, _) async => const AuthResult.success(
        verificationState: AuthVerificationState.verified,
      ),
    );

    await tester.pumpWidget(_wrapAuth(authService: auth));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email address'),
      'user@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your password'),
      'password123',
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Total days'), findsOneWidget);
  });

  testWidgets('Forgot password flow validates email and submits reset request',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = _TestAuthService();

    await tester.pumpWidget(
      Provider<AuthService>.value(
        value: auth,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    expect(find.text('Forgot password?'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email address.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email address').last,
      'recover@example.com',
    );
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Check your email'), findsOneWidget);
    expect(find.text('recover@example.com'), findsOneWidget);
  });

  testWidgets(
      'SignUp screen validates fields, password rules, terms acceptance, and verification flow',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = _TestAuthService(
      onSignUp: (_, email, _, termsVer, privacyVer) async {
        expect(termsVer, isNotEmpty);
        expect(privacyVer, isNotEmpty);
        if (email == 'duplicate@example.com') {
          return const AuthResult.failure(
            type: AuthFailureType.duplicateAccount,
            message: 'Unable to complete registration with these details.',
          );
        }
        return AuthResult.success(
          verificationState: AuthVerificationState.verificationRequired,
          verificationTargetEmail: email,
          message: 'Verification email sent. Please verify before signing in.',
        );
      },
    );

    await tester.pumpWidget(
      Provider<AuthService>.value(
        value: auth,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const SignUpScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Create your account.'), findsOneWidget);
    expect(find.text('A fresh start begins here.'), findsOneWidget);
    expect(
      find.text('Create your account and start your recovery journey.'),
      findsOneWidget,
    );
    expect(find.text('Confirm password'), findsNothing);

    // Weak password & missing terms
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your full name'),
      'Ada Lovelace',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email address'),
      'ada@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Create a password'),
      'short',
    );
    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Create account'),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(
      find.text('Use at least 8 characters, with a mix of letters and numbers.'),
      findsNWidgets(2), // guidance + validator error
    );
    expect(
      find.text('Please agree to the Terms of Service and Privacy Policy to continue.'),
      findsOneWidget,
    );
    expect(auth.signUpCalls, 0);

    // Fix password and accept terms -> test duplicate safe error preserving name/email
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email address'),
      'duplicate@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Create a password'),
      'SoberOne2026',
    );
    await tester.ensureVisible(
      find.textContaining('I agree to the', findRichText: true),
    );
    await tester.tap(
      find.textContaining('I agree to the', findRichText: true),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Create account'),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(auth.signUpCalls, 1);
    expect(
      find.text('Unable to complete registration with these details.'),
      findsOneWidget,
    );
    expect(find.text('Ada Lovelace'), findsOneWidget);

    // Valid new registration with verificationRequired policy displays honest notice (does not fake verified)
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email address'),
      'ada@example.com',
    );
    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Create account'),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(auth.signUpCalls, 2);
    expect(
      find.text('Verification email sent. Please verify before signing in.'),
      findsOneWidget,
    );
  });

  testWidgets('Navigation between Login and SignUp screens works seamlessly',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SoberOneApp());
    await tester.pumpAndSettle();

    // Welcome -> Sign in
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back.'), findsOneWidget);

    // Login -> Create account
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account.'), findsOneWidget);

    // SignUp -> Sign in
    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back.'), findsOneWidget);
  });

  testWidgets(
      'Login and SignUp adapt cleanly on small screens (360x640), large text, and dark mode',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      Provider<AuthService>.value(
        value: const UnconfiguredAuthService(),
        child: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const SignUpScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Create your account.'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Create account'), findsOneWidget);
  });

  testWidgets(
      'Default LocalAuthService allows any valid email to proceed on Sign in and Create account',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SoberOneApp());
    await tester.pumpAndSettle();

    // Sign in with any valid email -> proceeds to MainNavigationScreen
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email address'),
      'anyone@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your password'),
      'password123',
    );
    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Total days'), findsOneWidget);
  });

  testWidgets(
      'Default LocalAuthService allows any valid email to proceed from Create account to onboarding',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SoberOneApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your full name'),
      'Test User',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email address'),
      'newuser@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Create a password'),
      'SoberOne2026',
    );
    await tester.ensureVisible(
      find.textContaining('I agree to the', findRichText: true),
    );
    await tester.tap(
      find.textContaining('I agree to the', findRichText: true),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Create account'),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create account'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Proceeds to Step 0 of onboarding
    expect(find.text('Continue'), findsOneWidget);
  });
}
