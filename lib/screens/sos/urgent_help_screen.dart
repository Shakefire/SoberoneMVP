import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/sos_models.dart';
import '../../providers/sobriety_provider.dart';
import '../../providers/sos_provider.dart';
import '../../services/emergency_service.dart';
import 'sos_shared_ui.dart';

/// Separate urgent-help screen styled in SoberOne's light branding,
/// accessible offline without inventing unverified emergency numbers.
class UrgentHelpScreen extends StatefulWidget {
  final String? initialCountryOverride;

  const UrgentHelpScreen({
    super.key,
    this.initialCountryOverride,
  });

  @override
  State<UrgentHelpScreen> createState() => _UrgentHelpScreenState();
}

class _UrgentHelpScreenState extends State<UrgentHelpScreen> {
  String? _selectedCountry;
  String? _expandedPathwayId;

  @override
  void initState() {
    super.initState();
    _selectedCountry = widget.initialCountryOverride;
  }

  @override
  Widget build(BuildContext context) {
    final sobriety = maybeWatchProvider<SobrietyProvider>(context);
    final sos = maybeWatchProvider<SosProvider>(context);

    final activeCountry = _selectedCountry ?? sobriety?.country ?? '';
    final verifiedConfig =
        EmergencyService.resolveVerifiedEmergencyConfig(activeCountry);
    final substance = sobriety?.profile.habitName;
    final pathways = EmergencyService.pathwaysForSubstance(substance);

    return Scaffold(
      backgroundColor: AppColors.softSurfaceGray,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      SosCircularCloseButton(
                        tooltip: 'Back to SOS support',
                        icon: Icons.arrow_back_rounded,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Text(
                          'Urgent help & safety',
                          style: TextStyle(
                            color: AppColors.primaryBlue,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'Get immediate medical & safety support.',
                    style: sosEditorialHeadingStyle(fontSize: 28),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'If you or someone near you may be in medical danger or unsafe right now, reach emergency care immediately.',
                    style: TextStyle(
                      color: AppColors.slateText,
                      fontSize: 15.5,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // 1. Verified local emergency number section
                  _buildEmergencyNumberCard(
                    context,
                    sos: sos,
                    sobriety: sobriety,
                    activeCountry: activeCountry,
                    verifiedConfig: verifiedConfig,
                  ),
                  const SizedBox(height: 16),

                  // 2. Medical assistance pathways
                  _buildFindMedicalAssistanceCard(),
                  const SizedBox(height: 24),

                  // 3. Reviewed urgent medical guidance
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Urgent medical guidance',
                          style: TextStyle(
                            color: AppColors.primaryBlue,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cardSelectedBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.accentCyan.withValues(alpha: 0.45),
                          ),
                        ),
                        child: const Text(
                          'Offline ready',
                          style: TextStyle(
                            color: AppColors.primaryBlue,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    substance != null && substance.isNotEmpty
                        ? 'Safety pathways prioritized for $substance · Professionally reviewed reference.'
                        : 'Deterministic, professionally reviewed emergency protocols. Works offline without AI.',
                    style: const TextStyle(
                      color: AppColors.slateMuted,
                      fontSize: 13.5,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),

                  ...pathways.map((pathway) {
                    final isExpanded = _expandedPathwayId == pathway.id;
                    return _PathwayCard(
                      pathway: pathway,
                      isExpanded: isExpanded,
                      onToggle: () {
                        setState(() {
                          _expandedPathwayId =
                              isExpanded ? null : pathway.id;
                        });
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyNumberCard(
    BuildContext context, {
    required SosProvider? sos,
    required SobrietyProvider? sobriety,
    required String activeCountry,
    required CountryEmergencyConfig? verifiedConfig,
  }) {
    final selectableCountries = EmergencyService.selectableCountries;
    final dropdownValue = selectableCountries.contains(activeCountry)
        ? activeCountry
        : null;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardSelectedBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.accentCyan.withValues(alpha: 0.5),
          width: 1.4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.baseWhite,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderLightGray),
                ),
                child: const Icon(
                  Icons.phone_in_talk_outlined,
                  color: AppColors.primaryBlue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      verifiedConfig != null
                          ? '${verifiedConfig.serviceLabel} (${verifiedConfig.primaryNumber})'
                          : 'Verify local emergency number',
                      style: const TextStyle(
                        color: AppColors.primaryBlue,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      verifiedConfig != null
                          ? 'Verified for ${verifiedConfig.country}'
                          : 'No verified country number selected yet',
                      style: const TextStyle(
                        color: AppColors.slateText,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            verifiedConfig != null
                ? verifiedConfig.notes
                : 'To avoid guessing the wrong emergency dispatch number, SoberOne never invents a number. Confirm your country below or verify your local ambulance number before dialing.',
            style: const TextStyle(
              color: AppColors.slateText,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: dropdownValue,
            isExpanded: true,
            dropdownColor: AppColors.baseWhite,
            iconEnabledColor: AppColors.primaryBlue,
            hint: const Text(
              'Select country to verify number',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.slateMuted, fontSize: 14),
            ),
            style: const TextStyle(
              color: AppColors.primaryBlue,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.baseWhite,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.borderLightGray),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.borderLightGray),
              ),
            ),
            items: selectableCountries
                .map(
                  (c) => DropdownMenuItem<String>(
                    value: c,
                    child: Text(
                      c,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() => _selectedCountry = value);
              sobriety?.updateCountry(value);
            },
          ),
          if (verifiedConfig != null) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final launcher =
                      sos?.deviceLauncher ?? const UrlDeviceActionLauncher();
                  final result =
                      await launcher.callPhone(verifiedConfig.primaryNumber);
                  if (context.mounted) {
                    showDeviceActionFeedback(context, result);
                  }
                },
                icon: const Icon(Icons.phone_outlined),
                label: Text(
                  'Call ${verifiedConfig.primaryNumber}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: AppColors.baseWhite,
                  minimumSize: const Size(double.infinity, 52),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFindMedicalAssistanceCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.baseWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLightGray, width: 1.2),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.local_hospital_outlined,
                color: AppColors.primaryBlue,
                size: 24,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Find available medical assistance',
                  style: TextStyle(
                    color: AppColors.primaryBlue,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            '• Go to the nearest hospital Emergency Department (A&E / ER) or urgent medical clinic.\n'
            '• Ask someone nearby to stay with you or help with transport.\n'
            '• If symptoms affect breathing, consciousness, chest pain, or severe withdrawal, call emergency services instead of waiting.',
            style: TextStyle(
              color: AppColors.slateText,
              fontSize: 14,
              height: 1.48,
            ),
          ),
        ],
      ),
    );
  }
}

class _PathwayCard extends StatelessWidget {
  final EmergencyGuidancePathway pathway;
  final bool isExpanded;
  final VoidCallback onToggle;

  const _PathwayCard({
    required this.pathway,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.baseWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isExpanded
              ? AppColors.accentCyan
              : AppColors.borderLightGray,
          width: 1.2,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        pathway.title,
                        style: const TextStyle(
                          color: AppColors.primaryBlue,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppColors.primaryBlue,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  pathway.summary,
                  style: const TextStyle(
                    color: AppColors.slateText,
                    fontSize: 14,
                    height: 1.38,
                  ),
                ),
                if (isExpanded) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Warning signs',
                    style: TextStyle(
                      color: AppColors.primaryBlue,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ...pathway.warningSigns.map(
                    (w) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '• $w',
                        style: const TextStyle(
                          color: AppColors.slateText,
                          fontSize: 13.5,
                          height: 1.38,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Immediate steps',
                    style: TextStyle(
                      color: AppColors.primaryBlue,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ...pathway.immediateSteps.map(
                    (step) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '• $step',
                        style: const TextStyle(
                          color: AppColors.slateText,
                          fontSize: 13.5,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    pathway.reviewNote,
                    style: const TextStyle(
                      color: AppColors.slateMuted,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
