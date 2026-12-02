import 'package:flutter/material.dart';
import 'ai_assistant_screens.dart';
import 'app_support_screens.dart';
import 'expert_consultations_screens.dart';
import 'support_community_chrome.dart';

/// Screen 1 — Support Home landing page integrated into the existing bottom
/// navigation tab with 3 clear destinations:
/// Talk to an Expert, AI Assistant, and App Support.
class SupportScreen extends StatefulWidget {
  final bool showBackButton;

  const SupportScreen({super.key, this.showBackButton = false});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  Widget _destinationRow({
    required IconData icon,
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
            WireframeIconBox(icon: icon),
            const SizedBox(width: 12),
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
                    style: TextStyle(
                      fontSize: 12.5,
                      color: muted,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded, color: muted, size: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final muted = wireframeMutedColor(context);
    final dividerColor = wireframeBorderColor(context);

    return WireframePageScaffold(
      title: 'Support',
      showBack: widget.showBackButton,
      showProfileAction: true,
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 110),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            'Support for every stage of your recovery journey.',
            style: TextStyle(
              fontSize: 14.5,
              color: muted,
              height: 1.45,
            ),
          ),
        ),
        WireframeGroupBox(
          children: [
            _destinationRow(
              icon: Icons.badge_outlined,
              title: 'Talk to an Expert',
              subtitle:
                  'Browse professionals, view profiles, and request a consultation.',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const FindExpertScreen(),
                ),
              ),
            ),
            Divider(height: 1, indent: 66, color: dividerColor),
            _destinationRow(
              icon: Icons.chat_bubble_outline_rounded,
              title: 'AI Assistant',
              subtitle:
                  'Start a new conversation or revisit previous chats.',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AiAssistantIntroScreen(),
                ),
              ),
            ),
            Divider(height: 1, indent: 66, color: dividerColor),
            _destinationRow(
              icon: Icons.help_outline_rounded,
              title: 'App Support',
              subtitle: 'Browse FAQs, contact the team, or report an issue.',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AppSupportLandingScreen(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
