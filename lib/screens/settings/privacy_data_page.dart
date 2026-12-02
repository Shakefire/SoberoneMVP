import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/settings_provider.dart';
import 'settings_widgets.dart';

/// Privacy & data screen (frontend-only).
/// Covers Privacy policy, Data and permissions overview, future Download my
/// data UI, and deliberate Delete my account confirmation UI.
class PrivacyDataPage extends StatelessWidget {
  const PrivacyDataPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsPageShell(
      title: 'Privacy & data',
      children: [
        SettingsGroupContainer(
          children: [
            SettingsRow(
              icon: Icons.policy_outlined,
              title: 'Privacy policy',
              onTap: () => showSoberOneLegalSheet(
                context,
                title: 'Privacy policy',
                body:
                    'Your recovery entries, daily check-ins, craving logs, and trusted contacts stay private on your device. SoberOne does not sell personal information or share recovery activity with third parties.',
              ),
            ),
            const SettingsDivider(),
            SettingsRow(
              icon: Icons.tune_outlined,
              title: 'Data and permissions',
              subtitle: 'Review what SoberOne stores on this device',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DataPermissionsPage(),
                ),
              ),
            ),
            const SettingsDivider(),
            SettingsRow(
              icon: Icons.download_outlined,
              title: 'Download my data',
              subtitle: 'Data export UI preview',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DownloadDataPage(),
                ),
              ),
            ),
            const SettingsDivider(),
            SettingsRow(
              icon: Icons.delete_outline_rounded,
              title: 'Delete my account',
              subtitle: 'Permanently delete your account',
              titleColor: AppColors.danger,
              iconColor: AppColors.danger,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DeleteAccountPage(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Informational screen showing only data & permissions relevant to SoberOne.
class DataPermissionsPage extends StatelessWidget {
  const DataPermissionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = maybeWatchSettingsProvider<SettingsProvider>(context);
    final primary = settingsPrimaryTextColor(context);
    final muted = settingsMutedTextColor(context);
    final accent = settingsAccentColor(context);

    return SettingsPageShell(
      title: 'Data and permissions',
      children: [
        const SettingsGroupHeader('DATA STORED ON THIS DEVICE'),
        SettingsGroupContainer(
          children: [
            ListTile(
              title: Text(
                'Recovery profile & check-ins',
                style: TextStyle(fontWeight: FontWeight.w600, color: primary),
              ),
              subtitle: Text(
                'Your selected substances, start dates, daily check-ins, and SOS grounding sessions.',
                style: TextStyle(fontSize: 13.5, color: muted),
              ),
            ),
            const SettingsDivider(),
            ListTile(
              title: Text(
                'Trusted contacts & preferences',
                style: TextStyle(fontWeight: FontWeight.w600, color: primary),
              ),
              subtitle: Text(
                'Contacts you add manually plus theme, notification, and sound settings.',
                style: TextStyle(fontSize: 13.5, color: muted),
              ),
            ),
          ],
        ),
        const SettingsGroupHeader('DEVICE PERMISSIONS'),
        SettingsGroupContainer(
          children: [
            ListTile(
              title: Text(
                'Contacts, camera, and location',
                style: TextStyle(fontWeight: FontWeight.w600, color: primary),
              ),
              subtitle: Text(
                'Not requested by SoberOne. Contacts are entered manually.',
                style: TextStyle(fontSize: 13.5, color: muted),
              ),
            ),
            if (settings != null) ...[
              const SettingsDivider(),
              SwitchListTile(
                title: Text(
                  'On-device recovery insights',
                  style: TextStyle(fontWeight: FontWeight.w600, color: primary),
                ),
                subtitle: Text(
                  'Use your saved entries locally to show milestone and streak summaries',
                  style: TextStyle(fontSize: 13.5, color: muted),
                ),
                value: settings.analyticsConsentEnabled,
                activeThumbColor: accent,
                onChanged: settings.setAnalyticsConsentEnabled,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Intended UI screen for future backend data export.
class DownloadDataPage extends StatefulWidget {
  const DownloadDataPage({super.key});

  @override
  State<DownloadDataPage> createState() => _DownloadDataPageState();
}

class _DownloadDataPageState extends State<DownloadDataPage> {
  String? _statusMessage;

  @override
  Widget build(BuildContext context) {
    final surface = settingsSurfaceColor(context);
    final primary = settingsPrimaryTextColor(context);
    final muted = settingsMutedTextColor(context);
    final accent = settingsAccentColor(context);

    return SettingsPageShell(
      title: 'Download my data',
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: settingsDividerColor(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Request a copy of your data',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'When backend data export is connected, you will be able to download a copy of your account profile, recovery preferences, check-ins, and trusted contacts.',
                style: TextStyle(fontSize: 14, color: muted, height: 1.45),
              ),
              if (_statusMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _statusMessage!,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: accent,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _statusMessage =
                        'Data export is not available yet because SoberOne does not have a backend service connected.';
                  });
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
                  'Request data export',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Account deletion confirmation UI (frontend-only; performs no server deletion).
class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({super.key});

  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  final _confirmTextController = TextEditingController();
  bool _understoodIrreversible = false;
  String? _noticeMessage;

  @override
  void dispose() {
    _confirmTextController.dispose();
    super.dispose();
  }

  bool get _canConfirm =>
      _understoodIrreversible &&
      _confirmTextController.text.trim().toUpperCase() == 'DELETE';

  void _onRequestDelete() {
    if (!_canConfirm) return;
    setState(() {
      _noticeMessage =
          'No account or data was deleted. Account deletion will apply once backend services are connected.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final primary = settingsPrimaryTextColor(context);
    final muted = settingsMutedTextColor(context);

    return SettingsPageShell(
      title: 'Delete my account',
      children: [
        Material(
          color: settingsSurfaceColor(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: settingsDividerColor(context)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: AppColors.danger),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This action is permanent',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.danger,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Deleting your account permanently removes your account access, recovery preferences, check-ins, and saved contacts once backend deletion runs.',
                style: TextStyle(fontSize: 14, color: primary, height: 1.5),
              ),
              const SizedBox(height: 10),
              Text(
                'This screen previews the deletion confirmation flow. Nothing is deleted because no backend service exists yet.',
                style: TextStyle(fontSize: 13, color: muted, height: 1.4),
              ),
              const SizedBox(height: 14),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _understoodIrreversible,
                onChanged: (v) =>
                    setState(() => _understoodIrreversible = v ?? false),
                title: const Text(
                  'I understand that deleting my account cannot be undone.',
                  style: TextStyle(fontSize: 13.5),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _confirmTextController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Type DELETE to confirm',
                  hintText: 'DELETE',
                ),
              ),
              if (_noticeMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _noticeMessage!,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: settingsAccentColor(context),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _canConfirm ? _onRequestDelete : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.danger,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Delete my account',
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
