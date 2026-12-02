enum ConsultationFormat { video, inPerson }

extension ConsultationFormatX on ConsultationFormat {
  String get label =>
      this == ConsultationFormat.video ? 'Video consultation' : 'In-person consultation';

  String get shortLabel =>
      this == ConsultationFormat.video ? 'Video' : 'In-person';
}

enum GroupAccessType { open, approvalRequired }

extension GroupAccessTypeX on GroupAccessType {
  String get label =>
      this == GroupAccessType.open ? 'Open' : 'Approval required';
}

class ExpertProfile {
  final String id;
  final String name;
  final String? imageUrl;
  final String specialisation;
  final String introduction;
  final String about;
  final String experience;
  final List<String> expertise;
  final List<String> languages;
  final List<ConsultationFormat> formats;
  final String? location;
  final List<String> availableTimeSlots;

  const ExpertProfile({
    required this.id,
    required this.name,
    this.imageUrl,
    this.specialisation = '',
    required this.introduction,
    required this.about,
    this.experience = '',
    required this.expertise,
    required this.languages,
    required this.formats,
    this.location,
    this.availableTimeSlots = const [],
  });
}

class AppointmentRecord {
  final String id;
  final ExpertProfile expert;
  final ConsultationFormat format;
  final DateTime date;
  final String timeLabel;
  final String notes;
  final String? locationOrLink;
  final bool isPast;
  final bool isCancelled;

  const AppointmentRecord({
    required this.id,
    required this.expert,
    required this.format,
    required this.date,
    required this.timeLabel,
    this.notes = '',
    this.locationOrLink,
    this.isPast = false,
    this.isCancelled = false,
  });

  AppointmentRecord copyWith({
    ConsultationFormat? format,
    DateTime? date,
    String? timeLabel,
    String? notes,
    bool? isPast,
    bool? isCancelled,
  }) {
    return AppointmentRecord(
      id: id,
      expert: expert,
      format: format ?? this.format,
      date: date ?? this.date,
      timeLabel: timeLabel ?? this.timeLabel,
      notes: notes ?? this.notes,
      locationOrLink: locationOrLink,
      isPast: isPast ?? this.isPast,
      isCancelled: isCancelled ?? this.isCancelled,
    );
  }
}

class AiChatMessage {
  final String id;
  final String text;
  final DateTime timestamp;
  final bool isUser;
  final bool isNotice;

  const AiChatMessage({
    required this.id,
    required this.text,
    required this.timestamp,
    required this.isUser,
    this.isNotice = false,
  });
}

class AiConversation {
  final String id;
  final String title;
  final DateTime updatedAt;
  final List<AiChatMessage> messages;

  const AiConversation({
    required this.id,
    required this.title,
    required this.updatedAt,
    required this.messages,
  });

  AiConversation copyWith({
    String? title,
    DateTime? updatedAt,
    List<AiChatMessage>? messages,
  }) {
    return AiConversation(
      id: id,
      title: title ?? this.title,
      updatedAt: updatedAt ?? this.updatedAt,
      messages: messages ?? this.messages,
    );
  }
}

class LiveChatMessage {
  final String id;
  final String senderName;
  final String text;
  final DateTime timestamp;
  final bool isMe;

  const LiveChatMessage({
    required this.id,
    required this.senderName,
    required this.text,
    required this.timestamp,
    required this.isMe,
  });
}

class GroupMemberInfo {
  final String displayName;
  final bool isOwner;
  final bool isModerator;

  const GroupMemberInfo({
    required this.displayName,
    this.isOwner = false,
    this.isModerator = false,
  });

  GroupMemberInfo copyWith({
    String? displayName,
    bool? isOwner,
    bool? isModerator,
  }) {
    return GroupMemberInfo(
      displayName: displayName ?? this.displayName,
      isOwner: isOwner ?? this.isOwner,
      isModerator: isModerator ?? this.isModerator,
    );
  }
}

class CommunityGroupModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final GroupAccessType accessType;
  final String guidelines;
  final bool isOwner;
  final bool isMember;
  final bool hasPendingRequest;
  final List<GroupMemberInfo> members;
  final List<String> pendingRequests;
  final List<LiveChatMessage> messages;
  final String emblemId;

  const CommunityGroupModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.accessType,
    required this.guidelines,
    this.isOwner = false,
    this.isMember = false,
    this.hasPendingRequest = false,
    this.members = const [],
    this.pendingRequests = const [],
    this.messages = const [],
    this.emblemId = 'groups',
  });

  CommunityGroupModel copyWith({
    String? name,
    String? description,
    String? category,
    GroupAccessType? accessType,
    String? guidelines,
    bool? isOwner,
    bool? isMember,
    bool? hasPendingRequest,
    List<GroupMemberInfo>? members,
    List<String>? pendingRequests,
    List<LiveChatMessage>? messages,
    String? emblemId,
  }) {
    return CommunityGroupModel(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      accessType: accessType ?? this.accessType,
      guidelines: guidelines ?? this.guidelines,
      isOwner: isOwner ?? this.isOwner,
      isMember: isMember ?? this.isMember,
      hasPendingRequest: hasPendingRequest ?? this.hasPendingRequest,
      members: members ?? this.members,
      pendingRequests: pendingRequests ?? this.pendingRequests,
      messages: messages ?? this.messages,
      emblemId: emblemId ?? this.emblemId,
    );
  }
}
