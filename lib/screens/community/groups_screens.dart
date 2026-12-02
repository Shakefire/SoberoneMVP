import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../models/support_community_models.dart';
import '../../providers/support_community_provider.dart';
import '../settings/settings_widgets.dart';
import '../sos/urgent_help_screen.dart';
import '../support/support_community_chrome.dart';
import 'community_safety_sheets.dart';

const List<String> kGroupCategories = [
  'Alcohol recovery',
  'Nicotine recovery',
  'Cannabis recovery',
  'Staying sober',
  'Managing cravings',
  'Starting over',
  'General recovery',
];

const List<({String id, String label, IconData icon})> kGroupEmblems = [
  (id: 'groups', label: 'Circle', icon: Icons.groups_outlined),
  (id: 'shield', label: 'Shield', icon: Icons.shield_outlined),
  (id: 'favorite', label: 'Care', icon: Icons.favorite_border_rounded),
  (id: 'spa', label: 'Calm', icon: Icons.spa_outlined),
];

IconData groupEmblemIcon(String emblemId) {
  for (final item in kGroupEmblems) {
    if (item.id == emblemId) return item.icon;
  }
  return Icons.groups_outlined;
}

class _EmblemPicker extends StatelessWidget {
  final String selectedId;
  final ValueChanged<String> onChanged;

  const _EmblemPicker({
    required this.selectedId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final body = wireframeBodyColor(context);
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Group emblem',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: body,
            fontSize: 12.5,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: kGroupEmblems.map((item) {
            final selected = item.id == selectedId;
            return InkWell(
              onTap: () => onChanged(item.id),
              borderRadius: BorderRadius.circular(99),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: selected
                      ? wireframeTintBg(context)
                      : wireframeSurfaceColor(context),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: selected
                        ? AppColors.accentCyan
                        : wireframeOutlineBorderColor(context),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      item.icon,
                      size: 16,
                      color: selected ? ink : muted,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected ? ink : body,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

/// Screen 24 — Explore Groups directory & empty state.
class ExploreGroupsScreen extends StatefulWidget {
  const ExploreGroupsScreen({super.key});

  @override
  State<ExploreGroupsScreen> createState() => _ExploreGroupsScreenState();
}

class _ExploreGroupsScreenState extends State<ExploreGroupsScreen> {
  final _searchController = TextEditingController();
  String _selectedChip = 'All';

  static const _chips = [
    'All',
    'Alcohol',
    'Cravings',
    'Starting over',
    'Staying sober',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesCategoryChip(CommunityGroupModel g) {
    if (_selectedChip == 'All') return true;
    final c = g.category.toLowerCase();
    final n = g.name.toLowerCase();
    final d = g.description.toLowerCase();
    final key = _selectedChip.toLowerCase();
    return c.contains(key) || n.contains(key) || d.contains(key);
  }

  @override
  Widget build(BuildContext context) {
    final provider =
        maybeWatchSettingsProvider<SupportCommunityProvider>(context);
    final groups = provider?.groups ?? const <CommunityGroupModel>[];
    final query = _searchController.text.trim().toLowerCase();

    final filtered = groups.where((g) {
      final matchesQuery = query.isEmpty ||
          g.name.toLowerCase().contains(query) ||
          g.description.toLowerCase().contains(query) ||
          g.category.toLowerCase().contains(query);
      return matchesQuery && _matchesCategoryChip(g);
    }).toList();

    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);

    return Scaffold(
      backgroundColor: settingsBgColor(context),
      appBar: buildWireframeAppBar(
        context,
        title: 'Groups',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CreateGroupScreen(),
                ),
              ),
              child: const Text(
                'Create',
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
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
              children: [
                WireframeSearchInput(
                  controller: _searchController,
                  hintText: 'Search groups',
                  onChanged: (_) => setState(() {}),
                  onClear: () {
                    _searchController.clear();
                    setState(() {});
                  },
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _chips.map((cat) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: WireframeFilterChip(
                          label: cat,
                          selected: _selectedChip == cat,
                          onTap: () => setState(() => _selectedChip = cat),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                if (filtered.isEmpty)
                  WireframeGroupBox(
                    radius: 16,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 34,
                        ),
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
                                Icons.groups_outlined,
                                size: 24,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              groups.isEmpty
                                  ? 'No groups available yet'
                                  : 'No matching groups found',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              groups.isEmpty
                                  ? 'Create a group or check back when groups are added.'
                                  : 'Try clearing filters or create a group draft.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: muted,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 18),
                            WireframePrimaryButton(
                              label: 'Create a group',
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const CreateGroupScreen(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                else
                  for (var i = 0; i < filtered.length; i++) ...[
                    _GroupCard(group: filtered[i]),
                    if (i < filtered.length - 1) const SizedBox(height: 12),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  final CommunityGroupModel group;

  const _GroupCard({required this.group});

  @override
  Widget build(BuildContext context) {
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);

    final actionLabel = (group.isMember || group.isOwner)
        ? 'Open →'
        : (group.accessType == GroupAccessType.open ? 'Join →' : 'View →');

    return Material(
      color: wireframeSurfaceColor(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: wireframeBorderColor(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => GroupDetailsScreen(group: group),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group.name,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${group.category} · ${group.accessType.label}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accentCyan,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    actionLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                group.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  color: muted,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Screen 25 — Group Details with emblem, purpose, group rules, and Join/Open CTA.
class GroupDetailsScreen extends StatelessWidget {
  final CommunityGroupModel group;

  const GroupDetailsScreen({super.key, required this.group});

  Widget _section(
    BuildContext context, {
    required String label,
    required String content,
  }) {
    final muted = wireframeMutedColor(context);
    final body = wireframeBodyColor(context);

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            content,
            style: TextStyle(
              fontSize: 13.5,
              color: body,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider =
        maybeWatchSettingsProvider<SupportCommunityProvider>(context);
    final current = provider?.groupById(group.id) ?? group;
    final ink = wireframeInkColor(context);

    return WireframePageScaffold(
      title: current.name,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: wireframeTintBg(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.accentCyan),
                ),
                child: Icon(
                  groupEmblemIcon(current.emblemId),
                  size: 26,
                  color: ink,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      current.name,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${current.category} · ${current.accessType.label} group',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accentCyan,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        WireframeGroupBox(
          children: [
            _section(
              context,
              label: 'PURPOSE',
              content: current.description,
            ),
            if (current.guidelines.isNotEmpty) ...[
              const WireframeFullDivider(),
              _section(
                context,
                label: 'GROUP RULES',
                content: current.guidelines,
              ),
            ],
          ],
        ),
        const SizedBox(height: 18),
        if (current.isMember || current.isOwner) ...[
          WireframePrimaryButton(
            label: 'Open conversation',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => GroupConversationScreen(group: current),
              ),
            ),
          ),
          if (current.isOwner) ...[
            const SizedBox(height: 10),
            WireframeOutlineButton(
              label: 'Manage group',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => GroupManagementScreen(group: current),
                ),
              ),
            ),
          ],
        ] else if (current.hasPendingRequest) ...[
          const WireframeOutlineButton(
            label: 'Request awaiting approval',
            onPressed: null,
          ),
        ] else ...[
          WireframePrimaryButton(
            label: current.accessType == GroupAccessType.open
                ? 'Join group'
                : 'Request to join',
            onPressed: () {
              provider?.joinOrRequestGroupDraft(current.id);
              if (current.accessType == GroupAccessType.open) {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => GroupConversationScreen(
                      group: provider?.groupById(current.id) ?? current,
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Join request saved in UI preview. Group membership sync requires a backend service.',
                      ),
                    ),
                  );
              }
            },
          ),
        ],
      ],
    );
  }
}

/// Screen 26 — Group Conversation screen.
class GroupConversationScreen extends StatefulWidget {
  final CommunityGroupModel group;

  const GroupConversationScreen({super.key, required this.group});

  @override
  State<GroupConversationScreen> createState() =>
      _GroupConversationScreenState();
}

class _GroupConversationScreenState extends State<GroupConversationScreen> {
  final _composerController = TextEditingController();
  late List<LiveChatMessage> _messages;
  String? _statusNotice;

  @override
  void initState() {
    super.initState();
    _messages = List<LiveChatMessage>.from(widget.group.messages);
  }

  @override
  void dispose() {
    _composerController.dispose();
    super.dispose();
  }

  void _sendDraft() {
    final text = _composerController.text.trim();
    if (text.isEmpty) return;
    _composerController.clear();
    final provider =
        maybeReadSettingsProvider<SupportCommunityProvider>(context);
    final sender = provider?.communityDisplayName ?? 'You';

    setState(() {
      _messages.add(
        LiveChatMessage(
          id: 'gm_${DateTime.now().microsecondsSinceEpoch}',
          senderName: sender,
          text: text,
          timestamp: DateTime.now(),
          isMe: true,
        ),
      );
      _statusNotice =
          'Draft kept locally. Group message delivery requires a backend messaging service.';
    });
  }

  Future<void> _confirmLeaveGroup() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: settingsSurfaceColor(ctx),
        title: const Text('Leave group?'),
        content: Text('Leave ${widget.group.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Stay'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      maybeReadSettingsProvider<SupportCommunityProvider>(context)
          ?.leaveGroupDraft(widget.group.id);
      Navigator.of(context).pop();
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
        title: widget.group.name,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => GroupMembersScreen(
                  group: widget.group,
                  canManageRoles: widget.group.isOwner,
                ),
              ),
            ),
            child: const Text(
              'Members',
              style: TextStyle(
                color: AppColors.accentCyan,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Group options',
            icon: Icon(Icons.more_vert_rounded, color: ink),
            onSelected: (action) {
              if (action == 'info') {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => GroupDetailsScreen(group: widget.group),
                  ),
                );
              } else if (action == 'manage') {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => GroupManagementScreen(group: widget.group),
                  ),
                );
              } else if (action == 'report') {
                showReportConcernSheet(context, targetLabel: widget.group.name);
              } else if (action == 'urgent') {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const UrgentHelpScreen(),
                  ),
                );
              } else if (action == 'leave') {
                _confirmLeaveGroup();
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'info', child: Text('Group info')),
              if (widget.group.isOwner)
                const PopupMenuItem(
                  value: 'manage',
                  child: Text('Manage group'),
                ),
              const PopupMenuItem(
                value: 'report',
                child: Text('Report concern'),
              ),
              const PopupMenuItem(
                value: 'urgent',
                child: Text('Urgent help'),
              ),
              const PopupMenuItem(value: 'leave', child: Text('Leave group')),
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
                  Text(
                    '${widget.group.category} · Group discussion',
                    style: TextStyle(fontSize: 11.5, color: muted),
                  ),
                  Text(
                    'Info · Report',
                    style: TextStyle(fontSize: 11.5, color: muted),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _messages.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No group messages yet. Real-time group messaging awaits backend connection.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13.5, color: muted),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(14),
                      itemCount: _messages.length,
                      itemBuilder: (ctx, i) {
                        final msg = _messages[i];
                        return Align(
                          alignment: msg.isMe
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(ctx).size.width * 0.85,
                            ),
                            padding: const EdgeInsets.all(12),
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
                                  msg.isMe ? 'You' : msg.senderName,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: msg.isMe
                                        ? Colors.white70
                                        : AppColors.accentCyan,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  msg.text,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: msg.isMe ? Colors.white : body,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('h:mm a').format(msg.timestamp),
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: msg.isMe ? Colors.white70 : muted,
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

/// Screen 27 — Create Group single-card validated form.
class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _guidelinesController = TextEditingController(
    text:
        'Respect every member, protect privacy, and avoid unsafe medical advice.',
  );
  String _category = kGroupCategories.first;
  GroupAccessType _accessType = GroupAccessType.open;
  String _emblemId = kGroupEmblems.first.id;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _guidelinesController.dispose();
    super.dispose();
  }

  void _savePreviewGroup() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final provider =
        maybeReadSettingsProvider<SupportCommunityProvider>(context);
    final created = provider?.createGroupDraft(
      name: _nameController.text,
      description: _descriptionController.text,
      category: _category,
      accessType: _accessType,
      guidelines: _guidelinesController.text,
      emblemId: _emblemId,
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Group saved in local UI preview. Publishing requires a backend service.',
          ),
        ),
      );

    if (created != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => GroupDetailsScreen(group: created),
        ),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = wireframeBodyColor(context);

    return WireframePageScaffold(
      title: 'Create Group',
      children: [
        WireframeGroupBox(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Group name',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: body,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        hintText: 'Morning Accountability',
                      ),
                      validator: (val) => (val == null || val.trim().length < 3)
                          ? 'Enter a group name (at least 3 characters).'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: body,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'What this group focuses on...',
                      ),
                      validator: (val) =>
                          (val == null || val.trim().length < 10)
                              ? 'Add a brief description (at least 10 characters).'
                              : null,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Category',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: body,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      items: kGroupCategories
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Membership',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: body,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: GroupAccessType.values.map((t) {
                        return WireframeFilterChip(
                          label: t.label,
                          selected: _accessType == t,
                          onTap: () => setState(() => _accessType = t),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    _EmblemPicker(
                      selectedId: _emblemId,
                      onChanged: (v) => setState(() => _emblemId = v),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Group rules',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: body,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _guidelinesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Respect privacy and kindness...',
                      ),
                      validator: (val) => (val == null || val.trim().isEmpty)
                          ? 'Please include group rules.'
                          : null,
                    ),
                    const SizedBox(height: 18),
                    WireframePrimaryButton(
                      label: 'Create group',
                      onPressed: _savePreviewGroup,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Screen 28 (edit form target) — Edit group.
class EditGroupScreen extends StatefulWidget {
  final CommunityGroupModel group;

  const EditGroupScreen({super.key, required this.group});

  @override
  State<EditGroupScreen> createState() => _EditGroupScreenState();
}

class _EditGroupScreenState extends State<EditGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _guidelinesController;
  late String _category;
  late GroupAccessType _accessType;
  late String _emblemId;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.group.name);
    _descriptionController =
        TextEditingController(text: widget.group.description);
    _guidelinesController =
        TextEditingController(text: widget.group.guidelines);
    _category = kGroupCategories.contains(widget.group.category)
        ? widget.group.category
        : kGroupCategories.first;
    _accessType = widget.group.accessType;
    _emblemId = widget.group.emblemId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _guidelinesController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    maybeReadSettingsProvider<SupportCommunityProvider>(context)
        ?.updateGroupDraft(
      groupId: widget.group.id,
      name: _nameController.text,
      description: _descriptionController.text,
      category: _category,
      accessType: _accessType,
      guidelines: _guidelinesController.text,
      emblemId: _emblemId,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final body = wireframeBodyColor(context);

    return WireframePageScaffold(
      title: 'Edit Group',
      children: [
        WireframeGroupBox(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Group name',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: body,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _nameController,
                      validator: (v) => (v == null || v.trim().length < 3)
                          ? 'Enter a group name.'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: body,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      validator: (v) => (v == null || v.trim().length < 10)
                          ? 'Enter description.'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Category',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: body,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      items: kGroupCategories
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Membership',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: body,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: GroupAccessType.values.map((t) {
                        return WireframeFilterChip(
                          label: t.label,
                          selected: _accessType == t,
                          onTap: () => setState(() => _accessType = t),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    _EmblemPicker(
                      selectedId: _emblemId,
                      onChanged: (v) => setState(() => _emblemId = v),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Group rules',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: body,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _guidelinesController,
                      maxLines: 3,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter rules.'
                          : null,
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: WireframeOutlineButton(
                            label: 'Cancel',
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: WireframePrimaryButton(
                            label: 'Save',
                            onPressed: _save,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Screen 28 — Manage Group hub separated from chat.
class GroupManagementScreen extends StatelessWidget {
  final CommunityGroupModel group;

  const GroupManagementScreen({super.key, required this.group});

  Widget _manageRow(
    BuildContext context, {
    required String title,
    required String subtitle,
    Color? subtitleColor,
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
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: subtitleColor != null
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: subtitleColor ?? muted,
                    ),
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
    final provider =
        maybeWatchSettingsProvider<SupportCommunityProvider>(context);
    final current = provider?.groupById(group.id) ?? group;
    final pendingCount = current.pendingRequests.length;

    return WireframePageScaffold(
      title: 'Manage Group',
      children: [
        WireframeGroupBox(
          children: [
            _manageRow(
              context,
              title: 'Edit group info & image',
              subtitle: 'Update name, description, and rules',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => EditGroupScreen(group: current),
                ),
              ),
            ),
            const WireframeFullDivider(),
            _manageRow(
              context,
              title: 'Membership settings',
              subtitle: current.accessType.label,
              onTap: () => provider?.toggleGroupAccessTypeDraft(current.id),
            ),
            const WireframeFullDivider(),
            _manageRow(
              context,
              title: 'Membership requests',
              subtitle: pendingCount == 0
                  ? 'No pending requests'
                  : '$pendingCount pending ${pendingCount == 1 ? 'request' : 'requests'}',
              subtitleColor: pendingCount > 0 ? AppColors.accentCyan : null,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MembershipRequestsScreen(group: current),
                ),
              ),
            ),
            const WireframeFullDivider(),
            _manageRow(
              context,
              title: 'Group members & moderators',
              subtitle: 'View members and assign roles',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => GroupMembersScreen(
                    group: current,
                    canManageRoles: true,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        WireframeOutlineButton(
          label: 'Delete group',
          textColor: AppColors.danger,
          onPressed: () async {
            final del = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: settingsSurfaceColor(ctx),
                title: const Text('Delete group?'),
                content: Text('Delete ${current.name} from UI preview?'),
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
                    ),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            );
            if (del == true && context.mounted) {
              provider?.deleteGroupDraft(current.id);
              Navigator.of(context).popUntil((r) => r.isFirst);
            }
          },
        ),
      ],
    );
  }
}

/// Screen 29 — Dedicated Membership Requests screen.
class MembershipRequestsScreen extends StatelessWidget {
  final CommunityGroupModel group;

  const MembershipRequestsScreen({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final provider =
        maybeWatchSettingsProvider<SupportCommunityProvider>(context);
    final current = provider?.groupById(group.id) ?? group;
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);

    return WireframePageScaffold(
      title: 'Membership Requests',
      children: [
        if (current.pendingRequests.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: wireframeTintBg(context),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.how_to_reg_outlined, size: 22, color: ink),
                ),
                const SizedBox(height: 12),
                Text(
                  'No pending membership requests',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
              ],
            ),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'PENDING REQUESTS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: muted,
              ),
            ),
          ),
          for (var i = 0; i < current.pendingRequests.length; i++) ...[
            WireframeGroupBox(
              radius: 16,
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        current.pendingRequests[i],
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Pending approval',
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: WireframeOutlineButton(
                              label: 'Decline',
                              onPressed: () =>
                                  provider?.resolvePendingGroupRequest(
                                current.id,
                                current.pendingRequests[i],
                                approve: false,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: WireframePrimaryButton(
                              label: 'Approve',
                              onPressed: () =>
                                  provider?.resolvePendingGroupRequest(
                                current.id,
                                current.pendingRequests[i],
                                approve: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (i < current.pendingRequests.length - 1)
              const SizedBox(height: 12),
          ],
        ],
      ],
    );
  }
}

/// Screen 30 — Group Members directory separating managers and members.
class GroupMembersScreen extends StatelessWidget {
  final CommunityGroupModel group;
  final bool canManageRoles;

  const GroupMembersScreen({
    super.key,
    required this.group,
    this.canManageRoles = false,
  });

  @override
  Widget build(BuildContext context) {
    final provider =
        maybeWatchSettingsProvider<SupportCommunityProvider>(context);
    final current = provider?.groupById(group.id) ?? group;
    final ink = wireframeInkColor(context);
    final body = wireframeBodyColor(context);
    final muted = wireframeMutedColor(context);

    final managers =
        current.members.where((m) => m.isOwner || m.isModerator).toList();
    final ordinary =
        current.members.where((m) => !m.isOwner && !m.isModerator).toList();

    Widget buildMemberRow(GroupMemberInfo member) {
      final isManager = member.isOwner || member.isModerator;
      final role = member.isOwner
          ? 'Owner'
          : (member.isModerator ? 'Moderator' : null);

      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.displayName,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isManager ? FontWeight.w700 : FontWeight.w600,
                      color: isManager ? ink : body,
                    ),
                  ),
                  if (role != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      role,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accentCyan,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!member.isOwner)
              PopupMenuButton<String>(
                tooltip: 'Member actions',
                icon: Icon(Icons.more_vert_rounded, size: 18, color: ink),
                onSelected: (action) {
                  if (action == 'role') {
                    provider?.toggleGroupModerator(
                      current.id,
                      member.displayName,
                    );
                  } else if (action == 'report') {
                    showReportConcernSheet(
                      context,
                      targetLabel: member.displayName,
                    );
                  } else if (action == 'block') {
                    showBlockMemberDialog(
                      context,
                      memberDisplayName: member.displayName,
                    );
                  }
                },
                itemBuilder: (_) => [
                  if (canManageRoles || current.isOwner)
                    PopupMenuItem(
                      value: 'role',
                      child: Text(
                        member.isModerator
                            ? 'Remove moderator'
                            : 'Appoint moderator',
                      ),
                    ),
                  const PopupMenuItem(value: 'report', child: Text('Report')),
                  const PopupMenuItem(value: 'block', child: Text('Block')),
                ],
              ),
          ],
        ),
      );
    }

    return WireframePageScaffold(
      title: 'Group Members',
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            'MANAGERS',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: muted,
            ),
          ),
        ),
        WireframeGroupBox(
          children: [
            if (managers.isEmpty)
              Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'No group managers listed yet.',
                  style: TextStyle(fontSize: 13.5, color: muted),
                ),
              )
            else
              for (var i = 0; i < managers.length; i++) ...[
                if (i > 0) const WireframeFullDivider(),
                buildMemberRow(managers[i]),
              ],
          ],
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            'MEMBERS',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: muted,
            ),
          ),
        ),
        WireframeGroupBox(
          children: [
            if (ordinary.isEmpty)
              Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'No other members listed yet.',
                  style: TextStyle(fontSize: 13.5, color: muted),
                ),
              )
            else
              for (var i = 0; i < ordinary.length; i++) ...[
                if (i > 0) const WireframeFullDivider(),
                buildMemberRow(ordinary[i]),
              ],
          ],
        ),
      ],
    );
  }
}
