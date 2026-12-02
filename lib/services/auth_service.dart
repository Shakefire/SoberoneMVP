import 'package:shared_preferences/shared_preferences.dart';

enum AuthVerificationState {
  verified,
  verificationRequired,
  limitedUnverifiedAccess,
}

enum AuthFailureType {
  invalidCredentials,
  networkError,
  serverError,
  duplicateAccount,
  validationError,
  backendNotConfigured,
}

class AuthResult {
  final bool isSuccess;
  final AuthVerificationState verificationState;
  final AuthFailureType? failureType;
  final String? message;
  final String? verificationTargetEmail;

  const AuthResult._({
    required this.isSuccess,
    this.verificationState = AuthVerificationState.verificationRequired,
    this.failureType,
    this.message,
    this.verificationTargetEmail,
  });

  const AuthResult.success({
    AuthVerificationState verificationState = AuthVerificationState.verified,
    String? message,
    String? verificationTargetEmail,
  }) : this._(
          isSuccess: true,
          verificationState: verificationState,
          message: message,
          verificationTargetEmail: verificationTargetEmail,
        );

  const AuthResult.failure({
    required AuthFailureType type,
    required String message,
  }) : this._(
          isSuccess: false,
          failureType: type,
          message: message,
        );
}

/// Abstract authentication contract.
/// SoberOne does not have a remote authentication backend yet; default
/// implementations keep local session display state cleanly separated.
abstract class AuthService {
  const AuthService();

  bool get isConfigured;
  bool get supportsAppleSignIn;
  bool get supportsGoogleSignIn;

  String? get currentUserName => null;
  String? get currentUserEmail => null;

  Future<AuthResult> signIn({
    required String email,
    required String password,
  });

  Future<AuthResult> signUp({
    required String fullName,
    required String email,
    required String password,
    required String termsVersion,
    required String privacyVersion,
  });

  Future<AuthResult> requestPasswordReset({
    required String email,
  });

  Future<void> signOut() async {}
}

/// Honest fallback when authentication is not connected.
class UnconfiguredAuthService extends AuthService {
  const UnconfiguredAuthService();

  @override
  bool get isConfigured => false;

  @override
  bool get supportsAppleSignIn => false;

  @override
  bool get supportsGoogleSignIn => false;

  static const String _unavailableMessage =
      'Authentication backend is not connected yet. Connect a real auth service to verify accounts, or explore without an account from the welcome screen.';

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    return const AuthResult.failure(
      type: AuthFailureType.backendNotConfigured,
      message: _unavailableMessage,
    );
  }

  @override
  Future<AuthResult> signUp({
    required String fullName,
    required String email,
    required String password,
    required String termsVersion,
    required String privacyVersion,
  }) async {
    return const AuthResult.failure(
      type: AuthFailureType.backendNotConfigured,
      message: _unavailableMessage,
    );
  }

  @override
  Future<AuthResult> requestPasswordReset({
    required String email,
  }) async {
    return const AuthResult.failure(
      type: AuthFailureType.backendNotConfigured,
      message:
          'Password recovery requires a connected authentication backend.',
    );
  }
}

/// Temporary local frontend session passthrough until a production
/// authentication backend is connected.
class LocalAuthService extends AuthService {
  static const String _sessionEmailKey = 'local_auth_email';
  static const String _sessionNameKey = 'local_auth_name';

  static String? _cachedEmail;
  static String? _cachedName;

  const LocalAuthService();

  @override
  bool get isConfigured => true;

  @override
  bool get supportsAppleSignIn => false;

  @override
  bool get supportsGoogleSignIn => false;

  @override
  String? get currentUserEmail => _cachedEmail;

  @override
  String? get currentUserName => _cachedName;

  static Future<void> hydrateSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _cachedEmail = prefs.getString(_sessionEmailKey);
      _cachedName = prefs.getString(_sessionNameKey);
    } catch (_) {}
  }

  Future<void> _saveSession({String? email, String? name}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (email != null) await prefs.setString(_sessionEmailKey, email);
      if (name != null) await prefs.setString(_sessionNameKey, name);
    } catch (_) {}
  }

  Future<void> _removeSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_sessionEmailKey);
    } catch (_) {}
  }

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final trimmed = email.trim();
    _cachedEmail = trimmed;
    _saveSession(email: trimmed);
    return AuthResult.success(
      verificationState: AuthVerificationState.verified,
      verificationTargetEmail: trimmed,
    );
  }

  @override
  Future<AuthResult> signUp({
    required String fullName,
    required String email,
    required String password,
    required String termsVersion,
    required String privacyVersion,
  }) async {
    final trimmedName = fullName.trim();
    final trimmedEmail = email.trim();
    _cachedName = trimmedName;
    _cachedEmail = trimmedEmail;
    _saveSession(email: trimmedEmail, name: trimmedName);
    return AuthResult.success(
      verificationState: AuthVerificationState.verified,
      verificationTargetEmail: trimmedEmail,
    );
  }

  @override
  Future<AuthResult> requestPasswordReset({
    required String email,
  }) async {
    return AuthResult.success(
      message:
          'Frontend preview only: email recovery requires an authentication service.',
      verificationTargetEmail: email.trim(),
    );
  }

  @override
  Future<void> signOut() async {
    _cachedEmail = null;
    _removeSession();
  }
}
