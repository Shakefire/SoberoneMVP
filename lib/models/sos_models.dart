enum SosSituation {
  craving,
  overwhelmed,
  alreadyUsed,
  unsafe,
}

extension SosSituationX on SosSituation {
  String get label {
    switch (this) {
      case SosSituation.craving:
        return "I'm having a craving.";
      case SosSituation.overwhelmed:
        return "I'm overwhelmed.";
      case SosSituation.alreadyUsed:
        return "I've already used.";
      case SosSituation.unsafe:
        return "I don't feel safe.";
    }
  }

  String get id {
    switch (this) {
      case SosSituation.craving:
        return 'craving';
      case SosSituation.overwhelmed:
        return 'overwhelmed';
      case SosSituation.alreadyUsed:
        return 'already_used';
      case SosSituation.unsafe:
        return 'unsafe';
    }
  }

  static SosSituation fromId(String? value) {
    for (final item in SosSituation.values) {
      if (item.id == value) return item;
    }
    return SosSituation.craving;
  }
}

enum SosInterventionType {
  slowBreathing,
  surfUrge,
  grounding,
  trustedContact,
}

extension SosInterventionTypeX on SosInterventionType {
  String get id {
    switch (this) {
      case SosInterventionType.slowBreathing:
        return 'slow_breathing';
      case SosInterventionType.surfUrge:
        return 'surf_urge';
      case SosInterventionType.grounding:
        return 'grounding';
      case SosInterventionType.trustedContact:
        return 'trusted_contact';
    }
  }

  String get title {
    switch (this) {
      case SosInterventionType.slowBreathing:
        return 'Slow breathing';
      case SosInterventionType.surfUrge:
        return 'Surf the urge';
      case SosInterventionType.grounding:
        return 'Ground yourself';
      case SosInterventionType.trustedContact:
        return 'Contact someone I trust';
    }
  }

  String get description {
    switch (this) {
      case SosInterventionType.slowBreathing:
        return 'A guided breathing exercise.';
      case SosInterventionType.surfUrge:
        return 'A guided exercise to ride out the craving.';
      case SosInterventionType.grounding:
        return "Reconnect with what's around you.";
      case SosInterventionType.trustedContact:
        return 'Call or message a trusted person.';
    }
  }
}

enum SosInterventionOutcome {
  inProgress,
  completed,
  abandoned,
}

class TrustedContact {
  final String id;
  final String name;
  final String phoneNumber;
  final String relationship;
  final bool supportsMessages;
  final DateTime createdAt;

  const TrustedContact({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.relationship = '',
    this.supportsMessages = true,
    required this.createdAt,
  });

  TrustedContact copyWith({
    String? name,
    String? phoneNumber,
    String? relationship,
    bool? supportsMessages,
  }) {
    return TrustedContact(
      id: id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      relationship: relationship ?? this.relationship,
      supportsMessages: supportsMessages ?? this.supportsMessages,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phoneNumber': phoneNumber,
        'relationship': relationship,
        'supportsMessages': supportsMessages,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TrustedContact.fromJson(Map<String, dynamic> json) {
    return TrustedContact(
      id: json['id'] as String,
      name: json['name'] as String,
      phoneNumber: json['phoneNumber'] as String,
      relationship: json['relationship'] as String? ?? '',
      supportsMessages: json['supportsMessages'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class SosSessionEvent {
  final String id;
  final DateTime startedAt;
  final DateTime? endedAt;
  final SosSituation situation;
  final int? cravingIntensity;
  final String? substance;
  final List<String> selectedInterventions;
  final String? lastOutcome;
  final String? userOutcomeNote;

  const SosSessionEvent({
    required this.id,
    required this.startedAt,
    this.endedAt,
    required this.situation,
    this.cravingIntensity,
    this.substance,
    this.selectedInterventions = const [],
    this.lastOutcome,
    this.userOutcomeNote,
  });

  SosSessionEvent copyWith({
    DateTime? endedAt,
    SosSituation? situation,
    int? cravingIntensity,
    bool clearCravingIntensity = false,
    String? substance,
    List<String>? selectedInterventions,
    String? lastOutcome,
    String? userOutcomeNote,
  }) {
    return SosSessionEvent(
      id: id,
      startedAt: startedAt,
      endedAt: endedAt ?? this.endedAt,
      situation: situation ?? this.situation,
      cravingIntensity: clearCravingIntensity
          ? null
          : (cravingIntensity ?? this.cravingIntensity),
      substance: substance ?? this.substance,
      selectedInterventions:
          selectedInterventions ?? this.selectedInterventions,
      lastOutcome: lastOutcome ?? this.lastOutcome,
      userOutcomeNote: userOutcomeNote ?? this.userOutcomeNote,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'startedAt': startedAt.toIso8601String(),
        'endedAt': endedAt?.toIso8601String(),
        'situation': situation.id,
        'cravingIntensity': cravingIntensity,
        'substance': substance,
        'selectedInterventions': selectedInterventions,
        'lastOutcome': lastOutcome,
        'userOutcomeNote': userOutcomeNote,
      };

  factory SosSessionEvent.fromJson(Map<String, dynamic> json) {
    return SosSessionEvent(
      id: json['id'] as String,
      startedAt: DateTime.parse(json['startedAt'] as String),
      endedAt: json['endedAt'] != null
          ? DateTime.parse(json['endedAt'] as String)
          : null,
      situation: SosSituationX.fromId(json['situation'] as String?),
      cravingIntensity: json['cravingIntensity'] as int?,
      substance: json['substance'] as String?,
      selectedInterventions:
          (json['selectedInterventions'] as List<dynamic>? ?? [])
              .cast<String>(),
      lastOutcome: json['lastOutcome'] as String?,
      userOutcomeNote: json['userOutcomeNote'] as String?,
    );
  }
}

class CountryEmergencyConfig {
  final String country;
  final String primaryNumber;
  final String serviceLabel;
  final String notes;
  final bool isVerified;

  const CountryEmergencyConfig({
    required this.country,
    required this.primaryNumber,
    required this.serviceLabel,
    required this.notes,
    this.isVerified = true,
  });
}

class EmergencyGuidancePathway {
  final String id;
  final String title;
  final String summary;
  final List<String> warningSigns;
  final List<String> immediateSteps;
  final List<String> relevantSubstances;
  final String reviewNote;

  const EmergencyGuidancePathway({
    required this.id,
    required this.title,
    required this.summary,
    required this.warningSigns,
    required this.immediateSteps,
    this.relevantSubstances = const [],
    required this.reviewNote,
  });
}
