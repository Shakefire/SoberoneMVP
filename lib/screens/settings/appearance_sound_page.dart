import 'package:flutter/material.dart';
import '../../providers/settings_provider.dart';
import 'settings_widgets.dart';

/// Appearance & sound screen.
/// Connects ThemeMode directly to SoberOne's existing light/dark AppTheme and
/// persists sound, haptic, and guided exercise audio preferences.
class AppearanceSoundPage extends StatelessWidget {
  const AppearanceSoundPage({super.key});

  String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'Follow device settings';
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = maybeWatchSettingsProvider<SettingsProvider>(context);
    if (settings == null) {
      return const SettingsPageShell(
        title: 'Appearance & sound',
        children: [],
      );
    }

    final primary = settingsPrimaryTextColor(context);
    final accent = settingsAccentColor(context);

    return SettingsPageShell(
      title: 'Appearance & sound',
      children: [
        const SettingsGroupHeader('APPEARANCE'),
        RadioGroup<ThemeMode>(
          groupValue: settings.themeMode,
          onChanged: (val) {
            if (val != null) settings.setThemeMode(val);
          },
          child: SettingsGroupContainer(
            children: [
              for (final mode in const [
                ThemeMode.system,
                ThemeMode.light,
                ThemeMode.dark,
              ]) ...[
                if (mode != ThemeMode.system) const SettingsDivider(),
                RadioListTile<ThemeMode>(
                  value: mode,
                  activeColor: accent,
                  title: Text(
                    _themeLabel(mode),
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: primary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SettingsGroupHeader('SOUND'),
        SettingsGroupContainer(
          children: [
            SwitchListTile(
              title: Text(
                'Sound effects',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),
              value: settings.soundEffectsEnabled,
              activeThumbColor: accent,
              onChanged: settings.setSoundEffectsEnabled,
            ),
            const SettingsDivider(),
            SwitchListTile(
              title: Text(
                'Haptic feedback',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),
              value: settings.hapticFeedbackEnabled,
              activeThumbColor: accent,
              onChanged: settings.setHapticFeedbackEnabled,
            ),
            const SettingsDivider(),
            SwitchListTile(
              title: Text(
                'Guided exercise audio',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),
              value: settings.guidedExerciseAudioEnabled,
              activeThumbColor: accent,
              onChanged: settings.setGuidedExerciseAudioEnabled,
            ),
          ],
        ),
      ],
    );
  }
}
