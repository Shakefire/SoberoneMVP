import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../models/support_community_models.dart';
import '../../providers/support_community_provider.dart';
import '../settings/settings_widgets.dart';
import 'support_community_chrome.dart';

/// Screen 10 — AI Assistant Introduction.
class AiAssistantIntroScreen extends StatelessWidget {
  const AiAssistantIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);
    final body = wireframeBodyColor(context);

    return WireframePageScaffold(
      title: 'AI Assistant',
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
      children: [
        Text(
          'A calm space to talk things through.',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: ink,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Talk about cravings, difficult feelings, triggers, or plan ahead at your own pace.',
          style: TextStyle(
            fontSize: 14,
            color: muted,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 18),
        WireframeGroupBox(
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                'AI support offers guided reflection alongside your SoberOne tools. For medical advice or urgent care, reach a qualified professional or SoberOne SOS.',
                style: TextStyle(
                  fontSize: 13,
                  color: body,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        WireframePrimaryButton(
          label: 'Start chatting',
          onPressed: () {
            final provider =
                maybeReadSettingsProvider<SupportCommunityProvider>(context);
            final conv = provider?.startNewAiConversation();
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AiConversationScreen(initialConversation: conv),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        WireframeOutlineButton(
          label: 'Previous conversations',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const AiHistoryScreen()),
          ),
        ),
      ],
    );
  }
}

/// Screen 11 — AI Conversation interface (user right `#0C3C60`, assistant `#FFFFFF`).
class AiConversationScreen extends StatefulWidget {
  final AiConversation? initialConversation;

  const AiConversationScreen({super.key, this.initialConversation});

  @override
  State<AiConversationScreen> createState() => _AiConversationScreenState();
}

class _AiConversationScreenState extends State<AiConversationScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  late List<AiChatMessage> _localMessages;
  String? _conversationId;

  static const _suggestedPrompts = [
    "I'm having a craving.",
    "I'm feeling overwhelmed.",
    'Help me understand my triggers.',
    'Help me plan for tomorrow.',
  ];

  @override
  void initState() {
    super.initState();
    _conversationId = widget.initialConversation?.id;
    _localMessages = List<AiChatMessage>.from(
      widget.initialConversation?.messages ?? const [],
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendPrompt(String rawText) {
    final text = rawText.trim();
    if (text.isEmpty) return;
    _inputController.clear();

    final provider =
        maybeReadSettingsProvider<SupportCommunityProvider>(context);
    if (provider != null) {
      _conversationId ??= provider.startNewAiConversation().id;
      provider.appendAiUserPrompt(_conversationId!, text);
    } else {
      setState(() {
        _localMessages.addAll([
          AiChatMessage(
            id: 'u_${DateTime.now().microsecondsSinceEpoch}',
            text: text,
            timestamp: DateTime.now(),
            isUser: true,
          ),
          AiChatMessage(
            id: 'n_${DateTime.now().microsecondsSinceEpoch}',
            text:
                'AI responses are not available yet because the Personal AI assistant service is not connected.',
            timestamp: DateTime.now(),
            isUser: false,
            isNotice: true,
          ),
        ]);
      });
    }

    Future.delayed(const Duration(milliseconds: 60), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider =
        maybeWatchSettingsProvider<SupportCommunityProvider>(context);
    List<AiChatMessage> messages = _localMessages;
    if (provider != null && _conversationId != null) {
      final match = provider.aiConversations
          .where((c) => c.id == _conversationId)
          .toList();
      if (match.isNotEmpty) {
        messages = match.first.messages;
      }
    }

    final bg = settingsBgColor(context);
    final surface = wireframeSurfaceColor(context);
    final body = wireframeBodyColor(context);
    final muted = wireframeMutedColor(context);

    return Scaffold(
      backgroundColor: bg,
      appBar: buildWireframeAppBar(
        context,
        title: 'AI Assistant',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AiHistoryScreen(),
                ),
              ),
              child: const Text(
                'History',
                style: TextStyle(
                  color: AppColors.accentCyan,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: messages.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(14),
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(context).size.width * 0.82,
                            ),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: surface,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(4),
                                topRight: Radius.circular(16),
                                bottomLeft: Radius.circular(16),
                                bottomRight: Radius.circular(16),
                              ),
                              border: Border.all(
                                color: wireframeBorderColor(context),
                              ),
                            ),
                            child: Text(
                              "Hi. What's on your mind right now?",
                              style: TextStyle(
                                color: body,
                                fontSize: 13.5,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'SUGGESTED TOPICS',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: muted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _suggestedPrompts.map((prompt) {
                            return WireframeFilterChip(
                              label: prompt,
                              selected: false,
                              onTap: () => _sendPrompt(prompt),
                            );
                          }).toList(),
                        ),
                      ],
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(14),
                      itemCount: messages.length,
                      itemBuilder: (ctx, index) {
                        final msg = messages[index];
                        final timeStr =
                            DateFormat('h:mm a').format(msg.timestamp);
                        return Align(
                          alignment: msg.isUser
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(ctx).size.width * 0.82,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 11,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  msg.isUser ? AppColors.primaryBlue : surface,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(msg.isUser ? 16 : 4),
                                topRight: Radius.circular(msg.isUser ? 4 : 16),
                                bottomLeft: const Radius.circular(16),
                                bottomRight: const Radius.circular(16),
                              ),
                              border: msg.isUser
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
                                    color: msg.isUser ? Colors.white : body,
                                    fontSize: 13.5,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  timeStr,
                                  style: TextStyle(
                                    color:
                                        msg.isUser ? Colors.white70 : muted,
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
                        controller: _inputController,
                        textInputAction: TextInputAction.send,
                        onSubmitted: _sendPrompt,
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
                      onTap: () => _sendPrompt(_inputController.text),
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

/// Screen 12 — Conversation History & Delete confirmation dialog.
class AiHistoryScreen extends StatelessWidget {
  const AiHistoryScreen({super.key});

  String _relativeDate(DateTime dt) {
    final now = DateTime.now();
    final diffDays = DateTime(now.year, now.month, now.day)
        .difference(DateTime(dt.year, dt.month, dt.day))
        .inDays;
    if (diffDays <= 0) return 'Today';
    if (diffDays == 1) return 'Yesterday';
    if (diffDays < 7) return '${diffDays}d ago';
    return DateFormat('MMM d').format(dt);
  }

  Future<void> _confirmDelete(
    BuildContext context,
    SupportCommunityProvider provider,
    AiConversation conv,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: settingsSurfaceColor(ctx),
        title: const Text('Delete conversation?'),
        content: const Text(
          'This removes the conversation from your current app session.',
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
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      provider.deleteAiConversation(conv.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider =
        maybeWatchSettingsProvider<SupportCommunityProvider>(context);
    final conversations =
        provider?.aiConversations ?? const <AiConversation>[];
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);

    return WireframePageScaffold(
      title: 'Conversation History',
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: TextButton(
            onPressed: () {
              final created = provider?.startNewAiConversation();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      AiConversationScreen(initialConversation: created),
                ),
              );
            },
            child: const Text(
              'New',
              style: TextStyle(
                color: AppColors.accentCyan,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
      children: [
        if (conversations.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 48, 12, 24),
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: wireframeTintBg(context),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 22,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'No conversations yet',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your previous AI conversations will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: muted),
                ),
                const SizedBox(height: 20),
                WireframePrimaryButton(
                  label: 'Start a conversation',
                  onPressed: () {
                    final created = provider?.startNewAiConversation();
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            AiConversationScreen(initialConversation: created),
                      ),
                    );
                  },
                ),
              ],
            ),
          )
        else
          WireframeGroupBox(
            children: [
              for (var i = 0; i < conversations.length; i++) ...[
                if (i > 0) const WireframeFullDivider(),
                InkWell(
                  onTap: () {
                    provider?.openAiConversation(conversations[i].id);
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => AiConversationScreen(
                          initialConversation: conversations[i],
                        ),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 13, 8, 13),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      conversations[i].title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: ink,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _relativeDate(conversations[i].updatedAt),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: muted,
                                    ),
                                  ),
                                ],
                              ),
                              if (conversations[i].messages.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  conversations[i].messages.last.text,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: muted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Delete conversation',
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 19,
                            color: AppColors.danger,
                          ),
                          onPressed: provider == null
                              ? null
                              : () => _confirmDelete(
                                    context,
                                    provider,
                                    conversations[i],
                                  ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: muted,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
      ],
    );
  }
}
