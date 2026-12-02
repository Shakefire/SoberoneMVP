import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../services/auth_service.dart';
import '../main_navigation_screen.dart';
import 'forgot_password_flow.dart';
import 'sign_up_screen.dart';
import 'widgets/auth_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const String routeName = '/login';

  static Route<void> route() {
    return PageRouteBuilder<void>(
      settings: const RouteSettings(name: routeName),
      pageBuilder: (_, _, _) => const LoginScreen(),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
      transitionDuration: const Duration(milliseconds: 220),
    );
  }

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _noticeMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (_isSubmitting) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _errorMessage = null;
      _noticeMessage = null;
    });

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSubmitting = true);
    final authService = context.read<AuthService>();

    try {
      final result = await authService.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      if (result.isSuccess) {
        if (result.verificationState ==
            AuthVerificationState.verificationRequired) {
          setState(() {
            _isSubmitting = false;
            _noticeMessage = result.message ??
                'Please verify your email address before accessing your account.';
          });
          return;
        }

        TextInput.finishAutofillContext();
        Navigator.of(context).pushAndRemoveUntil(
          PageRouteBuilder<void>(
            pageBuilder: (_, _, _) => const MainNavigationScreen(),
            transitionsBuilder: (_, animation, _, child) =>
                FadeTransition(opacity: animation, child: child),
            transitionDuration: const Duration(milliseconds: 300),
          ),
          (route) => false,
        );
      } else {
        setState(() {
          _isSubmitting = false;
          _errorMessage = result.message ??
              'Unable to sign in right now. Please check your details and try again.';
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

  void _openForgotPassword() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ForgotPasswordEmailScreen(
          initialEmail: _emailController.text.trim(),
        ),
      ),
    );
  }

  void _navigateToSignUp() {
    Navigator.of(context).pushReplacement(SignUpScreen.route());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authService = context.watch<AuthService>();
    final linkColor = isDark ? AppColors.accentCyan : AppColors.primaryBlue;
    final mutedTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.slateMuted;

    return AuthScreenShell(
      heading: 'Welcome back.',
      supportingHeading: 'Your journey continues here.',
      description: 'Sign in to continue your recovery journey.',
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

              // 1. Email address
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

              // 2. Password
              AuthTextField(
                label: 'Password',
                hint: 'Enter your password',
                controller: _passwordController,
                enabled: !_isSubmitting,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                validator: AuthValidators.validateLoginPassword,
                onFieldSubmitted: (_) => _handleSignIn(),
                suffixAction: AuthPasswordToggle(
                  isObscured: _obscurePassword,
                  onToggle: () => setState(() {
                    _obscurePassword = !_obscurePassword;
                  }),
                ),
              ),

              const SizedBox(height: 8),

              // Recovery action
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _isSubmitting ? null : _openForgotPassword,
                  style: TextButton.styleFrom(
                    foregroundColor: linkColor,
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                  ),
                  child: Text(
                    'Forgot password?',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: linkColor,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Primary CTA
              AuthPrimaryButton(
                label: 'Sign in',
                isLoading: _isSubmitting,
                onPressed: _handleSignIn,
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

              // Registration switch link
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'New to SoberOne?',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: mutedTextColor,
                      fontSize: 15,
                    ),
                  ),
                  TextButton(
                    onPressed: _isSubmitting ? null : _navigateToSignUp,
                    style: TextButton.styleFrom(
                      foregroundColor: linkColor,
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    child: Text(
                      'Create account',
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
