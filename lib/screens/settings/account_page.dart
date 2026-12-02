import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/sobriety_provider.dart';
import '../../services/auth_service.dart';
import 'settings_widgets.dart';

/// Account screen (frontend-only).
/// Displays profile photo placeholder, full name, and email address from
/// frontend state, with a dedicated Edit profile form that keeps unsupported
/// online account persistence clearly separate.
class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  String _draftEmail = '';

  @override
  Widget build(BuildContext context) {
    final sobriety = maybeWatchSettingsProvider<SobrietyProvider>(context);
    final auth = maybeWatchSettingsProvider<AuthService>(context);

    final nameFromProfile = sobriety?.userName.trim() ?? '';
    final nameFromAuth = auth?.currentUserName?.trim() ?? '';
    final effectiveName =
        nameFromProfile.isNotEmpty ? nameFromProfile : nameFromAuth;
    final authEmail = auth?.currentUserEmail?.trim() ?? '';
    final effectiveEmail =
        _draftEmail.isNotEmpty ? _draftEmail : authEmail;

    return SettingsPageShell(
      title: 'Account',
      children: [
        const SizedBox(height: 8),
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: AppColors.cardSelectedBg,
                child: effectiveName.isNotEmpty
                    ? Text(
                        effectiveName.substring(0, 1).toUpperCase(),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryBlue,
                        ),
                      )
                    : const Icon(
                        Icons.person_outline_rounded,
                        size: 32,
                        color: AppColors.primaryBlue,
                      ),
              ),
              const SizedBox(height: 8),
              Text(
                'Photo selection is not supported yet',
                style: TextStyle(
                  fontSize: 12.5,
                  color: settingsMutedTextColor(context),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SettingsGroupContainer(
          children: [
            SettingsRow(
              icon: Icons.badge_outlined,
              title: 'Full name',
              subtitle: effectiveName.isNotEmpty ? effectiveName : 'Not set',
              showChevron: false,
              onTap: () {},
            ),
            const SettingsDivider(),
            SettingsRow(
              icon: Icons.email_outlined,
              title: 'Email address',
              subtitle: effectiveEmail.isNotEmpty
                  ? effectiveEmail
                  : 'Not signed in with email',
              showChevron: false,
              onTap: () {},
            ),
          ],
        ),
        const SizedBox(height: 18),
        ElevatedButton(
          onPressed: () async {
            final updatedEmail = await Navigator.of(context).push<String>(
              MaterialPageRoute<String>(
                builder: (_) => EditAccountPage(
                  initialName: effectiveName,
                  initialEmail: effectiveEmail,
                ),
              ),
            );
            if (updatedEmail != null && mounted) {
              setState(() => _draftEmail = updatedEmail);
            }
          },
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
            'Edit profile',
            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

/// Edit profile form for supported frontend account fields (Full name & Email).
class EditAccountPage extends StatefulWidget {
  final String initialName;
  final String initialEmail;

  const EditAccountPage({
    super.key,
    required this.initialName,
    required this.initialEmail,
  });

  @override
  State<EditAccountPage> createState() => _EditAccountPageState();
}

class _EditAccountPageState extends State<EditAccountPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  String? _statusNote;

  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();

    final sobriety = maybeReadSettingsProvider<SobrietyProvider>(context);
    sobriety?.updateUserName(name);

    final emailChanged = email != widget.initialEmail;
    if (emailChanged) {
      setState(() {
        _statusNote =
            'Name updated on this device. Email changes will sync once an online account backend is connected.';
      });
    } else {
      Navigator.of(context).pop(email);
    }
  }

  @override
  Widget build(BuildContext context) {
    final surface = settingsSurfaceColor(context);
    final muted = settingsMutedTextColor(context);
    final accent = settingsAccentColor(context);

    return SettingsPageShell(
      title: 'Edit profile',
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
                TextFormField(
                  controller: _nameController,
                  keyboardType: TextInputType.name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    hintText: 'Enter your full name',
                  ),
                  validator: (val) {
                    final trimmed = val?.trim() ?? '';
                    if (trimmed.isEmpty) return 'Please enter your full name.';
                    if (trimmed.length < 2) {
                      return 'Name must be at least 2 characters.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Email address',
                    hintText: 'name@example.com',
                  ),
                  validator: (val) {
                    final trimmed = val?.trim() ?? '';
                    if (trimmed.isEmpty) return null;
                    if (!_emailRegex.hasMatch(trimmed)) {
                      return 'Please enter a valid email address.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  'Profile changes only update local app state for now. Online account sync is not connected yet.',
                  style: TextStyle(fontSize: 12.5, color: muted, height: 1.4),
                ),
                if (_statusNote != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _statusNote!,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: accent,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 48),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Save',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
