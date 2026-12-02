import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/sobriety_provider.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';
import '../sos/trusted_contacts_screen.dart';
import 'about_page.dart';
import 'account_page.dart';
import 'appearance_sound_page.dart';
import 'help_support_page.dart';
import 'notifications_settings_page.dart';
import 'password_security_page.dart';
import 'privacy_data_page.dart';
import 'recovery_preferences_page.dart';
import 'settings_widgets.dart';

/// Main Settings landing page.
/// Simple, compact, structured into Account summary + 4 groups + Log out.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  String _initialsFor(String name, String? email) {
    final trimmed = name.trim();
    if (trimmed.isNotEmpty) {
      final parts = trimmed.split(RegExp(r'\s+'));
      if (parts.length >= 2 &&
          parts[0].isNotEmpty &&
          parts[1].isNotEmpty) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      }
      return trimmed[0].toUpperCase();
    }
    final mail = email?.trim() ?? '';
    if (mail.isNotEmpty) return mail[0].toUpperCase();
    return 'S';
  }

  Future<void> _confirmLogOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: settingsSurfaceColor(context),
        title: const Text('Log out?'),
        content: const Text(
          'Are you sure you want to log out? Your recovery history will stay saved on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: AppColors.baseWhite,
            ),
            child: const Text('Log out'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final auth = maybeReadSettingsProvider<AuthService>(context);
    await auth?.signOut();
    if (!context.mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sobriety = maybeWatchSettingsProvider<SobrietyProvider>(context);
    final auth = maybeWatchSettingsProvider<AuthService>(context);

    final bg = settingsBgColor(context);
    final ink = settingsPrimaryTextColor(context);
    final muted = settingsMutedTextColor(context);
    final accent = settingsAccentColor(context);

    final rawName = sobriety?.userName.trim() ?? '';
    final displayName = rawName.isNotEmpty ? rawName : 'SoberOne Member';
    final email = auth?.currentUserEmail?.trim();
    final emailLabel = (email != null && email.isNotEmpty)
        ? email
        : 'Signed in on this device';
    final initials = _initialsFor(rawName, email);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: ink),
        title: Text(
          'Settings',
          style: TextStyle(
            color: ink,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
              children: [
                // Compact Account summary row
                SettingsGroupContainer(
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        radius: 22,
                        backgroundColor: accent.withValues(alpha: 0.14),
                        child: Text(
                          initials,
                          style: TextStyle(
                            color: accent,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      title: Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                      subtitle: Text(
                        emailLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: muted,
                        ),
                      ),
                      trailing: Icon(
                        Icons.chevron_right_rounded,
                        color: muted,
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AccountPage(),
                        ),
                      ),
                    ),
                  ],
                ),

                const SettingsGroupHeader('ACCOUNT'),
                SettingsGroupContainer(
                  children: [
                    SettingsRow(
                      icon: Icons.person_outline_rounded,
                      title: 'Account',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AccountPage(),
                        ),
                      ),
                    ),
                    const SettingsDivider(),
                    SettingsRow(
                      icon: Icons.lock_outline_rounded,
                      title: 'Password & security',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const PasswordSecurityPage(),
                        ),
                      ),
                    ),
                  ],
                ),

                const SettingsGroupHeader('RECOVERY'),
                SettingsGroupContainer(
                  children: [
                    SettingsRow(
                      icon: Icons.track_changes_rounded,
                      title: 'Recovery preferences',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const RecoveryPreferencesPage(),
                        ),
                      ),
                    ),
                    const SettingsDivider(),
                    SettingsRow(
                      icon: Icons.people_outline_rounded,
                      title: 'Trusted contacts',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const TrustedContactsScreen(),
                        ),
                      ),
                    ),
                  ],
                ),

                const SettingsGroupHeader('APP SETTINGS'),
                SettingsGroupContainer(
                  children: [
                    SettingsRow(
                      icon: Icons.notifications_none_rounded,
                      title: 'Notifications',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const NotificationsSettingsPage(),
                        ),
                      ),
                    ),
                    const SettingsDivider(),
                    SettingsRow(
                      icon: Icons.shield_outlined,
                      title: 'Privacy & data',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const PrivacyDataPage(),
                        ),
                      ),
                    ),
                    const SettingsDivider(),
                    SettingsRow(
                      icon: Icons.palette_outlined,
                      title: 'Appearance & sound',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AppearanceSoundPage(),
                        ),
                      ),
                    ),
                  ],
                ),

                const SettingsGroupHeader('SUPPORT'),
                SettingsGroupContainer(
                  children: [
                    SettingsRow(
                      icon: Icons.help_outline_rounded,
                      title: 'Help & support',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const HelpSupportPage(),
                        ),
                      ),
                    ),
                    const SettingsDivider(),
                    SettingsRow(
                      icon: Icons.info_outline_rounded,
                      title: 'About SoberOne',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AboutPage(),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                SettingsGroupContainer(
                  children: [
                    SettingsRow(
                      icon: Icons.logout_rounded,
                      title: 'Log out',
                      titleColor: AppColors.danger,
                      iconColor: AppColors.danger,
                      showChevron: false,
                      onTap: () => _confirmLogOut(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
