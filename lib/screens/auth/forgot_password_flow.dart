import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'widgets/auth_widgets.dart';

/// Screen 1 — Enter email for Forgot password UI flow.
class ForgotPasswordEmailScreen extends StatefulWidget {
  final String initialEmail;

  const ForgotPasswordEmailScreen({
    super.key,
    this.initialEmail = '',
  });

  @override
  State<ForgotPasswordEmailScreen> createState() =>
      _ForgotPasswordEmailScreenState();
}

class _ForgotPasswordEmailScreenState extends State<ForgotPasswordEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _continue() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ForgotPasswordCheckEmailScreen(
          email: _emailController.text.trim(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScreenShell(
      heading: 'Forgot password?',
      supportingHeading: 'Enter your account email address.',
      description:
          'This flow prepares your password recovery details. Email delivery and reset links will connect once backend authentication is added.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthTextField(
              label: 'Email address',
              hint: 'Enter your email address',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              validator: AuthValidators.validateEmail,
              onFieldSubmitted: (_) => _continue(),
            ),
            const SizedBox(height: 22),
            AuthPrimaryButton(
              label: 'Continue',
              onPressed: _continue,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Back to sign in'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen 2 — Check your email visual state (frontend UI preview only).
class ForgotPasswordCheckEmailScreen extends StatefulWidget {
  final String email;

  const ForgotPasswordCheckEmailScreen({
    super.key,
    required this.email,
  });

  @override
  State<ForgotPasswordCheckEmailScreen> createState() =>
      _ForgotPasswordCheckEmailScreenState();
}

class _ForgotPasswordCheckEmailScreenState
    extends State<ForgotPasswordCheckEmailScreen> {
  String? _resendNotice;

  void _onResend() {
    setState(() {
      _resendNotice =
          'Email delivery is not available yet because no backend email service is connected.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final boxColor = isDark ? AppColors.surfaceDark : AppColors.baseWhite;
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;
    final textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.slateText;

    return AuthScreenShell(
      heading: 'Check your email',
      supportingHeading: 'Recovery UI preview',
      description:
          'When authentication is connected, password reset instructions will be sent to the address below. No email has been sent yet.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: boxColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.mark_email_unread_outlined,
                  color: AppColors.primaryBlue,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.email,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_resendNotice != null) AuthNoticeBanner(message: _resendNotice!),
          AuthPrimaryButton(
            label: 'Continue to new password',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ForgotPasswordNewPasswordScreen(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _onResend,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('Resend'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).popUntil(
              (route) => route.settings.name == '/login' || route.isFirst,
            ),
            child: const Text('Back to sign in'),
          ),
        ],
      ),
    );
  }
}

/// Screen 3 — Create new password form (validates locally without backend save).
class ForgotPasswordNewPasswordScreen extends StatefulWidget {
  const ForgotPasswordNewPasswordScreen({super.key});

  @override
  State<ForgotPasswordNewPasswordScreen> createState() =>
      _ForgotPasswordNewPasswordScreenState();
}

class _ForgotPasswordNewPasswordScreenState
    extends State<ForgotPasswordNewPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _newPasswordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ForgotPasswordCompleteScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScreenShell(
      heading: 'Create new password',
      supportingHeading: 'Set a strong password',
      description:
          'Use at least 8 characters, with a mix of letters and numbers. Saving the password to your account awaits backend integration.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthTextField(
              label: 'New password',
              hint: 'Create a new password',
              controller: _newPasswordController,
              obscureText: _obscureNew,
              textInputAction: TextInputAction.next,
              validator: AuthValidators.validateSignUpPassword,
              suffixAction: IconButton(
                tooltip: _obscureNew ? 'Show password' : 'Hide password',
                onPressed: () => setState(() => _obscureNew = !_obscureNew),
                icon: Icon(
                  _obscureNew
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            const SizedBox(height: 16),
            AuthTextField(
              label: 'Confirm new password',
              hint: 'Re-enter your new password',
              controller: _confirmController,
              obscureText: _obscureConfirm,
              textInputAction: TextInputAction.done,
              validator: (val) {
                if (val == null || val.isEmpty) {
                  return 'Please confirm your new password.';
                }
                if (val != _newPasswordController.text) {
                  return 'Passwords do not match.';
                }
                return null;
              },
              suffixAction: IconButton(
                tooltip: _obscureConfirm ? 'Show password' : 'Hide password',
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 22),
            AuthPrimaryButton(
              label: 'Reset password',
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen 4 — Password reset complete UI state (returns to sign in).
class ForgotPasswordCompleteScreen extends StatelessWidget {
  const ForgotPasswordCompleteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScreenShell(
      heading: 'Password reset complete',
      supportingHeading: 'Ready to return to sign in',
      description:
          'The frontend password reset preview is complete. No password was changed on a server because backend authentication is not connected yet.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthPrimaryButton(
            label: 'Return to sign in',
            onPressed: () => Navigator.of(context).popUntil(
              (route) => route.settings.name == '/login' || route.isFirst,
            ),
          ),
        ],
      ),
    );
  }
}
