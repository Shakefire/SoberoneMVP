import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/sobriety_provider.dart';

enum RecoveryGoalMode { quit, reduce }

extension RecoveryGoalModeX on RecoveryGoalMode {
  String get id => this == RecoveryGoalMode.quit ? 'quit' : 'reduce';
  String get label => this == RecoveryGoalMode.quit ? 'Quit' : 'Reduce';

  static RecoveryGoalMode fromId(String? value) {
    return value == 'reduce'
        ? RecoveryGoalMode.reduce
        : RecoveryGoalMode.quit;
  }
}

/// Persistent local Settings state covering recovery preferences, granular
/// notification categories, quiet hours, preview privacy, appearance, and sound.
class SettingsProvider extends ChangeNotifier {
  static const String _goalKey = 'settings_recovery_goal';
  static const String _notifDailyCheckInKey = 'settings_notif_daily_checkin';
  static const String _notifRecoveryRemindersKey =
      'settings_notif_recovery_reminders';
  static const String _notifCravingSupportKey =
      'settings_notif_craving_support';
  static const String _notifMilestonesKey = 'settings_notif_milestones';
  static const String _notifUpdatesKey = 'settings_notif_updates';
  static const String _quietEnabledKey = 'settings_quiet_hours_enabled';
  static const String _quietStartHourKey = 'settings_quiet_start_hour';
  static const String _quietStartMinKey = 'settings_quiet_start_minute';
  static const String _quietEndHourKey = 'settings_quiet_end_hour';
  static const String _quietEndMinKey = 'settings_quiet_end_minute';
  static const String _hidePreviewsKey = 'settings_hide_notif_previews';
  static const String _themeModeKey = 'settings_theme_mode';
  static const String _soundEffectsKey = 'settings_sound_effects';
  static const String _hapticFeedbackKey = 'settings_haptic_feedback';
  static const String _guidedAudioKey = 'settings_guided_audio';
  static const String _analyticsConsentKey = 'settings_analytics_consent';

  RecoveryGoalMode _recoveryGoal = RecoveryGoalMode.quit;

  bool _notifDailyCheckIn = true;
  bool _notifRecoveryReminders = true;
  bool _notifCravingSupport = true;
  bool _notifMilestones = true;
  bool _notifAppUpdates = false;
  bool _quietHoursEnabled = false;
  int _quietStartHour = 22;
  int _quietStartMinute = 0;
  int _quietEndHour = 7;
  int _quietEndMinute = 0;
  bool _hideNotificationPreviews = false;

  ThemeMode _themeMode = ThemeMode.light;
  bool _soundEffectsEnabled = true;
  bool _hapticFeedbackEnabled = true;
  bool _guidedExerciseAudioEnabled = true;
  bool _analyticsConsentEnabled = true;

  bool _isDisposed = false;
  bool _hasLocalMutation = false;

  SettingsProvider() {
    _loadFromPrefs();
  }

  RecoveryGoalMode get recoveryGoal => _recoveryGoal;
  bool get notifDailyCheckIn => _notifDailyCheckIn;
  bool get notifRecoveryReminders => _notifRecoveryReminders;
  bool get notifCravingSupport => _notifCravingSupport;
  bool get notifMilestones => _notifMilestones;
  bool get notifAppUpdates => _notifAppUpdates;
  bool get quietHoursEnabled => _quietHoursEnabled;
  TimeOfDay get quietStartTime =>
      TimeOfDay(hour: _quietStartHour, minute: _quietStartMinute);
  TimeOfDay get quietEndTime =>
      TimeOfDay(hour: _quietEndHour, minute: _quietEndMinute);
  bool get hideNotificationPreviews => _hideNotificationPreviews;

  ThemeMode get themeMode => _themeMode;
  bool get soundEffectsEnabled => _soundEffectsEnabled;
  bool get hapticFeedbackEnabled => _hapticFeedbackEnabled;
  bool get guidedExerciseAudioEnabled => _guidedExerciseAudioEnabled;
  bool get analyticsConsentEnabled => _analyticsConsentEnabled;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  /// Checks whether [now] falls inside user-configured quiet hours (local time),
  /// handling overnight spans (e.g. 22:00 to 07:00) accurately.
  bool isWithinQuietHours(DateTime now) {
    if (!_quietHoursEnabled) return false;
    final currentMins = now.hour * 60 + now.minute;
    final startMins = _quietStartHour * 60 + _quietStartMinute;
    final endMins = _quietEndHour * 60 + _quietEndMinute;
    if (startMins == endMins) return true;
    if (startMins < endMins) {
      return currentMins >= startMins && currentMins < endMins;
    }
    return currentMins >= startMins || currentMins < endMins;
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_hasLocalMutation || _isDisposed) return;

      _recoveryGoal = RecoveryGoalModeX.fromId(prefs.getString(_goalKey));
      _notifDailyCheckIn = prefs.getBool(_notifDailyCheckInKey) ?? true;
      _notifRecoveryReminders =
          prefs.getBool(_notifRecoveryRemindersKey) ?? true;
      _notifCravingSupport = prefs.getBool(_notifCravingSupportKey) ?? true;
      _notifMilestones = prefs.getBool(_notifMilestonesKey) ?? true;
      _notifAppUpdates = prefs.getBool(_notifUpdatesKey) ?? false;
      _quietHoursEnabled = prefs.getBool(_quietEnabledKey) ?? false;
      _quietStartHour = prefs.getInt(_quietStartHourKey) ?? 22;
      _quietStartMinute = prefs.getInt(_quietStartMinKey) ?? 0;
      _quietEndHour = prefs.getInt(_quietEndHourKey) ?? 7;
      _quietEndMinute = prefs.getInt(_quietEndMinKey) ?? 0;
      _hideNotificationPreviews = prefs.getBool(_hidePreviewsKey) ?? false;

      final themeStr = prefs.getString(_themeModeKey);
      if (themeStr == 'dark') {
        _themeMode = ThemeMode.dark;
      } else if (themeStr == 'system') {
        _themeMode = ThemeMode.system;
      } else {
        _themeMode = ThemeMode.light;
      }

      _soundEffectsEnabled = prefs.getBool(_soundEffectsKey) ?? true;
      _hapticFeedbackEnabled = prefs.getBool(_hapticFeedbackKey) ?? true;
      _guidedExerciseAudioEnabled = prefs.getBool(_guidedAudioKey) ?? true;
      _analyticsConsentEnabled = prefs.getBool(_analyticsConsentKey) ?? true;

      if (!_isDisposed) notifyListeners();
    } catch (e) {
      debugPrint('Error loading settings: $e');
    }
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_goalKey, _recoveryGoal.id);
      await prefs.setBool(_notifDailyCheckInKey, _notifDailyCheckIn);
      await prefs.setBool(_notifRecoveryRemindersKey, _notifRecoveryReminders);
      await prefs.setBool(_notifCravingSupportKey, _notifCravingSupport);
      await prefs.setBool(_notifMilestonesKey, _notifMilestones);
      await prefs.setBool(_notifUpdatesKey, _notifAppUpdates);
      await prefs.setBool(_quietEnabledKey, _quietHoursEnabled);
      await prefs.setInt(_quietStartHourKey, _quietStartHour);
      await prefs.setInt(_quietStartMinKey, _quietStartMinute);
      await prefs.setInt(_quietEndHourKey, _quietEndHour);
      await prefs.setInt(_quietEndMinKey, _quietEndMinute);
      await prefs.setBool(_hidePreviewsKey, _hideNotificationPreviews);
      await prefs.setString(_themeModeKey, _themeMode.name);
      await prefs.setBool(_soundEffectsKey, _soundEffectsEnabled);
      await prefs.setBool(_hapticFeedbackKey, _hapticFeedbackEnabled);
      await prefs.setBool(_guidedAudioKey, _guidedExerciseAudioEnabled);
      await prefs.setBool(_analyticsConsentKey, _analyticsConsentEnabled);
    } catch (e) {
      debugPrint('Error saving settings: $e');
    }
  }

  void setRecoveryGoal(RecoveryGoalMode mode) {
    _hasLocalMutation = true;
    _recoveryGoal = mode;
    notifyListeners();
    _saveToPrefs();
  }

  void setNotifDailyCheckIn(bool value, {SobrietyProvider? sobriety}) {
    _hasLocalMutation = true;
    _notifDailyCheckIn = value;
    sobriety?.setDailyReminderEnabled(value);
    notifyListeners();
    _saveToPrefs();
  }

  void setNotifRecoveryReminders(bool value) {
    _hasLocalMutation = true;
    _notifRecoveryReminders = value;
    notifyListeners();
    _saveToPrefs();
  }

  void setNotifCravingSupport(bool value) {
    _hasLocalMutation = true;
    _notifCravingSupport = value;
    notifyListeners();
    _saveToPrefs();
  }

  void setNotifMilestones(bool value) {
    _hasLocalMutation = true;
    _notifMilestones = value;
    notifyListeners();
    _saveToPrefs();
  }

  void setNotifAppUpdates(bool value) {
    _hasLocalMutation = true;
    _notifAppUpdates = value;
    notifyListeners();
    _saveToPrefs();
  }

  void setQuietHoursEnabled(bool value) {
    _hasLocalMutation = true;
    _quietHoursEnabled = value;
    notifyListeners();
    _saveToPrefs();
  }

  void setQuietStartTime(TimeOfDay time) {
    _hasLocalMutation = true;
    _quietStartHour = time.hour;
    _quietStartMinute = time.minute;
    notifyListeners();
    _saveToPrefs();
  }

  void setQuietEndTime(TimeOfDay time) {
    _hasLocalMutation = true;
    _quietEndHour = time.hour;
    _quietEndMinute = time.minute;
    notifyListeners();
    _saveToPrefs();
  }

  void setHideNotificationPreviews(bool value) {
    _hasLocalMutation = true;
    _hideNotificationPreviews = value;
    notifyListeners();
    _saveToPrefs();
  }

  void setThemeMode(ThemeMode mode) {
    _hasLocalMutation = true;
    _themeMode = mode;
    notifyListeners();
    _saveToPrefs();
  }

  void setSoundEffectsEnabled(bool value) {
    _hasLocalMutation = true;
    _soundEffectsEnabled = value;
    notifyListeners();
    _saveToPrefs();
  }

  void setHapticFeedbackEnabled(bool value) {
    _hasLocalMutation = true;
    _hapticFeedbackEnabled = value;
    notifyListeners();
    _saveToPrefs();
  }

  void setGuidedExerciseAudioEnabled(bool value) {
    _hasLocalMutation = true;
    _guidedExerciseAudioEnabled = value;
    notifyListeners();
    _saveToPrefs();
  }

  void setAnalyticsConsentEnabled(bool value) {
    _hasLocalMutation = true;
    _analyticsConsentEnabled = value;
    notifyListeners();
    _saveToPrefs();
  }
}
