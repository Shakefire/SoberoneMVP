import 'dart:math' as math;

class AbstinenceInterval {
  final DateTime start;
  final DateTime end;

  const AbstinenceInterval({
    required this.start,
    required this.end,
  });

  Map<String, dynamic> toJson() => {
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
      };

  factory AbstinenceInterval.fromJson(Map<String, dynamic> json) {
    return AbstinenceInterval(
      start: DateTime.parse(json['start'] as String),
      end: DateTime.parse(json['end'] as String),
    );
  }
}

class SobrietyProfile {
  final String habitName;
  final DateTime quitDate;
  final double dailyCost;
  final double dailyHoursSaved;
  final String reasonWhy;
  final List<String> recoveryReasons;
  final bool hasPledgedToday;
  final DateTime? lastPledgeDate;
  final List<AbstinenceInterval> completedIntervals;
  final int longestCompletedStreakDays;
  final List<DateTime> lapseDates;

  SobrietyProfile({
    required this.habitName,
    required this.quitDate,
    this.dailyCost = 0.0,
    this.dailyHoursSaved = 2.0,
    this.reasonWhy =
        'To regain focus, improve health, and show up for the people I love.',
    this.recoveryReasons = const [],
    this.hasPledgedToday = false,
    this.lastPledgeDate,
    this.completedIntervals = const [],
    this.longestCompletedStreakDays = 0,
    this.lapseDates = const [],
  });

  bool get hasSpendingBaseline => dailyCost > 0;

  Duration get elapsedDuration {
    final diff = DateTime.now().difference(quitDate);
    return diff.isNegative ? Duration.zero : diff;
  }

  List<String> get substances => [habitName];

  int get elapsedDays => elapsedDuration.inDays;

  int get currentStreakDays => elapsedDays;

  /// Friendly streak day count for display: starts at Day 1 instead of 0.
  int get displayStreakDays => math.max(1, currentStreakDays);

  /// Friendly total abstinent day count for display: starts at 1 on Day 1.
  int get displayTotalDays => math.max(1, totalAbstinentDays);

  /// Friendly longest streak count for display: starts at 1 on Day 1.
  int get displayLongestStreakDays => math.max(1, longestStreakDays);

  /// Cumulative days abstinent across all recorded recovery periods for this
  /// substance, merging overlapping intervals so dates are never double-counted.
  int get totalAbstinentDays {
    final now = DateTime.now();
    final allIntervals = <AbstinenceInterval>[
      ...completedIntervals,
      if (!quitDate.isAfter(now)) AbstinenceInterval(start: quitDate, end: now),
    ];
    return calculateUniqueAbstinentDays(allIntervals);
  }

  /// Longest completed or currently active abstinence streak in days.
  int get longestStreakDays {
    int maxCompleted = longestCompletedStreakDays;
    for (final interval in completedIntervals) {
      final d = interval.end.difference(interval.start).inDays;
      if (d > maxCompleted) maxCompleted = d;
    }
    return math.max(maxCompleted, currentStreakDays);
  }

  /// Savings calculated using total abstinent time and configured baseline spend.
  double get totalMoneySaved {
    if (!hasSpendingBaseline) return 0.0;
    final daysFraction = elapsedDuration.inSeconds / 86400.0;
    return (daysFraction * dailyCost).clamp(0.0, double.infinity);
  }

  double get totalHoursSaved {
    final daysFraction = elapsedDuration.inSeconds / 86400.0;
    return (daysFraction * dailyHoursSaved).clamp(0.0, double.infinity);
  }

  /// Formats the active substance cleanly for `"days <substance>-free"` labels.
  String get substanceFreeLabel {
    final trimmed = habitName.trim();
    if (trimmed.isEmpty) return 'days sober';
    final lower = trimmed.toLowerCase();
    if (lower.contains('smoking') || lower.contains('nicotine')) {
      return 'days nicotine-free';
    }
    if (lower.contains('alcohol')) return 'days alcohol-free';
    if (lower.contains('cannabis')) return 'days cannabis-free';
    if (lower.contains('opioid')) return 'days opioid-free';
    if (lower.contains('gambling')) return 'days gamble-free';
    if (lower.contains('sugar')) return 'days sugar-free';
    if (lower.contains('social media')) return 'days screen-free';
    return 'days $lower-free';
  }

  /// Singular/plural label matching [displayStreakDays] (`day ...` vs `days ...`).
  String get displaySubstanceFreeLabel {
    if (displayStreakDays == 1) {
      return substanceFreeLabel.replaceFirst('days ', 'day ');
    }
    return substanceFreeLabel;
  }

  /// Computes unique whole days across potentially overlapping intervals by
  /// sorting and merging intervals on calendar-day boundaries.
  static int calculateUniqueAbstinentDays(List<AbstinenceInterval> intervals) {
    if (intervals.isEmpty) return 0;

    final normalized = <AbstinenceInterval>[];
    for (final item in intervals) {
      if (item.end.isAfter(item.start)) {
        normalized.add(item);
      }
    }
    if (normalized.isEmpty) return 0;

    normalized.sort((a, b) => a.start.compareTo(b.start));

    final merged = <AbstinenceInterval>[normalized.first];
    for (var i = 1; i < normalized.length; i++) {
      final current = normalized[i];
      final last = merged.last;
      if (!current.start.isAfter(last.end)) {
        final extendedEnd =
            current.end.isAfter(last.end) ? current.end : last.end;
        merged[merged.length - 1] =
            AbstinenceInterval(start: last.start, end: extendedEnd);
      } else {
        merged.add(current);
      }
    }

    var totalSeconds = 0;
    for (final span in merged) {
      totalSeconds += span.end.difference(span.start).inSeconds;
    }
    return totalSeconds ~/ 86400;
  }

  SobrietyProfile copyWith({
    String? habitName,
    DateTime? quitDate,
    double? dailyCost,
    double? dailyHoursSaved,
    String? reasonWhy,
    List<String>? recoveryReasons,
    bool? hasPledgedToday,
    DateTime? lastPledgeDate,
    List<AbstinenceInterval>? completedIntervals,
    int? longestCompletedStreakDays,
    List<DateTime>? lapseDates,
  }) {
    return SobrietyProfile(
      habitName: habitName ?? this.habitName,
      quitDate: quitDate ?? this.quitDate,
      dailyCost: dailyCost ?? this.dailyCost,
      dailyHoursSaved: dailyHoursSaved ?? this.dailyHoursSaved,
      reasonWhy: reasonWhy ?? this.reasonWhy,
      recoveryReasons: recoveryReasons ?? this.recoveryReasons,
      hasPledgedToday: hasPledgedToday ?? this.hasPledgedToday,
      lastPledgeDate: lastPledgeDate ?? this.lastPledgeDate,
      completedIntervals: completedIntervals ?? this.completedIntervals,
      longestCompletedStreakDays:
          longestCompletedStreakDays ?? this.longestCompletedStreakDays,
      lapseDates: lapseDates ?? this.lapseDates,
    );
  }

  Map<String, dynamic> toJson() => {
        'habitName': habitName,
        'quitDate': quitDate.toIso8601String(),
        'dailyCost': dailyCost,
        'dailyHoursSaved': dailyHoursSaved,
        'reasonWhy': reasonWhy,
        'recoveryReasons': recoveryReasons,
        'hasPledgedToday': hasPledgedToday,
        'lastPledgeDate': lastPledgeDate?.toIso8601String(),
        'completedIntervals':
            completedIntervals.map((e) => e.toJson()).toList(),
        'longestCompletedStreakDays': longestCompletedStreakDays,
        'lapseDates': lapseDates.map((e) => e.toIso8601String()).toList(),
      };

  factory SobrietyProfile.fromJson(Map<String, dynamic> json) {
    final lastPledgeStr = json['lastPledgeDate'] as String?;
    final lastPledge =
        lastPledgeStr != null ? DateTime.tryParse(lastPledgeStr) : null;
    final now = DateTime.now();
    final pledgedToday = lastPledge != null &&
        lastPledge.year == now.year &&
        lastPledge.month == now.month &&
        lastPledge.day == now.day;

    return SobrietyProfile(
      habitName: (json['habitName'] as String?) ?? 'Alcohol',
      quitDate: DateTime.parse(json['quitDate'] as String),
      dailyCost: (json['dailyCost'] as num?)?.toDouble() ?? 0.0,
      dailyHoursSaved: (json['dailyHoursSaved'] as num?)?.toDouble() ?? 2.0,
      reasonWhy: (json['reasonWhy'] as String?) ??
          'To regain focus, improve health, and show up for the people I love.',
      recoveryReasons:
          List<String>.from(json['recoveryReasons'] as List? ?? const []),
      hasPledgedToday: pledgedToday,
      lastPledgeDate: lastPledge,
      completedIntervals: (json['completedIntervals'] as List? ?? const [])
          .map((e) => AbstinenceInterval.fromJson(e as Map<String, dynamic>))
          .toList(),
      longestCompletedStreakDays:
          (json['longestCompletedStreakDays'] as num?)?.toInt() ?? 0,
      lapseDates: (json['lapseDates'] as List? ?? const [])
          .map((e) => DateTime.parse(e as String))
          .toList(),
    );
  }
}
