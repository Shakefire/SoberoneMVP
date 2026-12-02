import 'package:url_launcher/url_launcher.dart';
import '../models/sos_models.dart';

class DeviceActionResult {
  final bool launched;
  final String message;

  const DeviceActionResult({
    required this.launched,
    required this.message,
  });
}

/// Real device launcher for OS phone calls and SMS messages.
/// Never fakes success: reports accurately when device capabilities are unavailable.
abstract class DeviceActionLauncher {
  Future<DeviceActionResult> callPhone(String phoneNumber);
  Future<DeviceActionResult> sendSms(String phoneNumber, {String? body});
}

class UrlDeviceActionLauncher implements DeviceActionLauncher {
  const UrlDeviceActionLauncher();

  String _sanitizePhone(String raw) =>
      raw.replaceAll(RegExp(r'[^0-9+*#]'), '');

  @override
  Future<DeviceActionResult> callPhone(String phoneNumber) async {
    final sanitized = _sanitizePhone(phoneNumber);
    if (sanitized.isEmpty) {
      return const DeviceActionResult(
        launched: false,
        message: 'No valid phone number was provided.',
      );
    }

    final uri = Uri(scheme: 'tel', path: sanitized);
    try {
      final supported = await canLaunchUrl(uri);
      if (!supported) {
        return DeviceActionResult(
          launched: false,
          message:
              'Phone calling is unavailable on this device. Please dial $sanitized manually.',
        );
      }
      final didLaunch = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!didLaunch) {
        return DeviceActionResult(
          launched: false,
          message:
              'Unable to open the phone dialer. Please dial $sanitized manually.',
        );
      }
      return DeviceActionResult(
        launched: true,
        message: 'Opening phone dialer for $sanitized.',
      );
    } catch (_) {
      return DeviceActionResult(
        launched: false,
        message:
            'Could not complete call request on this device. Please dial $sanitized manually.',
      );
    }
  }

  @override
  Future<DeviceActionResult> sendSms(String phoneNumber, {String? body}) async {
    final sanitized = _sanitizePhone(phoneNumber);
    if (sanitized.isEmpty) {
      return const DeviceActionResult(
        launched: false,
        message: 'No valid phone number was provided.',
      );
    }

    final uri = Uri(
      scheme: 'sms',
      path: sanitized,
      queryParameters: body != null && body.trim().isNotEmpty
          ? {'body': body.trim()}
          : null,
    );
    try {
      final supported = await canLaunchUrl(uri);
      if (!supported) {
        return DeviceActionResult(
          launched: false,
          message:
              'SMS messaging is unavailable on this device. Contact $sanitized directly.',
        );
      }
      final didLaunch = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!didLaunch) {
        return DeviceActionResult(
          launched: false,
          message:
              'Unable to open the messaging app. Contact $sanitized directly.',
        );
      }
      return DeviceActionResult(
        launched: true,
        message: 'Opening messaging app for $sanitized.',
      );
    } catch (_) {
      return DeviceActionResult(
        launched: false,
        message:
            'Could not open messaging on this device. Contact $sanitized directly.',
      );
    }
  }
}

/// Deterministic, offline-available emergency number verification and medical
/// guidance service. Never hardcodes US 911 as a default when region is unverified.
class EmergencyService {
  static const Map<String, CountryEmergencyConfig> verifiedCountryConfigs = {
    'Nigeria': CountryEmergencyConfig(
      country: 'Nigeria',
      primaryNumber: '112',
      serviceLabel: 'Nigeria National Emergency',
      notes: 'Toll-free nationwide emergency medical, fire, and police dispatch.',
    ),
    'United Kingdom': CountryEmergencyConfig(
      country: 'United Kingdom',
      primaryNumber: '999',
      serviceLabel: 'UK Emergency Services',
      notes: 'Call 999 or 112 for urgent ambulance/medical emergencies.',
    ),
    'United States': CountryEmergencyConfig(
      country: 'United States',
      primaryNumber: '911',
      serviceLabel: 'US Emergency Services',
      notes: 'Call 911 for immediate life-threatening medical emergencies.',
    ),
    'Canada': CountryEmergencyConfig(
      country: 'Canada',
      primaryNumber: '911',
      serviceLabel: 'Canada Emergency Services',
      notes: 'Call 911 for immediate life-threatening medical emergencies.',
    ),
    'Australia': CountryEmergencyConfig(
      country: 'Australia',
      primaryNumber: '000',
      serviceLabel: 'Australia Triple Zero',
      notes: 'Call 000 (or 112 from a mobile) for urgent ambulance or police.',
    ),
    'Ghana': CountryEmergencyConfig(
      country: 'Ghana',
      primaryNumber: '112',
      serviceLabel: 'Ghana National Emergency',
      notes: 'Call 112 (or 193 for ambulance) in urgent medical situations.',
    ),
    'South Africa': CountryEmergencyConfig(
      country: 'South Africa',
      primaryNumber: '112',
      serviceLabel: 'South Africa Emergency',
      notes: 'Call 112 from mobile or 10177 for ambulance.',
    ),
    'Kenya': CountryEmergencyConfig(
      country: 'Kenya',
      primaryNumber: '999',
      serviceLabel: 'Kenya Emergency Services',
      notes: 'Call 999 or 112 for emergency medical assistance.',
    ),
    'Ireland': CountryEmergencyConfig(
      country: 'Ireland',
      primaryNumber: '999',
      serviceLabel: 'Ireland Emergency Services',
      notes: 'Call 999 or 112 for ambulance, fire, or Garda.',
    ),
    'New Zealand': CountryEmergencyConfig(
      country: 'New Zealand',
      primaryNumber: '111',
      serviceLabel: 'New Zealand Emergency',
      notes: 'Call 111 for urgent ambulance, fire, or police.',
    ),
    'European Union': CountryEmergencyConfig(
      country: 'European Union',
      primaryNumber: '112',
      serviceLabel: 'EU Emergency Number',
      notes: 'Call 112 across EU member states for urgent medical care.',
    ),
  };

  static List<String> get selectableCountries => [
        ...verifiedCountryConfigs.keys,
        'Other (Verify locally)',
      ];

  /// Returns verified configuration ONLY when the user's country matches a
  /// known verified entry. Returns null when country is blank or unverified.
  static CountryEmergencyConfig? resolveVerifiedEmergencyConfig(
    String? country,
  ) {
    final trimmed = country?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    for (final entry in verifiedCountryConfigs.entries) {
      if (entry.key.toLowerCase() == trimmed.toLowerCase()) {
        return entry.value;
      }
    }
    return null;
  }

  /// Cached, deterministic, clinically aligned medical safety pathways
  /// available completely offline without AI dependencies.
  static const List<EmergencyGuidancePathway> reviewedPathways = [
    EmergencyGuidancePathway(
      id: 'breathing_unconscious',
      title: 'Severe breathing difficulty or unconsciousness',
      summary:
          'Slow, shallow, stopped, or choking breaths or an inability to wake someone is a medical emergency.',
      warningSigns: [
        'Unresponsive to voice or firm shoulder tap',
        'Very slow, irregular, gasping, or stopped breathing',
        'Blue, gray, or pale lips and fingertips',
      ],
      immediateSteps: [
        'Call emergency medical services immediately or have someone nearby call.',
        'Place the person on their side (recovery position) if breathing to keep the airway clear.',
        'Stay with them until medical responders arrive; note any substances taken if known.',
      ],
      relevantSubstances: ['Opioids', 'Alcohol', 'Cannabis'],
      reviewNote:
          'Clinical emergency airway & overdose safety protocol · Offline ready',
    ),
    EmergencyGuidancePathway(
      id: 'opioid_overdose',
      title: 'Suspected opioid overdose',
      summary:
          'Opioid overdose can slow breathing to dangerous levels quickly. Rapid response saves lives.',
      warningSigns: [
        'Pinpoint pupils, limp body, or cold/clammy skin',
        'Deep snoring, gurgling, or choking sounds',
        'Slow, erratic, or absent breathing',
      ],
      immediateSteps: [
        'Call emergency services right away.',
        'If naloxone (Narcan) is available, administer it according to package directions.',
        'If trained and safe to do so, support breathing and place on their side after dosing.',
        'Stay with the person even if they wake up—naloxone effects can wear off before the opioid does.',
      ],
      relevantSubstances: ['Opioids', 'Painkillers'],
      reviewNote:
          'Harm-reduction overdose response guidance · Requires emergency dispatch',
    ),
    EmergencyGuidancePathway(
      id: 'withdrawal',
      title: 'Severe alcohol or benzodiazepine withdrawal symptoms',
      summary:
          'Heavy alcohol or sedative withdrawal can become medically dangerous without supervision.',
      warningSigns: [
        'Severe trembling, profuse sweating, or racing heart',
        'Confusion, severe agitation, or seeing/hearing things not present',
        'High fever, persistent vomiting, or inability to keep fluids down',
      ],
      immediateSteps: [
        'Do not attempt sudden unsupervised detox if severe physical withdrawal develops.',
        'Seek urgent medical assessment at an emergency department or urgent clinic right away.',
        'Avoid staying alone while experiencing severe tremor, disorientation, or fever.',
      ],
      relevantSubstances: ['Alcohol', 'Benzodiazepines'],
      reviewNote:
          'Supervised detoxification safety reference · Seek medical evaluation',
    ),
    EmergencyGuidancePathway(
      id: 'seizures',
      title: 'Seizures or sudden convulsions',
      summary:
          'Keep the person physically safe and obtain urgent medical attention immediately.',
      warningSigns: [
        'Sudden collapse with stiffening or rhythmic jerking movements',
        'Loss of awareness or unresponsiveness during or after the episode',
      ],
      immediateSteps: [
        'Call emergency services if this is a first seizure, lasts over 5 minutes, or repeats.',
        'Clear sharp objects away and cushion the head; do not hold the person down or put anything in their mouth.',
        'Turn the person gently onto their side once movements slow so the airway stays clear.',
      ],
      relevantSubstances: ['Alcohol', 'Stimulants', 'Opioids'],
      reviewNote:
          'Acute neurological safety protocol · Offline emergency guidance',
    ),
    EmergencyGuidancePathway(
      id: 'stimulant_symptoms',
      title: 'Serious stimulant-related symptoms',
      summary:
          'Chest pain, overheating, or extreme cardiovascular strain requires urgent medical evaluation.',
      warningSigns: [
        'Chest pain, tightness, or dangerously fast pounding heartbeat',
        'Extreme overheating, confusion, or severe panic that does not settle',
        'Numbness, weakness on one side, or severe sudden headache',
      ],
      immediateSteps: [
        'Stop physical exertion and move to a cooler, quiet space.',
        'Call emergency services immediately if chest pain, fainting, or overheating is present.',
        'Tell medical personnel honestly what was used so they can treat safely.',
      ],
      relevantSubstances: ['Stimulants', 'Nicotine', 'Smoking / Vaping'],
      reviewNote:
          'Acute cardiovascular & hyperthermia warning guidance · Seek urgent care',
    ),
    EmergencyGuidancePathway(
      id: 'self_harm_risk',
      title: 'Immediate risk of self-harm or feeling unsafe',
      summary:
          'If you feel unable to stay safe right now, immediate human support matters.',
      warningSigns: [
        'Thoughts of hurting yourself or feeling unable to stay safe alone',
        'Feeling trapped or actively preparing to harm yourself',
      ],
      immediateSteps: [
        'Reach emergency medical services or go to the nearest hospital emergency department now.',
        'Call a trusted person and ask them to stay on the line or be physically with you.',
        'Put distance between yourself and anything that could be used to cause harm.',
      ],
      relevantSubstances: ['All'],
      reviewNote:
          'Immediate crisis safety protocol · Human emergency intervention priority',
    ),
  ];

  /// Returns reviewed pathways ordered with substance-relevant guidance first.
  static List<EmergencyGuidancePathway> pathwaysForSubstance(String? habitName) {
    final query = habitName?.trim().toLowerCase() ?? '';
    if (query.isEmpty) return reviewedPathways;

    final sorted = List<EmergencyGuidancePathway>.from(reviewedPathways);
    sorted.sort((a, b) {
      final aMatch = a.relevantSubstances
          .any((s) => query.contains(s.toLowerCase()) || s.toLowerCase().contains(query));
      final bMatch = b.relevantSubstances
          .any((s) => query.contains(s.toLowerCase()) || s.toLowerCase().contains(query));
      if (aMatch == bMatch) return 0;
      return aMatch ? -1 : 1;
    });
    return sorted;
  }
}
