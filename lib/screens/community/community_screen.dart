import 'package:flutter/material.dart';
import '../support/support_community_chrome.dart';
import 'groups_screens.dart';
import 'live_chat_screens.dart';

/// Screen 17 — Community Home integrated into the existing bottom navigation tab.
/// Two clear destination cards: Live Chat (Open Live Chat) and Groups (Explore Groups).
class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);

    return WireframePageScaffold(
      title: 'Community',
      showBack: false,
      showProfileAction: true,
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 110),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            'Connect privately one-to-one or join supportive recovery groups.',
            style: TextStyle(
              fontSize: 14.5,
              color: muted,
              height: 1.45,
            ),
          ),
        ),
        WireframeGroupBox(
          radius: 16,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const WireframeIconBox(
                        icon: Icons.chat_bubble_outline_rounded,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Live Chat',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Talk privately with another community member by topic or automatic matching using an anonymous display name.',
                              style: TextStyle(
                                fontSize: 13,
                                color: muted,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  WireframePrimaryButton(
                    label: 'Open Live Chat',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const LiveChatIntroScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        WireframeGroupBox(
          radius: 16,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const WireframeIconBox(icon: Icons.groups_outlined),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Groups',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Explore recovery-support groups, join discussions, or create a new group.',
                              style: TextStyle(
                                fontSize: 13,
                                color: muted,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  WireframeOutlineButton(
                    label: 'Explore Groups',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ExploreGroupsScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
