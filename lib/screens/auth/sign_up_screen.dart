import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/onboarding_provider.dart';
import '../../providers/sobriety_provider.dart';
import '../../services/auth_service.dart';
import '../main_navigation_screen.dart';
import '../onboarding/onboarding_screen.dart';
import 'login_screen.dart';
import 'widgets/auth_widgets.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  static Route<void> route() {
    return PageRouteBuilder<void>(
      pageBuilder: (_, _, _) => const SignUpScreen(),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
      transitionDuration: const Duration(milliseconds: 220),
    );
  }

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  static const String _termsVersion = '2026-10';
  static const String _privacyVersion = '2026-10';

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  bool _obscurePassword = true;
  bool _acceptedTerms = false;
  bool _showTermsError = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _noticeMessage;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () => _showLegalSheet(
            title: 'Terms of Service',
            body:
                'SoberOne provides recovery tracking and educational tools for personal wellness. You retain ownership of your records and may export or delete your data at any time.',
          );
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () => _showLegalSheet(
            title: 'Privacy Policy',
            body:
                'Your recovery data is private and protected. SoberOne never sells personal or health-related records. Sensitive onboarding preferences are collected separately after registration with explicit consent.',
          );
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showLegalSheet({required String title, required String body}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.baseWhite,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: isDark ? AppColors.textPrimaryDark : AppColors.primaryBlue,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              body,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: isDark ? AppColors.textSecondaryDark : AppColors.slateText,
                fontSize: 15.5,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSignUp() async {
    if (_isSubmitting) return;

    FocusScope.of(context).unfocus();
    final isFormValid = _formKey.currentState?.validate() ?? false;
    setState(() {
      _errorMessage = null;
      _noticeMessage = null;
      _showTermsError = !_acceptedTerms;
    });

    if (!isFormValid || !_acceptedTerms) {
      return;
    }

    setState(() => _isSubmitting = true);
    final authService = context.read<AuthService>();

    try {
      final result = await authService.signUp(
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        termsVersion: _termsVersion,
        privacyVersion: _privacyVersion,
      );

      if (!mounted) return;

      if (result.isSuccess) {
        TextInput.finishAutofillContext();
        try {
          context
              .read<SobrietyProvider>()
              .updateUserName(_nameController.text.trim());
        } on ProviderNotFoundException {
          // Standalone test mounts without SobrietyProvider.
        }

        if (result.verificationState ==
            AuthVerificationState.verificationRequired) {
          setState(() {
            _isSubmitting = false;
            _noticeMessage = result.message ??
                'Account created. Please check your email to verify your account before signing in.';
          });
          return;
        }

        if (result.verificationState ==
            AuthVerificationState.limitedUnverifiedAccess) {
          Navigator.of(context).pushAndRemoveUntil(
            PageRouteBuilder<void>(
              pageBuilder: (_, _, _) => const MainNavigationScreen(),
              transitionsBuilder: (_, animation, _, child) =>
                  FadeTransition(opacity: animation, child: child),
              transitionDuration: const Duration(milliseconds: 280),
            ),
            (route) => false,
          );
          return;
        }

        // Verified session: proceed to optional progressive recovery onboarding
        Navigator.of(context).pushAndRemoveUntil(
          PageRouteBuilder<void>(
            pageBuilder: (_, _, _) => ChangeNotifierProvider(
              create: (_) => OnboardingProvider(),
              child: const OnboardingFlowScreen(),
            ),
            transitionsBuilder: (_, animation, _, child) =>
                FadeTransition(opacity: animation, child: child),
            transitionDuration: const Duration(milliseconds: 280),
          ),
          (route) => false,
        );
      } else {
        setState(() {
          _isSubmitting = false;
          _errorMessage = result.message ??
              'Unable to create your account right now. Please try again.';
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage =
            'A network or server error occurred. Please try again shortly.';
      });
    }
  }

  void _navigateToLogin() {
    Navigator.of(context).pushReplacement(LoginScreen.route());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authService = context.watch<AuthService>();
    final linkColor = isDark ? AppColors.accentCyan : AppColors.primaryBlue;
    final bodyTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.slateText;
    final mutedTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.slateMuted;
    final checkboxBorderColor = _showTermsError
        ? AppColors.danger
        : (isDark ? AppColors.borderDark : AppColors.borderLightGray);

    return AuthScreenShell(
      heading: 'Create your account.',
      supportingHeading: 'A fresh start begins here.',
      description: 'Create your account and start your recovery journey.',
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_errorMessage != null)
                AuthErrorBanner(message: _errorMessage!),
              if (_noticeMessage != null)
                AuthNoticeBanner(message: _noticeMessage!),

              // 1. Full name
              AuthTextField(
                label: 'Full name',
                hint: 'Enter your full name',
                controller: _nameController,
                enabled: !_isSubmitting,
                keyboardType: TextInputType.name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                validator: AuthValidators.validateFullName,
              ),

              const SizedBox(height: 18),

              // 2. Email address
              AuthTextField(
                label: 'Email address',
                hint: 'Enter your email address',
                controller: _emailController,
                enabled: !_isSubmitting,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: AuthValidators.validateEmail,
              ),

              const SizedBox(height: 18),

              // 3. Password
              AuthTextField(
                label: 'Password',
                hint: 'Create a password',
                controller: _passwordController,
                enabled: !_isSubmitting,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                validator: AuthValidators.validateSignUpPassword,
                onFieldSubmitted: (_) => _handleSignUp(),
                suffixAction: AuthPasswordToggle(
                  isObscured: _obscurePassword,
                  onToggle: () => setState(() {
                    _obscurePassword = !_obscurePassword;
                  }),
                ),
              ),

              const SizedBox(height: 8),

              // Password requirement guidance
              Text(
                'Use at least 8 characters, with a mix of letters and numbers.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: mutedTextColor,
                  fontSize: 13.5,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 20),

              // Terms acceptance
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _isSubmitting
                    ? null
                    : () => setState(() {
                          _acceptedTerms = !_acceptedTerms;
                          if (_acceptedTerms) {
                            _showTermsError = false;
                          }
                        }),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      width: 22,
                      height: 22,
                      margin: const EdgeInsets.only(top: 1),
                      decoration: BoxDecoration(
                        color: _acceptedTerms
                            ? linkColor
                            : (isDark
                                ? AppColors.surfaceDark
                                : AppColors.baseWhite),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: _acceptedTerms ? linkColor : checkboxBorderColor,
                          width: 1.5,
                        ),
                      ),
                      child: _acceptedTerms
                          ? const Icon(
                              Icons.check_rounded,
                              size: 15,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: bodyTextColor,
                            fontSize: 14.5,
                            height: 1.45,
                          ),
                          children: [
                            const TextSpan(text: 'I agree to the '),
                            TextSpan(
                              text: 'Terms of Service',
                              recognizer: _termsRecognizer,
                              style: TextStyle(
                                color: linkColor,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.underline,
                                decorationColor: linkColor,
                              ),
                            ),
                            const TextSpan(text: ' and '),
                            TextSpan(
                              text: 'Privacy Policy',
                              recognizer: _privacyRecognizer,
                              style: TextStyle(
                                color: linkColor,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.underline,
                                decorationColor: linkColor,
                              ),
                            ),
                            const TextSpan(text: '.'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (_showTermsError) ...[
                const SizedBox(height: 8),
                Text(
                  'Please agree to the Terms of Service and Privacy Policy to continue.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.danger,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Primary CTA
              AuthPrimaryButton(
                label: 'Create account',
                isLoading: _isSubmitting,
                onPressed: _handleSignUp,
              ),

              // Conditional social auth (shown ONLY when genuinely configured)
              if (authService.supportsAppleSignIn ||
                  authService.supportsGoogleSignIn) ...[
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: isDark
                            ? AppColors.borderDark
                            : AppColors.borderLight,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        'OR',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: mutedTextColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: isDark
                            ? AppColors.borderDark
                            : AppColors.borderLight,
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 24),

              // Login switch link
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Already have an account?',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: mutedTextColor,
                      fontSize: 15,
                    ),
                  ),
                  TextButton(
                    onPressed: _isSubmitting ? null : _navigateToLogin,
                    style: TextButton.styleFrom(
                      foregroundColor: linkColor,
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    child: Text(
                      'Sign in',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: linkColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
