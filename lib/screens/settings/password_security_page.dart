import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'settings_widgets.dart';

/// Password & security screen (frontend-only).
/// Shows Change password; omits Biometric sign-in because SoberOne does not
/// implement biometric hardware authentication yet.
class PasswordSecurityPage extends StatelessWidget {
  const PasswordSecurityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsPageShell(
      title: 'Password & security',
      children: [
        SettingsGroupContainer(
          children: [
            SettingsRow(
              icon: Icons.lock_outline_rounded,
              title: 'Change password',
              subtitle: 'Update your password',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ChangePasswordPage(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Change password frontend form & validation (no fake backend response).
class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _hideCurrent = true;
  bool _hideNew = true;
  bool _hideConfirm = true;
  String? _statusMessage;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    setState(() => _statusMessage = null);

    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _statusMessage =
          'Password format validated. Updating your password requires a backend authentication service, which is not connected yet.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final surface = settingsSurfaceColor(context);
    final muted = settingsMutedTextColor(context);
    final accent = settingsAccentColor(context);

    return SettingsPageShell(
      title: 'Change password',
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: settingsDividerColor(context)),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Use at least 8 characters, with a mix of letters and numbers.',
                  style: TextStyle(fontSize: 13.5, color: muted, height: 1.4),
                ),
                const SizedBox(height: 16),
                if (_statusMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(
                      _statusMessage!,
                      style: TextStyle(
                        color: accent,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ),
                TextFormField(
                  controller: _currentController,
                  obscureText: _hideCurrent,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Current password',
                    suffixIcon: IconButton(
                      tooltip: _hideCurrent
                          ? 'Show current password'
                          : 'Hide current password',
                      onPressed: () =>
                          setState(() => _hideCurrent = !_hideCurrent),
                      icon: Icon(_hideCurrent
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                    ),
                  ),
                  validator: (val) => (val == null || val.isEmpty)
                      ? 'Enter your current password.'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _newController,
                  obscureText: _hideNew,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'New password',
                    suffixIcon: IconButton(
                      tooltip: _hideNew
                          ? 'Show new password'
                          : 'Hide new password',
                      onPressed: () => setState(() => _hideNew = !_hideNew),
                      icon: Icon(_hideNew
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.length < 8) {
                      return 'Must be at least 8 characters.';
                    }
                    if (!RegExp(r'[A-Za-z]').hasMatch(val) ||
                        !RegExp(r'\d').hasMatch(val)) {
                      return 'Include at least one letter and one number.';
                    }
                    if (val == _currentController.text) {
                      return 'Choose a password different from your current one.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _confirmController,
                  obscureText: _hideConfirm,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: 'Confirm new password',
                    suffixIcon: IconButton(
                      tooltip: _hideConfirm
                          ? 'Show password confirmation'
                          : 'Hide password confirmation',
                      onPressed: () =>
                          setState(() => _hideConfirm = !_hideConfirm),
                      icon: Icon(_hideConfirm
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) {
                      return 'Confirm your new password.';
                    }
                    if (val != _newController.text) {
                      return 'Passwords do not match.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Change password',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
