import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import '../models/support_community_models.dart';

/// Frontend-only state container for Support & Community flows.
/// By default (`includePreviewSamples: true`), populates the illustrative
/// directory, schedule, history, and group examples from the approved
/// wireframes; use `SupportCommunityProvider.empty()` when testing empty states.
class SupportCommunityProvider extends ChangeNotifier {
  final List<ExpertProfile> _experts;
  final List<AppointmentRecord> _appointments;
  final List<AiConversation> _aiConversations;
  final List<CommunityGroupModel> _groups;
  final bool usesPreviewSamples;

  String? _activeAiConversationId;
  String? _communityDisplayName;

  SupportCommunityProvider({
    bool includePreviewSamples = true,
    List<ExpertProfile>? initialExperts,
    List<AppointmentRecord>? initialAppointments,
    List<AiConversation>? initialAiConversations,
    List<CommunityGroupModel>? initialGroups,
  })  : usesPreviewSamples = includePreviewSamples &&
            initialExperts == null &&
            initialAppointments == null &&
            initialAiConversations == null &&
            initialGroups == null,
        _experts = List<ExpertProfile>.from(
          initialExperts ??
              (includePreviewSamples ? _buildSampleExperts() : const []),
        ),
        _appointments = List<AppointmentRecord>.from(
          initialAppointments ??
              (includePreviewSamples ? _buildSampleAppointments() : const []),
        ),
        _aiConversations = List<AiConversation>.from(
          initialAiConversations ??
              (includePreviewSamples ? _buildSampleAiConversations() : const []),
        ),
        _groups = List<CommunityGroupModel>.from(
          initialGroups ??
              (includePreviewSamples ? _buildSampleGroups() : const []),
        );

  factory SupportCommunityProvider.empty() =>
      SupportCommunityProvider(includePreviewSamples: false);

  static List<ExpertProfile> _buildSampleExperts() {
    const slots = ['10:00 AM', '11:30 AM', '2:00 PM', '4:30 PM'];
    return const [
      ExpertProfile(
        id: 'exp_hb',
        name: 'Dr. Hannah Brooks',
        specialisation: 'Addiction Recovery Specialist',
        introduction:
            'Helps adults build practical coping plans for alcohol cravings and evening triggers.',
        about:
            'Alcohol recovery · Craving management · Trigger planning',
        experience:
            '11 years supporting substance recovery and relapse prevention',
        expertise: ['Recovery', 'Addiction recovery', 'Counselling'],
        languages: ['English'],
        formats: [ConsultationFormat.video, ConsultationFormat.inPerson],
        availableTimeSlots: slots,
      ),
      ExpertProfile(
        id: 'exp_so',
        name: 'Dr. Samuel Osei',
        specialisation: 'Clinical Psychologist',
        introduction:
            'Works with anxiety, trauma patterns, and emotional regulation alongside recovery.',
        about: 'Anxiety · Trauma patterns · Emotional regulation',
        experience:
            '9 years in behavioral health and CBT-informed recovery support',
        expertise: ['Counselling', 'Mental wellbeing'],
        languages: ['English'],
        formats: [ConsultationFormat.video],
        availableTimeSlots: slots,
      ),
      ExpertProfile(
        id: 'exp_cb',
        name: 'Claire Bennett',
        specialisation: 'Mental Health Counsellor',
        introduction:
            'Supports stress management, motivation, and rebuilding daily routines.',
        about: 'Stress management · Motivation · Daily routines',
        experience:
            '7 years in individual and family-centred counselling',
        expertise: ['Counselling', 'Recovery'],
        languages: ['English'],
        formats: [ConsultationFormat.video, ConsultationFormat.inPerson],
        availableTimeSlots: slots,
      ),
      ExpertProfile(
        id: 'exp_dr',
        name: 'Daniel Reyes',
        specialisation: 'Recovery Support Professional',
        introduction:
            'Focused on structured accountability, habit change, and early sobriety transitions.',
        about: 'Accountability · Habit change · Early sobriety',
        experience: '6 years guiding structured recovery planning',
        expertise: ['Recovery', 'Recovery coaching'],
        languages: ['English', 'Spanish'],
        formats: [ConsultationFormat.inPerson],
        availableTimeSlots: slots,
      ),
    ];
  }

  static List<AppointmentRecord> _buildSampleAppointments() {
    final experts = _buildSampleExperts();
    final now = DateTime.now();
    return [
      AppointmentRecord(
        id: 'apt_sample_upcoming',
        expert: experts[0],
        format: ConsultationFormat.video,
        date: now.add(const Duration(days: 8)),
        timeLabel: '10:00 AM',
      ),
      AppointmentRecord(
        id: 'apt_sample_past',
        expert: experts[1],
        format: ConsultationFormat.video,
        date: now.subtract(const Duration(days: 14)),
        timeLabel: '2:00 PM',
        isPast: true,
      ),
    ];
  }

  static List<AiConversation> _buildSampleAiConversations() {
    final now = DateTime.now();
    return [
      AiConversation(
        id: 'ai_sample_1',
        title: 'Evening cravings after work',
        updatedAt: now,
        messages: [
          AiChatMessage(
            id: 'ai_s1_m1',
            text: "Hi. What's on your mind right now?",
            timestamp: now.subtract(const Duration(minutes: 45)),
            isUser: false,
          ),
          AiChatMessage(
            id: 'ai_s1_m2',
            text: "I'm feeling overwhelmed after work and getting urges.",
            timestamp: now.subtract(const Duration(minutes: 44)),
            isUser: true,
          ),
          AiChatMessage(
            id: 'ai_s1_m3',
            text:
                'Would you like to explore what felt hardest today, or walk through a 2-minute plan for tonight?',
            timestamp: now.subtract(const Duration(minutes: 43)),
            isUser: false,
            isNotice: true,
          ),
        ],
      ),
      AiConversation(
        id: 'ai_sample_2',
        title: 'Planning for weekend social event',
        updatedAt: now.subtract(const Duration(days: 3)),
        messages: [
          AiChatMessage(
            id: 'ai_s2_m1',
            text: 'Having a clear exit option helped last time...',
            timestamp: now.subtract(const Duration(days: 3)),
            isUser: false,
            isNotice: true,
          ),
        ],
      ),
    ];
  }

  static List<CommunityGroupModel> _buildSampleGroups() {
    final now = DateTime.now();
    return [
      CommunityGroupModel(
        id: 'grp_evening_circle',
        name: 'Evening Check-In Circle',
        description: 'Supportive evening check-ins when urges feel strongest.',
        category: 'Alcohol recovery',
        accessType: GroupAccessType.open,
        guidelines:
            'Respect every member.\nProtect privacy.\nNo unsafe medical advice.',
        emblemId: 'groups',
        members: const [
          GroupMemberInfo(displayName: 'QuietHarbor412', isOwner: true),
          GroupMemberInfo(displayName: 'SteadyRiver72', isModerator: true),
          GroupMemberInfo(displayName: 'ClearBreeze51'),
          GroupMemberInfo(displayName: 'HopefulDawn104'),
        ],
        pendingRequests: const ['GentleMeadow19', 'ClearPath840'],
        messages: [
          LiveChatMessage(
            id: 'gm_1',
            senderName: 'QuietHarbor412',
            text:
                'Taking evenings one hour at a time has helped me reset after work.',
            timestamp: now.subtract(const Duration(minutes: 12)),
            isMe: false,
          ),
        ],
      ),
      const CommunityGroupModel(
        id: 'grp_first_30_days',
        name: 'First 30 Days Focus',
        description:
            'Daily structure and encouragement for early recovery.',
        category: 'Starting over',
        accessType: GroupAccessType.approvalRequired,
        guidelines:
            'Respect confidentiality.\nKeep feedback supportive.\nAvoid medical guidance.',
        emblemId: 'shield',
        members: [
          GroupMemberInfo(displayName: 'SteadyRiver72', isOwner: true),
          GroupMemberInfo(displayName: 'CalmPine209'),
        ],
        pendingRequests: ['GentleMeadow19', 'ClearPath840'],
      ),
    ];
  }

  List<ExpertProfile> get experts => List.unmodifiable(_experts);
  List<AppointmentRecord> get appointments => List.unmodifiable(_appointments);
  List<AiConversation> get aiConversations =>
      List.unmodifiable(_aiConversations);
  List<CommunityGroupModel> get groups => List.unmodifiable(_groups);
  String? get communityDisplayName => _communityDisplayName;

  AiConversation? get activeAiConversation {
    if (_activeAiConversationId == null) return null;
    for (final c in _aiConversations) {
      if (c.id == _activeAiConversationId) return c;
    }
    return null;
  }

  /// Generates a neutral anonymous community display name unrelated to
  /// registered account details.
  static String generateAnonymousName([int? seed]) {
    const adjectives = [
      'Calm',
      'Quiet',
      'Gentle',
      'Steady',
      'Kind',
      'Hopeful',
      'Clear',
      'Patient',
    ];
    const nouns = [
      'River',
      'Pine',
      'Harbor',
      'Meadow',
      'Breeze',
      'Horizon',
      'Path',
      'Dawn',
    ];
    final rng = seed != null ? math.Random(seed) : math.Random();
    final adj = adjectives[rng.nextInt(adjectives.length)];
    final noun = nouns[rng.nextInt(nouns.length)];
    final number = 100 + rng.nextInt(900);
    return '$adj$noun$number';
  }

  void setCommunityDisplayName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _communityDisplayName = trimmed;
    notifyListeners();
  }

  // ── Personal AI frontend draft state ──
  AiConversation startNewAiConversation() {
    final conv = AiConversation(
      id: 'ai_${DateTime.now().microsecondsSinceEpoch}',
      title: 'New conversation',
      updatedAt: DateTime.now(),
      messages: const [],
    );
    _aiConversations.insert(0, conv);
    _activeAiConversationId = conv.id;
    notifyListeners();
    return conv;
  }

  void openAiConversation(String id) {
    _activeAiConversationId = id;
    notifyListeners();
  }

  void appendAiUserPrompt(String conversationId, String promptText) {
    final idx = _aiConversations.indexWhere((c) => c.id == conversationId);
    if (idx == -1) return;
    final clean = promptText.trim();
    if (clean.isEmpty) return;

    final conv = _aiConversations[idx];
    final updatedTitle = conv.messages.isEmpty
        ? (clean.length > 40 ? '${clean.substring(0, 40)}...' : clean)
        : conv.title;
    final nextMessages = [
      ...conv.messages,
      AiChatMessage(
        id: 'm_${DateTime.now().microsecondsSinceEpoch}_u',
        text: clean,
        timestamp: DateTime.now(),
        isUser: true,
      ),
      AiChatMessage(
        id: 'm_${DateTime.now().microsecondsSinceEpoch}_n',
        text:
            'AI responses are not available yet because the Personal AI assistant service is not connected.',
        timestamp: DateTime.now(),
        isUser: false,
        isNotice: true,
      ),
    ];

    _aiConversations[idx] = conv.copyWith(
      title: updatedTitle,
      updatedAt: DateTime.now(),
      messages: nextMessages,
    );
    notifyListeners();
  }

  void deleteAiConversation(String conversationId) {
    _aiConversations.removeWhere((c) => c.id == conversationId);
    if (_activeAiConversationId == conversationId) {
      _activeAiConversationId = null;
    }
    notifyListeners();
  }

  // ── Appointments frontend draft state ──
  AppointmentRecord addAppointmentRequestDraft({
    required ExpertProfile expert,
    required ConsultationFormat format,
    required DateTime date,
    required String timeLabel,
    String notes = '',
  }) {
    final created = AppointmentRecord(
      id: 'apt_${DateTime.now().microsecondsSinceEpoch}',
      expert: expert,
      format: format,
      date: date,
      timeLabel: timeLabel,
      notes: notes.trim(),
    );
    _appointments.insert(0, created);
    notifyListeners();
    return created;
  }

  void cancelAppointmentDraft(String appointmentId) {
    final idx = _appointments.indexWhere((a) => a.id == appointmentId);
    if (idx == -1) return;
    _appointments[idx] = _appointments[idx].copyWith(isCancelled: true);
    notifyListeners();
  }

  void rescheduleAppointmentDraft(
    String appointmentId, {
    required DateTime date,
    required String timeLabel,
  }) {
    final idx = _appointments.indexWhere((a) => a.id == appointmentId);
    if (idx == -1) return;
    _appointments[idx] = _appointments[idx].copyWith(
      date: date,
      timeLabel: timeLabel,
    );
    notifyListeners();
  }

  AppointmentRecord? appointmentById(String id) {
    for (final a in _appointments) {
      if (a.id == id) return a;
    }
    return null;
  }

  // ── Groups frontend draft state ──
  CommunityGroupModel createGroupDraft({
    required String name,
    required String description,
    required String category,
    required GroupAccessType accessType,
    required String guidelines,
    String emblemId = 'groups',
  }) {
    final creatorName = _communityDisplayName ?? 'You (Creator)';
    final created = CommunityGroupModel(
      id: 'grp_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      description: description.trim(),
      category: category,
      accessType: accessType,
      guidelines: guidelines.trim(),
      emblemId: emblemId,
      isOwner: true,
      isMember: true,
      members: [
        GroupMemberInfo(
          displayName: creatorName,
          isOwner: true,
        ),
        const GroupMemberInfo(
          displayName: 'SteadyRiver72',
          isModerator: true,
        ),
        const GroupMemberInfo(displayName: 'ClearBreeze51'),
      ],
      pendingRequests: const ['GentleMeadow19', 'ClearPath840'],
    );
    _groups.insert(0, created);
    notifyListeners();
    return created;
  }

  void joinOrRequestGroupDraft(String groupId) {
    final idx = _groups.indexWhere((g) => g.id == groupId);
    if (idx == -1) return;
    final group = _groups[idx];
    if (group.accessType == GroupAccessType.open) {
      final me = _communityDisplayName ?? 'You';
      final hasMe = group.members.any((m) => m.displayName == me);
      _groups[idx] = group.copyWith(
        isMember: true,
        hasPendingRequest: false,
        members: hasMe
            ? group.members
            : [...group.members, GroupMemberInfo(displayName: me)],
      );
    } else {
      _groups[idx] = group.copyWith(hasPendingRequest: true);
    }
    notifyListeners();
  }

  void toggleGroupAccessTypeDraft(String groupId) {
    final idx = _groups.indexWhere((g) => g.id == groupId);
    if (idx == -1) return;
    final current = _groups[idx];
    _groups[idx] = current.copyWith(
      accessType: current.accessType == GroupAccessType.open
          ? GroupAccessType.approvalRequired
          : GroupAccessType.open,
    );
    notifyListeners();
  }

  void updateGroupDraft({
    required String groupId,
    required String name,
    required String description,
    required String category,
    required GroupAccessType accessType,
    required String guidelines,
    String? emblemId,
  }) {
    final idx = _groups.indexWhere((g) => g.id == groupId);
    if (idx == -1) return;
    _groups[idx] = _groups[idx].copyWith(
      name: name.trim(),
      description: description.trim(),
      category: category,
      accessType: accessType,
      guidelines: guidelines.trim(),
      emblemId: emblemId,
    );
    notifyListeners();
  }

  void toggleGroupModerator(String groupId, String memberDisplayName) {
    final idx = _groups.indexWhere((g) => g.id == groupId);
    if (idx == -1) return;
    final group = _groups[idx];
    final nextMembers = group.members.map((m) {
      if (m.displayName == memberDisplayName && !m.isOwner) {
        return m.copyWith(isModerator: !m.isModerator);
      }
      return m;
    }).toList();
    _groups[idx] = group.copyWith(members: nextMembers);
    notifyListeners();
  }

  void resolvePendingGroupRequest(
    String groupId,
    String applicantName, {
    required bool approve,
  }) {
    final idx = _groups.indexWhere((g) => g.id == groupId);
    if (idx == -1) return;
    final group = _groups[idx];
    final nextPending =
        group.pendingRequests.where((r) => r != applicantName).toList();
    final nextMembers = approve
        ? [...group.members, GroupMemberInfo(displayName: applicantName)]
        : group.members;
    _groups[idx] = group.copyWith(
      pendingRequests: nextPending,
      members: nextMembers,
    );
    notifyListeners();
  }

  void leaveGroupDraft(String groupId) {
    final idx = _groups.indexWhere((g) => g.id == groupId);
    if (idx == -1) return;
    _groups[idx] = _groups[idx].copyWith(
      isMember: false,
      hasPendingRequest: false,
    );
    notifyListeners();
  }

  void deleteGroupDraft(String groupId) {
    _groups.removeWhere((g) => g.id == groupId);
    notifyListeners();
  }

  CommunityGroupModel? groupById(String id) {
    for (final g in _groups) {
      if (g.id == id) return g;
    }
    return null;
  }
}
