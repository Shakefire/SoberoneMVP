import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sos_models.dart';
import '../services/emergency_service.dart';

/// Manages trusted personal contacts (offline local storage, never fabricated)
/// and SOS intervention session history without creating automatic lapses.
class SosProvider extends ChangeNotifier {
  static const String _contactsPrefsKey = 'sos_trusted_contacts_v1';
  static const String _sessionsPrefsKey = 'sos_session_events_v1';

  final DeviceActionLauncher deviceLauncher;
  final List<TrustedContact> _trustedContacts = [];
  final List<SosSessionEvent> _sessionHistory = [];

  SosSessionEvent? _activeSession;
  bool _isDisposed = false;

  SosProvider({
    DeviceActionLauncher? deviceLauncher,
  }) : deviceLauncher = deviceLauncher ?? const UrlDeviceActionLauncher() {
    _loadFromPrefs();
  }

  List<TrustedContact> get trustedContacts =>
      List.unmodifiable(_trustedContacts);
  List<SosSessionEvent> get sessionHistory =>
      List.unmodifiable(_sessionHistory);
  SosSessionEvent? get activeSession => _activeSession;
  bool get hasTrustedContacts => _trustedContacts.isNotEmpty;

  int completedCountFor(SosInterventionType type) {
    final targetOutcome = '${type.id}:${SosInterventionOutcome.completed.name}';
    return _sessionHistory
        .where((s) => s.lastOutcome == targetOutcome)
        .length;
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final contactsRaw = prefs.getStringList(_contactsPrefsKey);
      if (contactsRaw != null) {
        _trustedContacts
          ..clear()
          ..addAll(contactsRaw
              .map((raw) => TrustedContact.fromJson(
                  jsonDecode(raw) as Map<String, dynamic>)));
      }

      final sessionsRaw = prefs.getStringList(_sessionsPrefsKey);
      if (sessionsRaw != null) {
        _sessionHistory
          ..clear()
          ..addAll(sessionsRaw
              .map((raw) => SosSessionEvent.fromJson(
                  jsonDecode(raw) as Map<String, dynamic>)));
      }
      if (!_isDisposed) notifyListeners();
    } catch (e) {
      debugPrint('Error loading SOS local data: $e');
    }
  }

  Future<void> _saveContacts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded =
          _trustedContacts.map((c) => jsonEncode(c.toJson())).toList();
      await prefs.setStringList(_contactsPrefsKey, encoded);
    } catch (e) {
      debugPrint('Error saving trusted contacts: $e');
    }
  }

  Future<void> _saveSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded =
          _sessionHistory.take(50).map((s) => jsonEncode(s.toJson())).toList();
      await prefs.setStringList(_sessionsPrefsKey, encoded);
    } catch (e) {
      debugPrint('Error saving SOS sessions: $e');
    }
  }

  /// Starts tracking an SOS support session without creating any lapse/relapse.
  SosSessionEvent startSession({
    required SosSituation situation,
    String? substance,
  }) {
    final session = SosSessionEvent(
      id: 'sos_${DateTime.now().microsecondsSinceEpoch}',
      startedAt: DateTime.now(),
      situation: situation,
      substance: substance,
    );
    _activeSession = session;
    _sessionHistory.insert(0, session);
    notifyListeners();
    _saveSessions();
    return session;
  }

  void updateSessionSituation(SosSituation situation) {
    final current = _activeSession;
    if (current == null) return;
    _replaceActiveSession(current.copyWith(situation: situation));
  }

  /// Persists the optional craving intensity ONLY when explicitly submitted/saved
  /// or when an assessment/outcome record is committed.
  void submitOptionalIntensity(int? intensity) {
    final current = _activeSession;
    if (current == null) return;
    if (intensity == null) {
      _replaceActiveSession(current.copyWith(clearCravingIntensity: true));
      return;
    }
    _replaceActiveSession(
      current.copyWith(cravingIntensity: intensity.clamp(0, 10)),
    );
  }

  void recordInterventionSelected(SosInterventionType type) {
    final current = _activeSession;
    if (current == null) return;
    final updated = List<String>.from(current.selectedInterventions);
    if (!updated.contains(type.id)) {
      updated.add(type.id);
    }
    _replaceActiveSession(current.copyWith(selectedInterventions: updated));
  }

  void recordInterventionOutcome({
    required SosInterventionType type,
    required SosInterventionOutcome outcome,
    int? optionalIntensity,
    String? optionalNote,
  }) {
    final current = _activeSession;
    if (current == null) return;
    final updatedInterventions = List<String>.from(current.selectedInterventions);
    if (!updatedInterventions.contains(type.id)) {
      updatedInterventions.add(type.id);
    }
    _replaceActiveSession(
      current.copyWith(
        selectedInterventions: updatedInterventions,
        cravingIntensity: optionalIntensity ?? current.cravingIntensity,
        lastOutcome: '${type.id}:${outcome.name}',
        userOutcomeNote: optionalNote ?? current.userOutcomeNote,
      ),
    );
  }

  /// Records an explicit optional note or self-reported post-safety reflection
  /// (never auto-triggered by opening SOS or picking "I've already used").
  void recordOptionalReflection({
    required String note,
    int? optionalIntensity,
  }) {
    final current = _activeSession;
    if (current == null) return;
    _replaceActiveSession(
      current.copyWith(
        cravingIntensity: optionalIntensity ?? current.cravingIntensity,
        userOutcomeNote: note.trim(),
        lastOutcome: 'user_reflection_recorded',
      ),
    );
  }

  void endActiveSession({String? outcomeNote}) {
    final current = _activeSession;
    if (current == null) return;
    final updated = current.copyWith(
      endedAt: DateTime.now(),
      userOutcomeNote: outcomeNote ?? current.userOutcomeNote,
    );
    _replaceSessionInHistory(updated);
    _activeSession = null;
    notifyListeners();
    _saveSessions();
  }

  void _replaceActiveSession(SosSessionEvent updated) {
    _activeSession = updated;
    _replaceSessionInHistory(updated);
    notifyListeners();
    _saveSessions();
  }

  void _replaceSessionInHistory(SosSessionEvent updated) {
    final idx = _sessionHistory.indexWhere((s) => s.id == updated.id);
    if (idx >= 0) {
      _sessionHistory[idx] = updated;
    } else {
      _sessionHistory.insert(0, updated);
    }
  }

  TrustedContact addTrustedContact({
    required String name,
    required String phoneNumber,
    String relationship = '',
    bool supportsMessages = true,
  }) {
    final contact = TrustedContact(
      id: 'tc_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      phoneNumber: phoneNumber.trim(),
      relationship: relationship.trim(),
      supportsMessages: supportsMessages,
      createdAt: DateTime.now(),
    );
    _trustedContacts.add(contact);
    notifyListeners();
    _saveContacts();
    return contact;
  }

  void updateTrustedContact(TrustedContact updated) {
    final idx = _trustedContacts.indexWhere((c) => c.id == updated.id);
    if (idx < 0) return;
    _trustedContacts[idx] = updated;
    notifyListeners();
    _saveContacts();
  }

  void removeTrustedContact(String id) {
    _trustedContacts.removeWhere((c) => c.id == id);
    notifyListeners();
    _saveContacts();
  }

  Future<DeviceActionResult> callTrustedContact(TrustedContact contact) {
    return deviceLauncher.callPhone(contact.phoneNumber);
  }

  Future<DeviceActionResult> messageTrustedContact(
    TrustedContact contact, {
    String? customBody,
  }) {
    return deviceLauncher.sendSms(contact.phoneNumber, body: customBody);
  }

  Future<DeviceActionResult> callEmergencyNumber(String emergencyNumber) {
    return deviceLauncher.callPhone(emergencyNumber);
  }
}
