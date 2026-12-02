import 'package:flutter/material.dart';
import 'settings_widgets.dart';

/// Page J — About SoberOne.
/// Displays app identity, real build/version from pubspec, and legal notices.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const String appVersionLabel = 'Version 1.0.0 (Build 1)';

  @override
  Widget build(BuildContext context) {
    final ink = settingsPrimaryTextColor(context);
    final muted = settingsMutedTextColor(context);

    return SettingsPageShell(
      title: 'About SoberOne',
      children: [
        const SizedBox(height: 8),
        SettingsGroupContainer(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                children: [
                  Image.asset(
                    'assets/images/icon.png',
                    width: 68,
                    height: 68,
                    fit: BoxFit.contain,
                    semanticLabel: 'SoberOne logo',
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'SoberOne',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    appVersionLabel,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Private, calm recovery support built to stay fast and accessible.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SettingsGroupHeader('LEGAL & LICENCES'),
        SettingsGroupContainer(
          children: [
            SettingsRow(
              icon: Icons.description_outlined,
              title: 'Terms of service',
              onTap: () => showSoberOneLegalSheet(
                context,
                title: 'Terms of service',
                body:
                    'SoberOne is a private self-management and recovery-support companion. It is not a substitute for emergency medical care or licensed clinical treatment. If you are in immediate danger, contact local emergency services.',
              ),
            ),
            const SettingsDivider(),
            SettingsRow(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy policy',
              onTap: () => showSoberOneLegalSheet(
                context,
                title: 'Privacy policy',
                body:
                    'Your recovery entries, daily check-ins, craving logs, and trusted contacts remain private on your device. SoberOne does not sell personal information or share recovery activity with advertisers.',
              ),
            ),
            const SettingsDivider(),
            SettingsRow(
              icon: Icons.article_outlined,
              title: 'Open-source licences',
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'SoberOne',
                applicationVersion: appVersionLabel,
                applicationIcon: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Image.asset(
                    'assets/images/icon.png',
                    width: 48,
                    height: 48,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
