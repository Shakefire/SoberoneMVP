import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/sos_models.dart';
import '../../providers/sobriety_provider.dart';
import '../../providers/sos_provider.dart';
import '../../services/emergency_service.dart';
import 'grounding_exercise_screen.dart';
import 'slow_breathing_screen.dart';
import 'sos_shared_ui.dart';
import 'surf_the_urge_screen.dart';
import 'urgent_help_screen.dart';

/// Full-screen SOS Start Screen styled in SoberOne's calming light brand palette,
/// providing immediate situation-aware interventions and offline urgent support.
class SosStartScreen extends StatefulWidget {
  final SosSituation initialSituation;

  const SosStartScreen({
    super.key,
    this.initialSituation = SosSituation.craving,
  });

  static Future<void> open(
    BuildContext context, {
    SosSituation initialSituation = SosSituation.craving,
  }) {
    return Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => SosStartScreen(initialSituation: initialSituation),
      ),
    );
  }

  @override
  State<SosStartScreen> createState() => _SosStartScreenState();
}

class _SosStartScreenState extends State<SosStartScreen> {
  late SosSituation _situation;
  int? _selectedIntensity;
  bool _intensitySavedForCurrentValue = false;
  bool _sessionStarted = false;

  @override
  void initState() {
    super.initState();
    _situation = widget.initialSituation;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_sessionStarted) {
      _sessionStarted = true;
      final sos = maybeReadProvider<SosProvider>(context);
      final sobriety = maybeReadProvider<SobrietyProvider>(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        sos?.startSession(
          situation: _situation,
          substance: sobriety?.profile.habitName,
        );
      });
    }
  }

  void _selectSituation(SosSituation next) {
    setState(() => _situation = next);
    maybeReadProvider<SosProvider>(context)?.updateSessionSituation(next);
  }

  void _selectIntensity(int value) {
    setState(() {
      if (_selectedIntensity == value) {
        _selectedIntensity = null;
      } else {
        _selectedIntensity = value;
      }
      _intensitySavedForCurrentValue = false;
    });
  }

  void _saveIntensityExplicitly() {
    if (_selectedIntensity == null) return;
    maybeReadProvider<SosProvider>(context)
        ?.submitOptionalIntensity(_selectedIntensity);
    setState(() => _intensitySavedForCurrentValue = true);
  }

  void _closeSosScreen() {
    maybeReadProvider<SosProvider>(context)?.endActiveSession();
    Navigator.of(context).pop();
  }

  List<SosInterventionType> _orderedInterventions() {
    switch (_situation) {
      case SosSituation.craving:
        return const [
          SosInterventionType.slowBreathing,
          SosInterventionType.surfUrge,
          SosInterventionType.grounding,
        ];
      case SosSituation.overwhelmed:
      case SosSituation.alreadyUsed:
      case SosSituation.unsafe:
        return const [
          SosInterventionType.grounding,
          SosInterventionType.slowBreathing,
          SosInterventionType.surfUrge,
        ];
    }
  }

  void _openIntervention(SosInterventionType type) {
    final sos = maybeReadProvider<SosProvider>(context);
    sos?.recordInterventionSelected(type);

    final int? intensityForTool = _selectedIntensity;
    final Widget destination;
    switch (type) {
      case SosInterventionType.slowBreathing:
        destination = SlowBreathingScreen(optionalIntensity: intensityForTool);
        break;
      case SosInterventionType.surfUrge:
        destination = SurfTheUrgeScreen(optionalIntensity: intensityForTool);
        break;
      case SosInterventionType.grounding:
        destination = GroundingExerciseScreen(optionalIntensity: intensityForTool);
        break;
      case SosInterventionType.trustedContact:
        return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => destination),
    );
  }

  void _openUrgentHelp() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const UrgentHelpScreen()),
    );
  }

  Future<void> _showOptionalReflectionDialog() async {
    final controller = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.baseWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.borderLightGray),
        ),
        title: const Text(
          'Optional reflection note',
          style: TextStyle(
            color: AppColors.primaryBlue,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'You can note what happened or what support helps next. This stays privately in your SOS reflections and never alters your main streak automatically.',
              style: TextStyle(
                color: AppColors.slateText,
                fontSize: 13.5,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 3,
              style: const TextStyle(color: AppColors.slateText),
              decoration: InputDecoration(
                hintText: 'Optional note for yourself...',
                hintStyle: const TextStyle(color: AppColors.slateMuted),
                filled: true,
                fillColor: AppColors.softSurfaceGray,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderLightGray),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderLightGray),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Skip',
              style: TextStyle(color: AppColors.slateMuted),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: AppColors.baseWhite,
              elevation: 0,
            ),
            child: const Text(
              'Save reflection',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    if (saved == true && mounted) {
      maybeReadProvider<SosProvider>(context)?.recordOptionalReflection(
        note: controller.text,
        optionalIntensity: _selectedIntensity,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.primaryBlue,
          content: Text(
            'Reflection saved privately.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sobriety = maybeWatchProvider<SobrietyProvider>(context);
    final sos = maybeWatchProvider<SosProvider>(context);
    final orderedTypes = _orderedInterventions();
    final primaryType = orderedTypes.first;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 365;

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          maybeReadProvider<SosProvider>(context)?.endActiveSession();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.softSurfaceGray,
        bottomNavigationBar: _buildPinnedUrgentHelpBar(),
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Top circular close button (upper-left)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SosCircularCloseButton(
                        tooltip: 'Close SOS support',
                        onPressed: _closeSosScreen,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 2. Editorial main heading + calm supporting copy
                    Text(
                      "This will pass. Let's ride it out together.",
                      style: sosEditorialHeadingStyle(
                        fontSize: isCompact ? 27 : 31,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Cravings can rise and fall. You don't have to act on one. Let's take the next step together.",
                      style: TextStyle(
                        color: AppColors.slateText,
                        fontSize: 15.5,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 3. Compact situation selector
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: SosSituation.values.map((item) {
                        final isSelected = _situation == item;
                        return Semantics(
                          button: true,
                          selected: isSelected,
                          label: item.label,
                          child: InkWell(
                            onTap: () => _selectSituation(item),
                            borderRadius: BorderRadius.circular(20),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              constraints: const BoxConstraints(minHeight: 44),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryBlue
                                    : AppColors.baseWhite,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primaryBlue
                                      : AppColors.borderLightGray,
                                  width: isSelected ? 1.5 : 1.1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (isSelected) ...[
                                    const Icon(
                                      Icons.check_rounded,
                                      size: 16,
                                      color: AppColors.baseWhite,
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  Flexible(
                                    child: Text(
                                      item.label,
                                      style: TextStyle(
                                        color: isSelected
                                            ? AppColors.baseWhite
                                            : AppColors.primaryBlue,
                                        fontSize: 13.5,
                                        fontWeight: isSelected
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),

                    // 4. Situation-aware priority panel
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: _situation == SosSituation.unsafe
                          ? Padding(
                              key: const ValueKey('unsafe'),
                              padding: const EdgeInsets.only(bottom: 18),
                              child: _buildUnsafePriorityCard(sobriety, sos),
                            )
                          : _situation == SosSituation.alreadyUsed
                              ? Padding(
                                  key: const ValueKey('already_used'),
                                  padding: const EdgeInsets.only(bottom: 18),
                                  child: _buildAlreadyUsedGuidanceCard(),
                                )
                              : _situation == SosSituation.overwhelmed
                                  ? Padding(
                                      key: const ValueKey('overwhelmed'),
                                      padding:
                                          const EdgeInsets.only(bottom: 18),
                                      child: _buildOverwhelmedGuidanceNote(),
                                    )
                                  : const SizedBox.shrink(
                                      key: ValueKey('craving'),
                                    ),
                    ),

                    // 5. Optional 0-10 Craving Intensity Selector
                    if (_situation != SosSituation.unsafe) ...[
                      _buildIntensitySelector(),
                      const SizedBox(height: 22),
                    ],

                    // 6. Stacked Intervention Cards (Slow breathing, Surf the urge, Ground yourself)
                    Text(
                      _situation == SosSituation.unsafe
                          ? 'If you also want a calming tool right now:'
                          : "Let's get through the next few minutes.",
                      style: const TextStyle(
                        color: AppColors.primaryBlue,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 12),

                    ...orderedTypes.map((type) {
                      return _InterventionCard(
                        type: type,
                        isPrimaryRecommended: type == primaryType,
                        onTap: () => _openIntervention(type),
                      );
                    }),

                    if (_situation == SosSituation.alreadyUsed) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _showOptionalReflectionDialog,
                        icon: const Icon(Icons.edit_note_rounded, size: 20),
                        label: const Text(
                          'Log an optional reflection (after safety check)',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryBlue,
                          backgroundColor: AppColors.baseWhite,
                          side:
                              const BorderSide(color: AppColors.borderLightGray),
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverwhelmedGuidanceNote() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.cardSelectedBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.accentCyan.withValues(alpha: 0.45),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.spa_outlined,
            color: AppColors.primaryBlue,
            size: 22,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'You do not have to solve everything today. Grounding and slow breathing are prioritized first below.',
              style: TextStyle(
                color: AppColors.slateText,
                fontSize: 14,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlreadyUsedGuidanceCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardSelectedBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.accentCyan.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'There is no shame here. Your safety comes first.',
            style: TextStyle(
              color: AppColors.primaryBlue,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Quick safety check: Are you with someone safe, breathing comfortably, and physically steady right now?',
            style: TextStyle(
              color: AppColors.slateText,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _openUrgentHelp,
            icon: const Icon(
              Icons.health_and_safety_outlined,
              size: 18,
              color: AppColors.primaryBlue,
            ),
            label: const Text(
              'Check safety & urgent guidance',
              style: TextStyle(
                color: AppColors.primaryBlue,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.baseWhite,
              side: const BorderSide(color: AppColors.primaryBlue),
              minimumSize: const Size(0, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnsafePriorityCard(
    SobrietyProvider? sobriety,
    SosProvider? sos,
  ) {
    final verified =
        EmergencyService.resolveVerifiedEmergencyConfig(sobriety?.country);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardSelectedBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.35),
          width: 1.4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.shield_outlined,
                color: AppColors.primaryBlue,
                size: 24,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Immediate safety options',
                  style: TextStyle(
                    color: AppColors.primaryBlue,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            verified != null
                ? 'You can call ${verified.primaryNumber} (${verified.country}) or open urgent medical guidance immediately.'
                : 'No questions required. Open urgent help to verify your local emergency number and safety guidance immediately.',
            style: const TextStyle(
              color: AppColors.slateText,
              fontSize: 14.5,
              height: 1.42,
            ),
          ),
          const SizedBox(height: 14),
          if (verified != null) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final launcher =
                      sos?.deviceLauncher ?? const UrlDeviceActionLauncher();
                  final res = await launcher.callPhone(verified.primaryNumber);
                  if (mounted) showDeviceActionFeedback(context, res);
                },
                icon: const Icon(Icons.phone_outlined),
                label: Text(
                  'Call ${verified.primaryNumber} (${verified.country})',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15.5,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: AppColors.baseWhite,
                  minimumSize: const Size(double.infinity, 50),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _openUrgentHelp,
              icon: const Icon(Icons.health_and_safety_outlined, size: 19),
              label: const Text(
                'Urgent medical guidance',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: verified != null
                    ? AppColors.baseWhite
                    : AppColors.primaryBlue,
                foregroundColor: verified != null
                    ? AppColors.primaryBlue
                    : AppColors.baseWhite,
                minimumSize: const Size(double.infinity, 48),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: verified != null
                      ? const BorderSide(color: AppColors.primaryBlue)
                      : BorderSide.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntensitySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'How strong is it right now?',
                style: TextStyle(
                  color: AppColors.primaryBlue,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.baseWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderLightGray),
              ),
              child: const Text(
                'Optional',
                style: TextStyle(
                  color: AppColors.slateMuted,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 8,
          children: List.generate(11, (index) {
            final isSelected = _selectedIntensity == index;
            return Semantics(
              button: true,
              selected: isSelected,
              label: 'Craving intensity $index out of 10',
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _selectIntensity(index),
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryBlue
                          : AppColors.baseWhite,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primaryBlue
                            : AppColors.borderLightGray,
                        width: isSelected ? 1.8 : 1.2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$index',
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.baseWhite
                            : AppColors.primaryBlue,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                '0: Barely there.',
                style: TextStyle(
                  color: AppColors.slateMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                '10: Overwhelming.',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: AppColors.slateMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        if (_selectedIntensity != null) ...[
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _intensitySavedForCurrentValue
                  ? null
                  : _saveIntensityExplicitly,
              icon: Icon(
                _intensitySavedForCurrentValue
                    ? Icons.check_circle_outline_rounded
                    : Icons.bookmark_add_outlined,
                size: 18,
                color: AppColors.primaryBlue,
              ),
              label: Text(
                _intensitySavedForCurrentValue
                    ? 'Intensity ($_selectedIntensity/10) recorded'
                    : 'Save intensity check ($_selectedIntensity/10)',
                style: const TextStyle(
                  color: AppColors.primaryBlue,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPinnedUrgentHelpBar() {
    return SosUrgentHelpBottomBar(onPressed: _openUrgentHelp);
  }
}

class _InterventionCard extends StatelessWidget {
  final SosInterventionType type;
  final bool isPrimaryRecommended;
  final VoidCallback onTap;

  const _InterventionCard({
    required this.type,
    required this.isPrimaryRecommended,
    required this.onTap,
  });

  IconData get _icon {
    switch (type) {
      case SosInterventionType.slowBreathing:
        return Icons.air_rounded;
      case SosInterventionType.surfUrge:
        return Icons.waves_rounded;
      case SosInterventionType.grounding:
        return Icons.visibility_outlined;
      case SosInterventionType.trustedContact:
        return Icons.phone_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final surface = isPrimaryRecommended
        ? AppColors.cardSelectedBg
        : AppColors.baseWhite;
    final borderColor = isPrimaryRecommended
        ? AppColors.accentCyan
        : AppColors.borderLightGray;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1.4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080C3C60),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.accentCyan.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    _icon,
                    color: AppColors.primaryBlue,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        type.title,
                        style: const TextStyle(
                          color: AppColors.primaryBlue,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        type.description,
                        style: const TextStyle(
                          color: AppColors.slateText,
                          fontSize: 14,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                if (isPrimaryRecommended)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'Start',
                      style: TextStyle(
                        color: AppColors.baseWhite,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  )
                else
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.slateMuted,
                    size: 24,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
