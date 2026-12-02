import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/sos_models.dart';
import '../../providers/sos_provider.dart';
import 'sos_shared_ui.dart';
import 'urgent_help_screen.dart';

class _UrgeStage {
  final String title;
  final String prompt;
  final String guidance;

  const _UrgeStage({
    required this.title,
    required this.prompt,
    required this.guidance,
  });
}

/// Guided urge-surfing mindfulness activity styled in SoberOne's light branding.
class SurfTheUrgeScreen extends StatefulWidget {
  final int? optionalIntensity;

  const SurfTheUrgeScreen({
    super.key,
    this.optionalIntensity,
  });

  @override
  State<SurfTheUrgeScreen> createState() => _SurfTheUrgeScreenState();
}

class _SurfTheUrgeScreenState extends State<SurfTheUrgeScreen> {
  static const List<_UrgeStage> _stages = [
    _UrgeStage(
      title: '1. Notice without fighting',
      prompt: 'Where do you feel this urge right now?',
      guidance:
          'Instead of pushing the urge away or obeying it, simply notice it like watching a wave gather out at sea.',
    ),
    _UrgeStage(
      title: '2. Name physical sensations',
      prompt: 'Check chest, throat, stomach, or shoulders.',
      guidance:
          'Cravings show up as body sensations—tightness, warmth, restlessness, or racing thoughts. They are sensations, not orders.',
    ),
    _UrgeStage(
      title: '3. Ride the crest with breath',
      prompt: 'Let one slow breath surround that sensation.',
      guidance:
          'You do not have to force the wave down. Your job is just to keep your balance while the wave moves.',
    ),
    _UrgeStage(
      title: '4. Observe what changes',
      prompt: 'Does the intensity stay identical, soften, or shift?',
      guidance:
          'Even if a craving lingers for a while, watching it moment by moment proves you can feel discomfort without acting.',
    ),
    _UrgeStage(
      title: '5. Choose your next steady action',
      prompt: 'What is one small safe thing for the next 5 minutes?',
      guidance:
          'Drink water, change rooms, or stay right here a moment longer.',
    ),
  ];

  Timer? _timer;
  int _selectedMinutes = 4;
  late int _remainingSeconds;
  int _stageIndex = 0;
  bool _isRunning = false;
  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _selectedMinutes * 60;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _selectMinutes(int mins) {
    if (_isRunning) return;
    setState(() {
      _selectedMinutes = mins;
      _remainingSeconds = mins * 60;
    });
  }

  void _startOrResume() {
    setState(() {
      _isRunning = true;
      _hasStarted = true;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_isRunning) return;
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
          final total = _selectedMinutes * 60;
          final progress =
              ((total - _remainingSeconds) / total).clamp(0.0, 0.999);
          final autoStage = (progress * _stages.length).floor();
          if (autoStage > _stageIndex && autoStage < _stages.length) {
            _stageIndex = autoStage;
          }
        } else {
          _isRunning = false;
          _timer?.cancel();
        }
      });
    });
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _finish() {
    _timer?.cancel();
    maybeReadProvider<SosProvider>(context)?.recordInterventionOutcome(
      type: SosInterventionType.surfUrge,
      outcome: SosInterventionOutcome.completed,
      optionalIntensity: widget.optionalIntensity,
    );
    Navigator.of(context).pop();
  }

  Future<void> _handleExit() async {
    if (!_hasStarted) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    final leave = await confirmLeaveActiveSosExercise(
      context,
      activityName: 'Surf the urge',
    );
    if (leave && mounted) {
      _timer?.cancel();
      maybeReadProvider<SosProvider>(context)?.recordInterventionOutcome(
        type: SosInterventionType.surfUrge,
        outcome: SosInterventionOutcome.abandoned,
      );
      Navigator.of(context).pop();
    }
  }

  String _formatClock(int secs) {
    final m = secs ~/ 60;
    final s = secs % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final stage = _stages[_stageIndex];
    final total = _selectedMinutes * 60;
    final progress = total <= 0
        ? 0.0
        : ((total - _remainingSeconds) / total).clamp(0.0, 1.0);

    return PopScope(
      canPop: !_hasStarted,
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
                          tooltip: 'Exit urge surfing',
                          onPressed: _handleExit,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.baseWhite,
                            borderRadius: BorderRadius.circular(18),
                            border:
                                Border.all(color: AppColors.borderLightGray),
                          ),
                          child: Text(
                            _formatClock(_remainingSeconds),
                            style: const TextStyle(
                              color: AppColors.primaryBlue,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Surf the urge',
                      style: sosEditorialHeadingStyle(fontSize: 30),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Observe the craving rise and shift without needing to act on it.',
                      style: TextStyle(
                        color: AppColors.slateText,
                        fontSize: 15.5,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [2, 4, 6].map((mins) {
                        final selected = _selectedMinutes == mins;
                        return ChoiceChip(
                          label: Text('$mins min'),
                          selected: selected,
                          onSelected:
                              _isRunning ? null : (_) => _selectMinutes(mins),
                          backgroundColor: AppColors.baseWhite,
                          selectedColor: AppColors.primaryBlue,
                          disabledColor: AppColors.baseWhite,
                          side: BorderSide(
                            color: selected
                                ? AppColors.primaryBlue
                                : AppColors.borderLightGray,
                          ),
                          labelStyle: TextStyle(
                            color: selected
                                ? AppColors.baseWhite
                                : AppColors.primaryBlue,
                            fontWeight: FontWeight.w700,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: AppColors.borderLightGray,
                        color: AppColors.primaryBlue,
                        minHeight: 7,
                      ),
                    ),
                    const SizedBox(height: 20),

                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      child: Container(
                        key: ValueKey(_stageIndex),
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
                            const Icon(
                              Icons.waves_rounded,
                              color: AppColors.accentCyan,
                              size: 28,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              stage.title,
                              style: const TextStyle(
                                color: AppColors.accentCyan,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              stage.prompt,
                              style: const TextStyle(
                                color: AppColors.primaryBlue,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              stage.guidance,
                              style: const TextStyle(
                                color: AppColors.slateText,
                                fontSize: 15,
                                height: 1.48,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: TextButton(
                                    onPressed: _stageIndex > 0
                                        ? () => setState(() => _stageIndex--)
                                        : null,
                                    child: const Text('Previous'),
                                  ),
                                ),
                                Flexible(
                                  child: TextButton(
                                    onPressed: _stageIndex < _stages.length - 1
                                        ? () => setState(() => _stageIndex++)
                                        : null,
                                    child: const Text(
                                      'Next prompt',
                                      style: TextStyle(
                                        color: AppColors.primaryBlue,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    ElevatedButton.icon(
                      onPressed: _isRunning ? _pause : _startOrResume,
                      icon: Icon(
                        _isRunning
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(
                        _isRunning
                            ? 'Pause'
                            : (_hasStarted ? 'Resume' : 'Start timed session'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: AppColors.baseWhite,
                        minimumSize: const Size(double.infinity, 54),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _finish,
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
                            child: const Text(
                              'Finish',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _handleExit,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.baseWhite,
                              foregroundColor: AppColors.slateMuted,
                              side: const BorderSide(
                                color: AppColors.borderLightGray,
                              ),
                              minimumSize: const Size(0, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            child: const Text(
                              'Exit',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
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
