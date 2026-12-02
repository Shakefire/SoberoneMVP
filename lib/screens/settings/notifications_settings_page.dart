import 'package:flutter/material.dart';
import '../../providers/settings_provider.dart';
import '../../providers/sobriety_provider.dart';
import 'settings_widgets.dart';

/// Notifications screen (frontend preferences only).
/// Covers the 5 notification categories, Quiet hours (start/end time pickers),
/// and Notification previews without claiming OS push delivery.
class NotificationsSettingsPage extends StatelessWidget {
  const NotificationsSettingsPage({super.key});

  String _formatTime(BuildContext context, TimeOfDay time) {
    return MaterialLocalizations.of(context).formatTimeOfDay(time);
  }

  Future<void> _pickQuietTime(
    BuildContext context, {
    required TimeOfDay initial,
    required ValueChanged<TimeOfDay> onPicked,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null) {
      onPicked(picked);
    }
  }

  Future<void> _selectPreviewOption(
    BuildContext context,
    SettingsProvider settings,
  ) async {
    final picked = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: settingsSurfaceColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: RadioGroup<bool>(
          groupValue: settings.hideNotificationPreviews,
          onChanged: (val) {
            if (val != null) Navigator.of(ctx).pop(val);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 18, 20, 8),
                child: Text(
                  'Notification previews',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
              RadioListTile<bool>(
                value: false,
                activeColor: settingsAccentColor(context),
                title: const Text('Show message details'),
              ),
              RadioListTile<bool>(
                value: true,
                activeColor: settingsAccentColor(context),
                title: const Text('Hide sensitive details'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (picked != null) {
      settings.setHideNotificationPreviews(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = maybeWatchSettingsProvider<SettingsProvider>(context);
    final sobriety = maybeWatchSettingsProvider<SobrietyProvider>(context);
    if (settings == null) {
      return const SettingsPageShell(title: 'Notifications', children: []);
    }

    final primary = settingsPrimaryTextColor(context);
    final muted = settingsMutedTextColor(context);
    final accent = settingsAccentColor(context);

    return SettingsPageShell(
      title: 'Notifications',
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            'Preferences saved on this device. Push notifications are not connected yet.',
            style: TextStyle(fontSize: 13.5, color: muted, height: 1.4),
          ),
        ),
        SettingsGroupContainer(
          children: [
            SwitchListTile(
              title: Text(
                'Daily check-in',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),
              value: settings.notifDailyCheckIn,
              activeThumbColor: accent,
              onChanged: (v) =>
                  settings.setNotifDailyCheckIn(v, sobriety: sobriety),
            ),
            const SettingsDivider(),
            SwitchListTile(
              title: Text(
                'Recovery reminders',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),
              value: settings.notifRecoveryReminders,
              activeThumbColor: accent,
              onChanged: settings.setNotifRecoveryReminders,
            ),
            const SettingsDivider(),
            SwitchListTile(
              title: Text(
                'Craving support',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),
              value: settings.notifCravingSupport,
              activeThumbColor: accent,
              onChanged: settings.setNotifCravingSupport,
            ),
            const SettingsDivider(),
            SwitchListTile(
              title: Text(
                'Milestones',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),
              value: settings.notifMilestones,
              activeThumbColor: accent,
              onChanged: settings.setNotifMilestones,
            ),
            const SettingsDivider(),
            SwitchListTile(
              title: Text(
                'App updates and educational content',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),
              value: settings.notifAppUpdates,
              activeThumbColor: accent,
              onChanged: settings.setNotifAppUpdates,
            ),
          ],
        ),
        const SettingsGroupHeader('QUIET HOURS & PREVIEWS'),
        SettingsGroupContainer(
          children: [
            SwitchListTile(
              title: Text(
                'Quiet hours',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),
              value: settings.quietHoursEnabled,
              activeThumbColor: accent,
              onChanged: settings.setQuietHoursEnabled,
            ),
            if (settings.quietHoursEnabled) ...[
              const SettingsDivider(),
              SettingsRow(
                icon: Icons.bedtime_outlined,
                title: 'Start time',
                subtitle: _formatTime(context, settings.quietStartTime),
                onTap: () => _pickQuietTime(
                  context,
                  initial: settings.quietStartTime,
                  onPicked: settings.setQuietStartTime,
                ),
              ),
              const SettingsDivider(),
              SettingsRow(
                icon: Icons.wb_sunny_outlined,
                title: 'End time',
                subtitle: _formatTime(context, settings.quietEndTime),
                onTap: () => _pickQuietTime(
                  context,
                  initial: settings.quietEndTime,
                  onPicked: settings.setQuietEndTime,
                ),
              ),
            ],
            const SettingsDivider(),
            SettingsRow(
              icon: Icons.visibility_off_outlined,
              title: 'Notification previews',
              subtitle: settings.hideNotificationPreviews
                  ? 'Hide sensitive details'
                  : 'Show message details',
              onTap: () => _selectPreviewOption(context, settings),
            ),
          ],
        ),
      ],
    );
  }
}
