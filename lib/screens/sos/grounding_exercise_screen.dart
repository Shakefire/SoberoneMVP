import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/sos_models.dart';
import '../../providers/sos_provider.dart';
import 'sos_shared_ui.dart';
import 'urgent_help_screen.dart';

class _SenseStep {
  final int count;
  final String sense;
  final String heading;
  final String detail;
  final IconData icon;

  const _SenseStep({
    required this.count,
    required this.sense,
    required this.heading,
    required this.detail,
    required this.icon,
  });
}

/// Interactive five-senses grounding exercise styled in SoberOne's light branding.
class GroundingExerciseScreen extends StatefulWidget {
  final int? optionalIntensity;

  const GroundingExerciseScreen({
    super.key,
    this.optionalIntensity,
  });

  @override
  State<GroundingExerciseScreen> createState() =>
      _GroundingExerciseScreenState();
}

class _GroundingExerciseScreenState extends State<GroundingExerciseScreen> {
  static const List<_SenseStep> _steps = [
    _SenseStep(
      count: 5,
      sense: 'See',
      heading: 'Notice 5 things you can see',
      detail:
          'Look around slowly—light on a wall, an object shape, colours, or textures in the room.',
      icon: Icons.visibility_outlined,
    ),
    _SenseStep(
      count: 4,
      sense: 'Feel',
      heading: 'Notice 4 things you can feel',
      detail:
          'Feet against the floor, fabric against your hands, the chair supporting your back, or temperature of the air.',
      icon: Icons.pan_tool_outlined,
    ),
    _SenseStep(
      count: 3,
      sense: 'Hear',
      heading: 'Notice 3 things you can hear',
      detail:
          'Listen for distant traffic, room hum, wind, your own breathing, or subtle background sounds.',
      icon: Icons.hearing_outlined,
    ),
    _SenseStep(
      count: 2,
      sense: 'Smell',
      heading: 'Notice 2 things you can smell',
      detail:
          'Notice soap, fresh air, coffee, fabric, or simply take two calm breaths through your nose.',
      icon: Icons.air_outlined,
    ),
    _SenseStep(
      count: 1,
      sense: 'Taste',
      heading: 'Notice 1 thing you can taste',
      detail:
          'Sip water if nearby, or notice the neutral taste in your mouth right now.',
      icon: Icons.water_drop_outlined,
    ),
  ];

  int _stepIndex = 0;
  final Map<int, int> _tappedChecks = {};
  bool _hasInteracted = false;

  void _completeOrAdvance() {
    setState(() => _hasInteracted = true);
    if (_stepIndex < _steps.length - 1) {
      setState(() => _stepIndex++);
    } else {
      maybeReadProvider<SosProvider>(context)?.recordInterventionOutcome(
        type: SosInterventionType.grounding,
        outcome: SosInterventionOutcome.completed,
        optionalIntensity: widget.optionalIntensity,
      );
      Navigator.of(context).pop();
    }
  }

  void _skipStep() {
    _completeOrAdvance();
  }

  Future<void> _handleExit() async {
    if (!_hasInteracted) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    final leave = await confirmLeaveActiveSosExercise(
      context,
      activityName: 'Ground yourself',
    );
    if (leave && mounted) {
      maybeReadProvider<SosProvider>(context)?.recordInterventionOutcome(
        type: SosInterventionType.grounding,
        outcome: SosInterventionOutcome.abandoned,
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_stepIndex];
    final currentChecked = _tappedChecks[_stepIndex] ?? 0;

    return PopScope(
      canPop: !_hasInteracted,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleExit();
      },
      child: Scaffold(
        backgroundColor: AppColors.softSurfaceGray,
        bottomNavigationBar: SosUrgentHelpBottomBar(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const UrgentHelpScreen()),
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SosCircularCloseButton(
                          tooltip: 'Exit grounding exercise',
                          onPressed: _handleExit,
                        ),
                        Text(
                          'Step ${_stepIndex + 1} of ${_steps.length}',
                          style: const TextStyle(
                            color: AppColors.slateMuted,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Ground yourself',
                      style: sosEditorialHeadingStyle(fontSize: 30),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Reconnect with what's around you using your five senses. Skip any step anytime.",
                      style: TextStyle(
                        color: AppColors.slateText,
                        fontSize: 15.5,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 18),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: (_stepIndex + 1) / _steps.length,
                        backgroundColor: AppColors.borderLightGray,
                        color: AppColors.primaryBlue,
                        minHeight: 7,
                      ),
                    ),
                    const SizedBox(height: 20),

                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      child: Container(
                        key: ValueKey(_stepIndex),
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: AppColors.baseWhite,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: AppColors.accentCyan.withValues(alpha: 0.45),
                            width: 1.4,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x0A0C3C60),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: AppColors.cardSelectedBg,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    step.icon,
                                    color: AppColors.primaryBlue,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  '${step.count} · ${step.sense}',
                                  style: const TextStyle(
                                    color: AppColors.accentCyan,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              step.heading,
                              style: const TextStyle(
                                color: AppColors.primaryBlue,
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              step.detail,
                              style: const TextStyle(
                                color: AppColors.slateText,
                                fontSize: 15,
                                height: 1.48,
                              ),
                            ),
                            const SizedBox(height: 18),

                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: List.generate(step.count, (idx) {
                                final checked = idx < currentChecked;
                                return InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () {
                                    setState(() {
                                      _hasInteracted = true;
                                      _tappedChecks[_stepIndex] =
                                          checked ? idx : idx + 1;
                                    });
                                  },
                                  child: Container(
                                    width: 48,
                                    height: 46,
                                    decoration: BoxDecoration(
                                      color: checked
                                          ? AppColors.primaryBlue
                                          : AppColors.softSurfaceGray,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: checked
                                            ? AppColors.primaryBlue
                                            : AppColors.borderLightGray,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      checked
                                          ? Icons.check_rounded
                                          : Icons.circle_outlined,
                                      size: 20,
                                      color: checked
                                          ? AppColors.baseWhite
                                          : AppColors.slateMuted,
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    ElevatedButton(
                      onPressed: _completeOrAdvance,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: AppColors.baseWhite,
                        minimumSize: const Size(double.infinity, 54),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: Text(
                        _stepIndex == _steps.length - 1
                            ? 'Finish grounding'
                            : 'Next sense',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (_stepIndex > 0) ...[
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => setState(() => _stepIndex--),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColors.baseWhite,
                                foregroundColor: AppColors.primaryBlue,
                                side: const BorderSide(
                                  color: AppColors.borderLightGray,
                                ),
                                minimumSize: const Size(0, 48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                              ),
                              child: const Text('Back'),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _skipStep,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.cardSelectedBg,
                              foregroundColor: AppColors.primaryBlue,
                              side: BorderSide(
                                color: AppColors.primaryBlue
                                    .withValues(alpha: 0.3),
                              ),
                              minimumSize: const Size(0, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            child: const Text('Skip this step'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
