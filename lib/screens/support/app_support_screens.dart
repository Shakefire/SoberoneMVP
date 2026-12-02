import 'package:flutter/material.dart';
import '../settings/help_support_page.dart';
import '../settings/settings_widgets.dart';
import 'support_community_chrome.dart';

/// Screen 13 — App Support Home landing page.
class AppSupportLandingScreen extends StatelessWidget {
  const AppSupportLandingScreen({super.key});

  Widget _supportRow(
    BuildContext context, {
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12.5, color: muted),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: muted, size: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final muted = wireframeMutedColor(context);

    return WireframePageScaffold(
      title: 'App Support',
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Text(
            'Get help with using the SoberOne app.',
            style: TextStyle(fontSize: 14, color: muted, height: 1.4),
          ),
        ),
        WireframeGroupBox(
          children: [
            _supportRow(
              context,
              title: 'Frequently Asked Questions',
              subtitle: 'Browse common answers about SoberOne',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const FaqPage()),
              ),
            ),
            const WireframeFullDivider(),
            _supportRow(
              context,
              title: 'Contact Support',
              subtitle: 'Send a question to our support team',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ContactSupportPage(),
                ),
              ),
            ),
            const WireframeFullDivider(),
            _supportRow(
              context,
              title: 'Report a Problem',
              subtitle: 'Tell us about something not working',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ReportProblemPage(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        WireframeGroupBox(
          children: [
            _supportRow(
              context,
              title: 'Terms of Service',
              subtitle: 'Usage scope and safety terms',
              onTap: () => showSoberOneLegalSheet(
                context,
                title: 'Terms of service',
                body:
                    'SoberOne is a private self-management and recovery-support companion. It is not a substitute for emergency medical care or licensed clinical treatment. If you are in immediate danger, contact local emergency services.',
              ),
            ),
            const WireframeFullDivider(),
            _supportRow(
              context,
              title: 'Privacy Policy',
              subtitle: 'How your recovery entries stay private',
              onTap: () => showSoberOneLegalSheet(
                context,
                title: 'Privacy policy',
                body:
                    'Your recovery entries, daily check-ins, craving logs, and trusted contacts remain private on your device. SoberOne does not sell personal information or share recovery activity with third parties.',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
