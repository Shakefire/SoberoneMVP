import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../models/support_community_models.dart';
import '../../providers/support_community_provider.dart';
import '../settings/settings_widgets.dart';
import '../sos/urgent_help_screen.dart';
import '../support/support_community_chrome.dart';
import 'community_safety_sheets.dart';

/// Screen 18 — Live Chat Introduction.
class LiveChatIntroScreen extends StatelessWidget {
  const LiveChatIntroScreen({super.key});

  Widget _methodRow(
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
                      fontSize: 14.5,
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
            Icon(Icons.chevron_right_rounded, color: muted, size: 18),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);

    return WireframePageScaffold(
      title: 'Live Chat',
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
      children: [
        Text(
          'One-to-one peer conversations.',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: ink,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Talk with another community member. Other participants only see your anonymous display name.',
          style: TextStyle(
            fontSize: 14,
            color: muted,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 20),
        WireframeGroupBox(
          children: [
            _methodRow(
              context,
              title: 'Choose a topic',
              subtitle: 'Match around a shared focus area',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const LiveChatTopicScreen(),
                ),
              ),
            ),
            const WireframeFullDivider(),
            _methodRow(
              context,
              title: 'Find someone automatically',
              subtitle: 'Connect with an available member',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const LiveChatIdentityScreen(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        WireframePrimaryButton(
          label: 'Start conversation',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const LiveChatTopicScreen(),
            ),
          ),
        ),
      ],
    );
  }
}

/// Screen 19 — Choose Conversation Topic.
class LiveChatTopicScreen extends StatefulWidget {
  const LiveChatTopicScreen({super.key});

  @override
  State<LiveChatTopicScreen> createState() => _LiveChatTopicScreenState();
}

class _LiveChatTopicScreenState extends State<LiveChatTopicScreen> {
  static const _topics = [
    "I'm having a craving",
    'Staying sober',
    'Starting recovery',
    "I've had a difficult day",
    'Dealing with a setback',
    'Just want someone to talk to',
  ];

  String _selectedTopic = _topics.first;

  @override
  Widget build(BuildContext context) {
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);

    return WireframePageScaffold(
      title: 'Choose Topic',
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Text(
            'Select one topic for your conversation.',
            style: TextStyle(fontSize: 13.5, color: muted),
          ),
        ),
        WireframeGroupBox(
          children: [
            for (var i = 0; i < _topics.length; i++) ...[
              if (i > 0) const WireframeFullDivider(),
              InkWell(
                onTap: () => setState(() => _selectedTopic = _topics[i]),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _topics[i],
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: wireframeSurfaceColor(context),
                          border: Border.all(
                            color: _selectedTopic == _topics[i]
                                ? ink
                                : wireframeOutlineBorderColor(context),
                            width: _selectedTopic == _topics[i] ? 4.5 : 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 18),
        WireframePrimaryButton(
          label: 'Continue',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  LiveChatIdentityScreen(selectedTopic: _selectedTopic),
            ),
          ),
        ),
      ],
    );
  }
}

/// Screen 20 — Anonymous Identity selection.
class LiveChatIdentityScreen extends StatefulWidget {
  final String? selectedTopic;

  const LiveChatIdentityScreen({super.key, this.selectedTopic});

  @override
  State<LiveChatIdentityScreen> createState() => _LiveChatIdentityScreenState();
}

class _LiveChatIdentityScreenState extends State<LiveChatIdentityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customController = TextEditingController();
  bool _useSuggested = true;
  int _seedCounter = 1;
  late String _suggestedName;

  @override
  void initState() {
    super.initState();
    _suggestedName = SupportCommunityProvider.generateAnonymousName(_seedCounter);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final saved = maybeReadSettingsProvider<SupportCommunityProvider>(context)
        ?.communityDisplayName;
    if (saved != null && saved.isNotEmpty && _customController.text.isEmpty) {
      _customController.text = saved;
    }
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  void _refreshSuggestion() {
    setState(() {
      _seedCounter += 1;
      _suggestedName =
          SupportCommunityProvider.generateAnonymousName(_seedCounter);
    });
  }

  String get _activePreviewName => _useSuggested
      ? _suggestedName
      : (_customController.text.trim().isNotEmpty
          ? _customController.text.trim()
          : _suggestedName);

  void _continue() {
    if (!_useSuggested && !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final displayName =
        _useSuggested ? _suggestedName : _customController.text.trim();
    maybeReadSettingsProvider<SupportCommunityProvider>(context)
        ?.setCommunityDisplayName(displayName);

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FindingMatchScreen(
          topic: widget.selectedTopic,
          displayName: displayName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);

    return WireframePageScaffold(
      title: 'Anonymous Identity',
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Text(
            'Choose how other community members see you. Your registered account name is not shown.',
            style: TextStyle(fontSize: 13.5, color: muted, height: 1.45),
          ),
        ),
        WireframeGroupBox(
          children: [
            InkWell(
              onTap: () => setState(() => _useSuggested = true),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Generate name automatically',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: wireframeSurfaceColor(context),
                            border: Border.all(
                              color: _useSuggested
                                  ? ink
                                  : wireframeOutlineBorderColor(context),
                              width: _useSuggested ? 4.5 : 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: wireframeTintBg(context),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.accentCyan),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _suggestedName,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: _refreshSuggestion,
                            child: const Text(
                              'Generate new',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accentCyan,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const WireframeFullDivider(),
            InkWell(
              onTap: () => setState(() => _useSuggested = false),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Choose a display name',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: wireframeSurfaceColor(context),
                            border: Border.all(
                              color: !_useSuggested
                                  ? ink
                                  : wireframeOutlineBorderColor(context),
                              width: !_useSuggested ? 4.5 : 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Form(
                      key: _formKey,
                      child: TextFormField(
                        controller: _customController,
                        onTap: () {
                          if (_useSuggested) {
                            setState(() => _useSuggested = false);
                          }
                        },
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          hintText: 'Enter custom display name...',
                        ),
                        validator: (val) {
                          final trimmed = val?.trim() ?? '';
                          if (trimmed.length < 3) {
                            return 'Display name must be at least 3 characters.';
                          }
                          if (trimmed.contains('@') ||
                              RegExp(r'\d{7,}').hasMatch(trimmed)) {
                            return 'Do not include email addresses or phone numbers.';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: wireframeSurfaceColor(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: wireframeBorderColor(context)),
          ),
          child: RichText(
            text: TextSpan(
              style: TextStyle(fontSize: 12.5, color: muted),
              children: [
                const TextSpan(text: 'Preview visible to members: '),
                TextSpan(
                  text: _activePreviewName,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        WireframePrimaryButton(
          label: 'Continue',
          onPressed: _continue,
        ),
      ],
    );
  }
}

/// Screen 21 — Matching / Waiting state (honest waiting screen without fake timers/counts).
class FindingMatchScreen extends StatelessWidget {
  final String? topic;
  final String displayName;

  const FindingMatchScreen({
    super.key,
    this.topic,
    required this.displayName,
  });

  @override
  Widget build(BuildContext context) {
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return WireframePageScaffold(
      title: 'Live Chat',
      children: [
        const SizedBox(height: 36),
        Center(
          child: Column(
            children: [
              if (!disableAnimations)
                SizedBox(
                  width: 52,
                  height: 52,
                  child: CircularProgressIndicator(
                    strokeWidth: 4,
                    color: AppColors.primaryBlue,
                    backgroundColor: wireframeTintBg(context),
                  ),
                )
              else
                Icon(Icons.hourglass_empty_rounded, size: 46, color: ink),
              const SizedBox(height: 20),
              Text(
                'Looking for someone to talk to...',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              const SizedBox(height: 16),
              WireframeGroupBox(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        if (topic != null) ...[
                          Row(
                            children: [
                              Text(
                                'Topic',
                                style: TextStyle(fontSize: 13, color: muted),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  topic!,
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Your display name',
                                style: TextStyle(fontSize: 13, color: muted),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              displayName,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Live peer matching requires a connected matching service.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        WireframePrimaryButton(
          label: 'Preview conversation screen',
          onPressed: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => LiveChatConversationScreen(
                displayName: displayName,
                topic: topic,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        WireframeOutlineButton(
          label: 'Cancel',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

/// Screen 22 — Live Chat Conversation interface.
class LiveChatConversationScreen extends StatefulWidget {
  final String displayName;
  final String? topic;

  const LiveChatConversationScreen({
    super.key,
    required this.displayName,
    this.topic,
  });

  @override
  State<LiveChatConversationScreen> createState() =>
      _LiveChatConversationScreenState();
}

class _LiveChatConversationScreenState
    extends State<LiveChatConversationScreen> {
  final _composerController = TextEditingController();
  final _scrollController = ScrollController();
  final List<LiveChatMessage> _draftMessages = [];
  String? _statusNotice;

  @override
  void dispose() {
    _composerController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendDraft() {
    final text = _composerController.text.trim();
    if (text.isEmpty) return;
    _composerController.clear();
    setState(() {
      _draftMessages.add(
        LiveChatMessage(
          id: 'lc_${DateTime.now().microsecondsSinceEpoch}',
          senderName: widget.displayName,
          text: text,
          timestamp: DateTime.now(),
          isMe: true,
        ),
      );
      _statusNotice =
          'Message kept locally in preview. Delivery awaits real-time chat connection.';
    });
  }

  Future<void> _confirmEndChat() async {
    final end = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: settingsSurfaceColor(ctx),
        title: const Text('End chat?'),
        content: const Text('Are you sure you want to end this conversation?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep talking'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
            ),
            child: const Text('End chat'),
          ),
        ],
      ),
    );
    if (end == true && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const LiveChatEndedScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = settingsBgColor(context);
    final surface = wireframeSurfaceColor(context);
    final ink = wireframeInkColor(context);
    final body = wireframeBodyColor(context);
    final muted = wireframeMutedColor(context);

    return Scaffold(
      backgroundColor: bg,
      appBar: buildWireframeAppBar(
        context,
        title: 'Community member',
        actions: [
          TextButton(
            onPressed: _confirmEndChat,
            child: const Text(
              'End',
              style: TextStyle(
                color: AppColors.danger,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Conversation options',
            icon: Icon(Icons.more_vert_rounded, color: ink),
            onSelected: (action) {
              if (action == 'report') {
                showReportConcernSheet(context, targetLabel: 'this member');
              } else if (action == 'block') {
                showBlockMemberDialog(
                  context,
                  memberDisplayName: 'this member',
                );
              } else if (action == 'urgent') {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const UrgentHelpScreen(),
                  ),
                );
              } else if (action == 'end') {
                _confirmEndChat();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'report', child: Text('Report')),
              PopupMenuItem(value: 'block', child: Text('Block')),
              PopupMenuItem(value: 'urgent', child: Text('Urgent help')),
              PopupMenuItem(value: 'end', child: Text('End chat')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: surface,
                border: Border.symmetric(
                  horizontal: BorderSide(color: wireframeBorderColor(context)),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      widget.topic != null
                          ? 'Topic: ${widget.topic}'
                          : 'Peer conversation preview',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: muted),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Report / Block in menu',
                    style: TextStyle(fontSize: 11.5, color: muted),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _draftMessages.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No messages yet. Incoming peer messages will appear here once real-time chat is connected.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13.5, color: muted),
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(14),
                      itemCount: _draftMessages.length,
                      itemBuilder: (ctx, idx) {
                        final msg = _draftMessages[idx];
                        return Align(
                          alignment: msg.isMe
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(ctx).size.width * 0.82,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  msg.isMe ? AppColors.primaryBlue : surface,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(msg.isMe ? 16 : 4),
                                topRight: Radius.circular(msg.isMe ? 4 : 16),
                                bottomLeft: const Radius.circular(16),
                                bottomRight: const Radius.circular(16),
                              ),
                              border: msg.isMe
                                  ? null
                                  : Border.all(
                                      color: wireframeBorderColor(context),
                                    ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  msg.text,
                                  style: TextStyle(
                                    color: msg.isMe ? Colors.white : body,
                                    fontSize: 13.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('h:mm a').format(msg.timestamp),
                                  style: TextStyle(
                                    color:
                                        msg.isMe ? Colors.white70 : muted,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            if (_statusNotice != null)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Text(
                  _statusNotice!,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.accentCyan,
                  ),
                ),
              ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: surface,
                border: Border(
                  top: BorderSide(color: wireframeBorderColor(context)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: wireframeOutlineBorderColor(context),
                        ),
                      ),
                      child: TextField(
                        controller: _composerController,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendDraft(),
                        style: TextStyle(fontSize: 13.5, color: body),
                        decoration: InputDecoration(
                          hintText: 'Write a message...',
                          hintStyle: TextStyle(fontSize: 13.5, color: muted),
                          isDense: true,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: AppColors.primaryBlue,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _sendDraft,
                      child: const SizedBox(
                        width: 40,
                        height: 40,
                        child: Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen 23 — Conversation Ended with optional feedback chips.
class LiveChatEndedScreen extends StatefulWidget {
  const LiveChatEndedScreen({super.key});

  @override
  State<LiveChatEndedScreen> createState() => _LiveChatEndedScreenState();
}

class _LiveChatEndedScreenState extends State<LiveChatEndedScreen> {
  String? _selectedFeedback;

  @override
  Widget build(BuildContext context) {
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);

    return WireframePageScaffold(
      title: 'Live Chat',
      children: [
        const SizedBox(height: 40),
        Text(
          'Conversation ended.',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: ink,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Thank you for taking time to connect with another member.',
          style: TextStyle(fontSize: 14, color: muted, height: 1.45),
        ),
        const SizedBox(height: 20),
        WireframeGroupBox(
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How was this conversation? (optional)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['Helpful', 'Neutral', 'Report issue'].map((item) {
                      return WireframeFilterChip(
                        label: item,
                        selected: _selectedFeedback == item,
                        onTap: () {
                          setState(() => _selectedFeedback = item);
                          if (item == 'Report issue') {
                            showReportConcernSheet(
                              context,
                              targetLabel: 'this conversation',
                            );
                          }
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        WireframePrimaryButton(
          label: 'Start another conversation',
          onPressed: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const LiveChatIntroScreen(),
            ),
          ),
        ),
        const SizedBox(height: 10),
        WireframeOutlineButton(
          label: 'Return to Community',
          onPressed: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ],
    );
  }
}
