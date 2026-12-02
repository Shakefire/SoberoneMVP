import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/milestone.dart';
import '../models/sobriety_profile.dart';

class MilestoneProgressInfo {
  final Milestone? previousMilestone;
  final Milestone? nextMilestone;
  final double progress;
  final String remainingText;

  const MilestoneProgressInfo({
    required this.previousMilestone,
    required this.nextMilestone,
    required this.progress,
    required this.remainingText,
  });
}

class SobrietyProvider extends ChangeNotifier {
  final Map<String, SobrietyProfile> _profiles = {};
  String _activeHabitKey = 'Alcohol';
  Timer? _timer;
  bool _isInitialized = false;
  bool _hasLocalMutation = false;
  bool _isDisposed = false;

  // User profile, localization & reminder preferences
  String _userName = '';
  String _country = '';
  String _currencyCode = 'USD';
  String _currencySymbol = '\$';
  bool _dailyReminderEnabled = true;
  List<Milestone> _milestones = Milestone.defaultMilestones;

  SobrietyProfile get profile => _profiles[_activeHabitKey]!;
  List<SobrietyProfile> get trackers =>
      List.unmodifiable(_profiles.values.toList());
  bool get isInitialized => _isInitialized;
  String get userName => _userName;
  String get country => _country;
  String get currencyCode => _currencyCode;
  String get currencySymbol => _currencySymbol;
  bool get dailyReminderEnabled => _dailyReminderEnabled;
  List<Milestone> get milestones => List.unmodifiable(_milestones);

  SobrietyProvider() {
    // Default initial profile: 14 days ago for immediate preview
    final defaultStartDate = DateTime.now().subtract(
      const Duration(days: 14, hours: 8, minutes: 22, seconds: 15),
    );

    _profiles['Alcohol'] = SobrietyProfile(
      habitName: 'Alcohol',
      quitDate: defaultStartDate,
      dailyCost: 15.0,
      dailyHoursSaved: 2.0,
      reasonWhy: 'Clear mind, revitalized health, deeper presence with family.',
      hasPledgedToday: true,
      lastPledgeDate: DateTime.now(),
    );
    _activeHabitKey = 'Alcohol';

    _startTimer();
    _loadFromPrefs();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_hasLocalMutation) {
        return;
      }

      final savedName = prefs.getString('user_name');
      if (savedName != null) _userName = savedName;

      final savedCountry = prefs.getString('user_country');
      if (savedCountry != null) _country = savedCountry;

      final savedCurrencyCode = prefs.getString('currency_code');
      final savedCurrencySymbol = prefs.getString('currency_symbol');
      if (savedCurrencyCode != null && savedCurrencySymbol != null) {
        _currencyCode = savedCurrencyCode;
        _currencySymbol = savedCurrencySymbol;
      }

      _dailyReminderEnabled = prefs.getBool('daily_reminder_enabled') ?? true;

      final rawProfiles = prefs.getString('sobriety_profiles_v2');
      final activeKey = prefs.getString('active_habit_key');
      if (rawProfiles != null && rawProfiles.isNotEmpty) {
        final decoded = jsonDecode(rawProfiles) as Map<String, dynamic>;
        if (decoded.isNotEmpty) {
          _profiles.clear();
          for (final entry in decoded.entries) {
            _profiles[entry.key] =
                SobrietyProfile.fromJson(entry.value as Map<String, dynamic>);
          }
          if (activeKey != null && _profiles.containsKey(activeKey)) {
            _activeHabitKey = activeKey;
          } else {
            _activeHabitKey = _profiles.keys.first;
          }
          return;
        }
      }

      // Legacy single-profile fallback
      final habit = prefs.getString('habit_name');
      final quitDateMillis = prefs.getInt('quit_date_millis');
      final cost = prefs.getDouble('daily_cost');
      final hours = prefs.getDouble('daily_hours');
      final reason = prefs.getString('reason_why');
      final lastPledgeMillis = prefs.getInt('last_pledge_millis');

      DateTime? lastPledgeDate;
      bool hasPledged = false;
      if (lastPledgeMillis != null) {
        lastPledgeDate = DateTime.fromMillisecondsSinceEpoch(lastPledgeMillis);
        final now = DateTime.now();
        hasPledged = lastPledgeDate.year == now.year &&
            lastPledgeDate.month == now.month &&
            lastPledgeDate.day == now.day;
      }

      if (habit != null && quitDateMillis != null) {
        _profiles.clear();
        _profiles[habit] = SobrietyProfile(
          habitName: habit,
          quitDate: DateTime.fromMillisecondsSinceEpoch(quitDateMillis),
          dailyCost: cost ?? 15.0,
          dailyHoursSaved: hours ?? 2.0,
          reasonWhy: reason ??
              'Clear mind, revitalized health, deeper presence with family.',
          hasPledgedToday: hasPledged,
          lastPledgeDate: lastPledgeDate,
        );
        _activeHabitKey = habit;
      }
    } catch (e) {
      debugPrint('Error loading prefs: $e');
    } finally {
      _isInitialized = true;
      if (!_isDisposed) {
        notifyListeners();
      }
    }
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = profile;
      await prefs.setString('habit_name', current.habitName);
      await prefs.setInt(
          'quit_date_millis', current.quitDate.millisecondsSinceEpoch);
      await prefs.setDouble('daily_cost', current.dailyCost);
      await prefs.setDouble('daily_hours', current.dailyHoursSaved);
      await prefs.setString('reason_why', current.reasonWhy);
      if (current.lastPledgeDate != null) {
        await prefs.setInt('last_pledge_millis',
            current.lastPledgeDate!.millisecondsSinceEpoch);
      }

      await prefs.setString('user_name', _userName);
      await prefs.setString('user_country', _country);
      await prefs.setString('currency_code', _currencyCode);
      await prefs.setString('currency_symbol', _currencySymbol);
      await prefs.setBool('daily_reminder_enabled', _dailyReminderEnabled);
      await prefs.setString('active_habit_key', _activeHabitKey);

      final encodedMap = <String, dynamic>{
        for (final e in _profiles.entries) e.key: e.value.toJson(),
      };
      await prefs.setString('sobriety_profiles_v2', jsonEncode(encodedMap));
    } catch (e) {
      debugPrint('Error saving prefs: $e');
    }
  }

  void updateUserName(String name) {
    _hasLocalMutation = true;
    _userName = name.trim();
    notifyListeners();
    _saveToPrefs();
  }

  void updateCurrency({
    required String code,
    required String symbol,
  }) {
    _hasLocalMutation = true;
    _currencyCode = code;
    _currencySymbol = symbol;
    notifyListeners();
    _saveToPrefs();
  }

  void updateCountry(String country) {
    _hasLocalMutation = true;
    _country = country.trim();
    notifyListeners();
    _saveToPrefs();
  }

  void applyCountryLocale(String country) {
    _country = country.trim();
    switch (country) {
      case 'Nigeria':
        updateCurrency(code: 'NGN', symbol: '₦');
        break;
      case 'United Kingdom':
        updateCurrency(code: 'GBP', symbol: '£');
        break;
      case 'Ghana':
        updateCurrency(code: 'GHS', symbol: '₵');
        break;
      case 'South Africa':
        updateCurrency(code: 'ZAR', symbol: 'R');
        break;
      case 'Kenya':
        updateCurrency(code: 'KES', symbol: 'KSh ');
        break;
      default:
        updateCurrency(code: 'USD', symbol: '\$');
        break;
    }
  }

  String formatSavings(double amount) {
    if (amount >= 1000) {
      final compact = NumberFormat.compact().format(amount).toLowerCase();
      return '$_currencySymbol$compact';
    }
    return '$_currencySymbol${amount.round()}';
  }

  void setDailyReminderEnabled(bool enabled) {
    _hasLocalMutation = true;
    _dailyReminderEnabled = enabled;
    notifyListeners();
    _saveToPrefs();
  }

  void configureMilestones(List<Milestone> customMilestones) {
    if (customMilestones.isEmpty) return;
    _milestones = List<Milestone>.from(customMilestones)
      ..sort((a, b) => a.targetDuration.compareTo(b.targetDuration));
    notifyListeners();
  }

  /// Switches active substance tracker while strictly preserving each
  /// substance's own streak, lapse history, and financial parameters.
  void switchTracker(String habitName) {
    final trimmed = habitName.trim();
    if (trimmed.isEmpty) return;

    _hasLocalMutation = true;
    if (!_profiles.containsKey(trimmed)) {
      _profiles[trimmed] = SobrietyProfile(
        habitName: trimmed,
        quitDate: DateTime.now(),
        dailyCost: 0.0,
        dailyHoursSaved: 1.5,
      );
    }
    _activeHabitKey = trimmed;
    notifyListeners();
    _saveToPrefs();
  }

  void addTracker(
    String habitName, {
    DateTime? quitDate,
    double dailyCost = 0.0,
    double dailyHoursSaved = 1.5,
    List<String> recoveryReasons = const [],
  }) {
    final trimmed = habitName.trim();
    if (trimmed.isEmpty) return;

    _hasLocalMutation = true;
    if (!_profiles.containsKey(trimmed)) {
      _profiles[trimmed] = SobrietyProfile(
        habitName: trimmed,
        quitDate: quitDate ?? DateTime.now(),
        dailyCost: dailyCost,
        dailyHoursSaved: dailyHoursSaved,
        recoveryReasons: recoveryReasons,
      );
    }
    _activeHabitKey = trimmed;
    notifyListeners();
    _saveToPrefs();
  }

  void updateProfile({
    String? habitName,
    DateTime? quitDate,
    double? dailyCost,
    double? dailyHoursSaved,
    String? reasonWhy,
    List<String>? recoveryReasons,
  }) {
    _hasLocalMutation = true;
    final current = profile;
    final nextHabit =
        (habitName != null && habitName.trim().isNotEmpty)
            ? habitName.trim()
            : current.habitName;

    final updated = current.copyWith(
      habitName: nextHabit,
      quitDate: quitDate,
      dailyCost: dailyCost,
      dailyHoursSaved: dailyHoursSaved,
      reasonWhy: reasonWhy,
      recoveryReasons: recoveryReasons,
    );

    if (nextHabit != _activeHabitKey) {
      _profiles.remove(_activeHabitKey);
      _activeHabitKey = nextHabit;
    }
    _profiles[_activeHabitKey] = updated;
    notifyListeners();
    _saveToPrefs();
  }

  void updateRecoveryReasons(List<String> reasons) {
    final cleaned = reasons
        .map((r) => r.trim())
        .where((r) => r.isNotEmpty)
        .toSet()
        .toList();
    updateProfile(recoveryReasons: cleaned);
  }

  /// Applies onboarding selections directly into separate substance trackers.
  void applyOnboardingSetup({
    required Set<String> substances,
    required DateTime startDate,
    required List<String> reasons,
    required String country,
  }) {
    _hasLocalMutation = true;
    applyCountryLocale(country);
    if (substances.isEmpty) {
      updateRecoveryReasons(reasons);
      return;
    }

    final firstHabit = substances.first;
    _profiles.clear();
    for (final substance in substances) {
      _profiles[substance] = SobrietyProfile(
        habitName: substance,
        quitDate: startDate,
        dailyCost: 0.0,
        dailyHoursSaved: 2.0,
        recoveryReasons: List<String>.from(reasons),
      );
    }
    _activeHabitKey = firstHabit;
    notifyListeners();
    _saveToPrefs();
  }

  /// Records a lapse compassionately without erasing total abstinent history,
  /// longest completed streak, or earned milestones.
  void recordLapse({DateTime? lapseTime}) {
    _hasLocalMutation = true;
    final current = profile;
    final now = lapseTime ?? DateTime.now();
    final endedStreakDays = now.isAfter(current.quitDate)
        ? now.difference(current.quitDate).inDays
        : 0;
    final updatedIntervals =
        List<AbstinenceInterval>.from(current.completedIntervals);
    if (now.isAfter(current.quitDate)) {
      updatedIntervals.add(
        AbstinenceInterval(start: current.quitDate, end: now),
      );
    }
    final updatedLongest =
        math.max(current.longestCompletedStreakDays, endedStreakDays);
    final updatedLapses = List<DateTime>.from(current.lapseDates)..add(now);

    _profiles[_activeHabitKey] = current.copyWith(
      quitDate: now,
      hasPledgedToday: false,
      completedIntervals: updatedIntervals,
      longestCompletedStreakDays: updatedLongest,
      lapseDates: updatedLapses,
    );
    notifyListeners();
    _saveToPrefs();
  }

  /// Alias preserving backward compatibility with existing callers; invokes
  /// non-destructive [recordLapse] so history is never wiped.
  void resetStreak() => recordLapse();

  void togglePledgeToday() {
    final now = DateTime.now();
    final current = profile;
    final newPledged = !current.hasPledgedToday;
    _profiles[_activeHabitKey] = current.copyWith(
      hasPledgedToday: newPledged,
      lastPledgeDate: newPledged ? now : null,
    );
    notifyListeners();
    _saveToPrefs();
  }

  Milestone? get nextMilestone {
    final elapsed = profile.elapsedDuration;
    for (final milestone in _milestones) {
      if (!milestone.isUnlocked(elapsed)) {
        return milestone;
      }
    }
    return null;
  }

  MilestoneProgressInfo get milestoneProgressInfo {
    final elapsed = profile.elapsedDuration;
    Milestone? prev;
    Milestone? next;
    for (final milestone in _milestones) {
      if (!milestone.isUnlocked(elapsed)) {
        next = milestone;
        break;
      }
      prev = milestone;
    }

    if (next == null) {
      return MilestoneProgressInfo(
        previousMilestone: prev,
        nextMilestone: null,
        progress: 1.0,
        remainingText: 'All milestones reached',
      );
    }

    final prevTarget = prev?.targetDuration ?? Duration.zero;
    final spanMs = (next.targetDuration - prevTarget).inMilliseconds;
    final progress = spanMs <= 0
        ? 0.0
        : ((elapsed - prevTarget).inMilliseconds / spanMs).clamp(0.0, 1.0);

    final remaining = next.targetDuration - elapsed;
    final shortTarget = _shortMilestoneLabel(next);
    final String remainingText;
    if (remaining.inHours >= 24) {
      final d = (remaining.inSeconds / 86400).ceil();
      remainingText = '$d ${d == 1 ? 'day' : 'days'} to $shortTarget';
    } else {
      final h = math.max(1, (remaining.inSeconds / 3600).ceil());
      remainingText = '$h ${h == 1 ? 'hour' : 'hours'} to $shortTarget';
    }

    return MilestoneProgressInfo(
      previousMilestone: prev,
      nextMilestone: next,
      progress: progress,
      remainingText: remainingText,
    );
  }

  static String _shortMilestoneLabel(Milestone milestone) {
    switch (milestone.id) {
      case '24_hours':
        return '24 hours';
      case '3_days':
        return '3 days';
      case '1_week':
        return '1 week';
      case '2_weeks':
        return '2 weeks';
      case '1_month':
        return '1 month';
      case '60_days':
        return '2 months';
      case '90_days':
        return '90 days';
      case '6_months':
        return '6 months';
      case '1_year':
        return '1 year';
      default:
        return milestone.title;
    }
  }

  // ─────────────────────────────────────────────────────────────
  // Professional Certification & Rewards State
  // ─────────────────────────────────────────────────────────────
  bool _isPledgedForCertification = false;
  String _pledgedMilestone = 'Day 90';
  String? _beforePhotoPath;
  DateTime? _pledgeDate;
  bool _isCertificationReady = false;
  bool _isQuizCompleted = false;
  String? _afterPhotoPath;
  bool _isAssessmentPassed = false;
  final List<RewardApplication> _rewardApplications = [
    const RewardApplication(
      id: 'app_1',
      grantTitle: 'Small Business Capital',
      amount: '₦500,000',
      submissionDate: 'Oct 01, 2026',
      status: 'Under Review',
    ),
  ];

  bool get isPledgedForCertification => _isPledgedForCertification;
  String get pledgedMilestone => _pledgedMilestone;
  String? get beforePhotoPath => _beforePhotoPath;
  DateTime? get pledgeDate => _pledgeDate;
  bool get isCertificationReady =>
      _isCertificationReady ||
      (_isPledgedForCertification && profile.elapsedDays >= 90);
  bool get isQuizCompleted => _isQuizCompleted;
  String? get afterPhotoPath => _afterPhotoPath;
  bool get isAssessmentPassed => _isAssessmentPassed;
  List<RewardApplication> get rewardApplications =>
      List.unmodifiable(_rewardApplications);

  void pledgeCertification({
    required String milestone,
    required String photoPath,
  }) {
    _isPledgedForCertification = true;
    _pledgedMilestone = milestone;
    _beforePhotoPath = photoPath;
    _pledgeDate = DateTime.now();
    _isCertificationReady = true;
    notifyListeners();
    _saveToPrefs();
  }

  void setCertificationReady(bool ready) {
    _isCertificationReady = ready;
    notifyListeners();
  }

  void completeQuiz({required String afterPhotoPath}) {
    _isQuizCompleted = true;
    _afterPhotoPath = afterPhotoPath;
    notifyListeners();
    _saveToPrefs();
  }

  void passAssessment() {
    _isAssessmentPassed = true;
    notifyListeners();
    _saveToPrefs();
  }

  void submitRewardApplication({
    required String grantTitle,
    required String amount,
  }) {
    final now = DateTime.now();
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final dateStr =
        '${months[now.month - 1]} ${now.day.toString().padLeft(2, '0')}, ${now.year}';
    _rewardApplications.insert(
      0,
      RewardApplication(
        id: 'app_${DateTime.now().millisecondsSinceEpoch}',
        grantTitle: grantTitle,
        amount: amount,
        submissionDate: dateStr,
        status: 'Pending',
      ),
    );
    notifyListeners();
  }
}

class RewardApplication {
  final String id;
  final String grantTitle;
  final String amount;
  final String submissionDate;
  final String status; // 'Pending', 'Under Review', 'Approved'

  const RewardApplication({
    required this.id,
    required this.grantTitle,
    required this.amount,
    required this.submissionDate,
    required this.status,
  });
}
