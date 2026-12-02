import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../models/sos_models.dart';
import '../../providers/settings_provider.dart';
import '../../providers/sos_provider.dart';
import '../settings/settings_widgets.dart';
import 'sos_shared_ui.dart';
import 'urgent_help_screen.dart';

enum _BreathPhase { inhale, exhale }

enum _BreathingStage { active, completed }

/// Redesigned Slow Breathing flow (During + After completion views) matching
/// the reference layouts using SoberOne's light branding, smooth animations,
/// configurable duration, and reduced-motion support.
class SlowBreathingScreen extends StatefulWidget {
  final int? optionalIntensity;

  const SlowBreathingScreen({
    super.key,
    this.optionalIntensity,
  });

  @override
  State<SlowBreathingScreen> createState() => _SlowBreathingScreenState();
}

class _SlowBreathingScreenState extends State<SlowBreathingScreen>
    with SingleTickerProviderStateMixin {
  static const int _inhaleSeconds = 4;
  static const int _exhaleSeconds = 6;
  static const List<int> _durations = [1, 2, 3, 5];

  late final AnimationController _orbController;
  Timer? _ticker;

  _BreathingStage _stage = _BreathingStage.active;
  int _selectedMinutes = 2;
  late int _remainingTotalSeconds;
  _BreathPhase _phase = _BreathPhase.inhale;
  int _phaseSecondsLeft = _inhaleSeconds;
  bool _isRunning = true;
  bool _reduceMotion = false;
  bool _initializedAnimation = false;
  int? _postIntensity;

  @override
  void initState() {
    super.initState();
    _remainingTotalSeconds = _selectedMinutes * 60;
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: _inhaleSeconds),
      value: 0.25,
    );
    _startTicker();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (!_initializedAnimation) {
      _initializedAnimation = true;
      if (!_reduceMotion && _isRunning) {
        _animateForCurrentPhase();
      }
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _orbController.dispose();
    super.dispose();
  }

  void _triggerSoftHaptic() {
    final enabled = maybeReadSettingsProvider<SettingsProvider>(context)
            ?.hapticFeedbackEnabled ??
        true;
    if (!enabled) return;
    try {
      HapticFeedback.selectionClick();
    } catch (_) {}
  }

  void _cycleDuration() {
    final nextIdx =
        (_durations.indexOf(_selectedMinutes) + 1) % _durations.length;
    final mins = _durations[nextIdx];
    setState(() {
      _selectedMinutes = mins;
      _remainingTotalSeconds = mins * 60;
      _phase = _BreathPhase.inhale;
      _phaseSecondsLeft = _inhaleSeconds;
      _orbController.value = 0.25;
      if (_isRunning && !_reduceMotion) {
        _animateForCurrentPhase();
      }
    });
  }

  void _animateForCurrentPhase() {
    if (_phase == _BreathPhase.inhale) {
      _orbController.duration =
          Duration(seconds: _phaseSecondsLeft.clamp(1, _inhaleSeconds));
      _orbController.forward();
    } else {
      _orbController.duration =
          Duration(seconds: _phaseSecondsLeft.clamp(1, _exhaleSeconds));
      _orbController.reverse();
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_isRunning || _stage != _BreathingStage.active) return;

      setState(() {
        if (_remainingTotalSeconds > 0) {
          _remainingTotalSeconds--;
        }
        if (_remainingTotalSeconds <= 0) {
          _enterCompletionStage();
          return;
        }

        if (_phaseSecondsLeft > 1) {
          _phaseSecondsLeft--;
        } else {
          if (_phase == _BreathPhase.inhale) {
            _phase = _BreathPhase.exhale;
            _phaseSecondsLeft = _exhaleSeconds;
          } else {
            _phase = _BreathPhase.inhale;
            _phaseSecondsLeft = _inhaleSeconds;
          }
          _triggerSoftHaptic();
          if (!_reduceMotion) {
            _animateForCurrentPhase();
          }
        }
      });
    });
  }

  void _togglePauseResume() {
    if (_isRunning) {
      _ticker?.cancel();
      _orbController.stop();
      setState(() => _isRunning = false);
    } else {
      setState(() => _isRunning = true);
      if (!_reduceMotion) {
        _animateForCurrentPhase();
      }
      _startTicker();
    }
  }

  void _enterCompletionStage() {
    _ticker?.cancel();
    _orbController.stop();
    setState(() {
      _isRunning = false;
      _stage = _BreathingStage.completed;
    });
  }

  void _commitAndClose() {
    maybeReadProvider<SosProvider>(context)?.recordInterventionOutcome(
      type: SosInterventionType.slowBreathing,
      outcome: SosInterventionOutcome.completed,
      optionalIntensity: _postIntensity ?? widget.optionalIntensity,
    );
    Navigator.of(context).pop();
  }

  Future<void> _handleExit() async {
    if (_stage == _BreathingStage.completed) {
      _commitAndClose();
      return;
    }
    final shouldLeave = await confirmLeaveActiveSosExercise(
      context,
      activityName: 'Slow breathing',
    );
    if (shouldLeave && mounted) {
      _ticker?.cancel();
      maybeReadProvider<SosProvider>(context)?.recordInterventionOutcome(
        type: SosInterventionType.slowBreathing,
        outcome: SosInterventionOutcome.abandoned,
      );
      Navigator.of(context).pop();
    }
  }

  String _formatClock(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  String _durationWord(int mins) {
    switch (mins) {
      case 1:
        return 'One minute';
      case 2:
        return 'Two minutes';
      case 3:
        return 'Three minutes';
      case 5:
        return 'Five minutes';
      default:
        return '$mins minutes';
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _stage == _BreathingStage.completed,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleExit();
      },
      child: AnimatedSwitcher(
        duration: _reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 360),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: _stage == _BreathingStage.active
            ? _buildActiveView(context)
            : _buildCompletedView(context),
      ),
    );
  }

  Widget _buildActiveView(BuildContext context) {
    final totalSecs = _selectedMinutes * 60;
    final progress = totalSecs <= 0
        ? 0.0
        : ((totalSecs - _remainingTotalSeconds) / totalSecs).clamp(0.0, 1.0);
    final phaseLabel =
        _phase == _BreathPhase.inhale ? 'Breathe in' : 'Breathe out';

    return Scaffold(
      key: const ValueKey('breathing_active'),
      backgroundColor: AppColors.softSurfaceGray,
      bottomNavigationBar: _buildUrgentHelpBottomBar(context),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top bar anchored flush at top
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Row(
                    children: [
                      SosCircularCloseButton(
                        tooltip: 'Exit breathing exercise',
                        onPressed: _handleExit,
                      ),
                      const Expanded(
                        child: Text(
                          'Slow breathing',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.primaryBlue,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: _cycleDuration,
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.baseWhite,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppColors.borderLightGray,
                            ),
                          ),
                          child: Text(
                            '$_selectedMinutes min',
                            style: const TextStyle(
                              color: AppColors.primaryBlue,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Vertically centered breathing orb + controls, scrollable on small screens
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - 24)
                            .clamp(0.0, double.infinity),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: IntrinsicHeight(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Spacer(),

                                // Concentric ring + soft luminous brand cyan-blue sphere
                                Center(
                                  child: SizedBox(
                                    width: 236,
                                    height: 236,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Container(
                                          width: 230,
                                          height: 230,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: AppColors.borderLightGray,
                                              width: 1.4,
                                            ),
                                          ),
                                        ),
                                        if (_reduceMotion)
                                          Container(
                                            width: 158,
                                            height: 158,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: const RadialGradient(
                                                center: Alignment(-0.2, -0.25),
                                                radius: 0.85,
                                                colors: [
                                                  Color(0xFFA6F2FC),
                                                  AppColors.accentCyan,
                                                  AppColors.primaryBlue,
                                                ],
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: AppColors.accentCyan
                                                      .withValues(alpha: 0.25),
                                                  blurRadius: 24,
                                                ),
                                              ],
                                            ),
                                          )
                                        else
                                          AnimatedBuilder(
                                            animation: _orbController,
                                            builder: (ctx, _) {
                                              final orbCurve = Curves
                                                  .easeInOutSine
                                                  .transform(
                                                      _orbController.value);
                                              final orbSize =
                                                  118.0 + (orbCurve * 84.0);
                                              return Container(
                                                width: orbSize,
                                                height: orbSize,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  gradient:
                                                      const RadialGradient(
                                                    center:
                                                        Alignment(-0.2, -0.25),
                                                    radius: 0.85,
                                                    colors: [
                                                      Color(0xFFA6F2FC),
                                                      AppColors.accentCyan,
                                                      AppColors.primaryBlue,
                                                    ],
                                                  ),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: AppColors
                                                          .accentCyan
                                                          .withValues(
                                                        alpha: 0.20 +
                                                            (orbCurve * 0.22),
                                                      ),
                                                      blurRadius:
                                                          24 + (orbCurve * 12),
                                                      spreadRadius: 2,
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 22),

                                // Editorial serif breathing cue ("Breathe in" / "Breathe out")
                                AnimatedSwitcher(
                                  duration: _reduceMotion
                                      ? Duration.zero
                                      : const Duration(milliseconds: 280),
                                  child: Text(
                                    _isRunning ? phaseLabel : 'Paused',
                                    key: ValueKey(
                                        _isRunning ? phaseLabel : 'paused'),
                                    textAlign: TextAlign.center,
                                    style: sosEditorialHeadingStyle(
                                        fontSize: 34),
                                  ),
                                ),
                                const SizedBox(height: 18),

                                // Thin progress bar & remaining time ("X:XX left")
                                Center(
                                  child: SizedBox(
                                    width: 210,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 6,
                                        backgroundColor:
                                            AppColors.borderLightGray,
                                        color: AppColors.primaryBlue,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${_formatClock(_remainingTotalSeconds)} left',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.slateMuted,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                const SizedBox(height: 20),
                                const Spacer(),

                                // Side-by-side rounded pill buttons: "Pause" / "Resume" & "I'm done"
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: _togglePauseResume,
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor: AppColors.baseWhite,
                                          foregroundColor:
                                              AppColors.primaryBlue,
                                          side: const BorderSide(
                                            color: AppColors.borderLightGray,
                                            width: 1.4,
                                          ),
                                          minimumSize: const Size(0, 54),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(28),
                                          ),
                                        ),
                                        child: Text(
                                          _isRunning ? 'Pause' : 'Resume',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: _enterCompletionStage,
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.cardSelectedBg,
                                          foregroundColor:
                                              AppColors.primaryBlue,
                                          side: BorderSide(
                                            color: AppColors.primaryBlue
                                                .withValues(alpha: 0.3),
                                            width: 1.4,
                                          ),
                                          minimumSize: const Size(0, 54),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(28),
                                          ),
                                        ),
                                        child: const Text(
                                          "I'm done",
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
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
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedView(BuildContext context) {
    final sos = maybeWatchProvider<SosProvider>(context);
    final priorCount =
        sos?.completedCountFor(SosInterventionType.slowBreathing) ?? 0;
    final sessionCount = priorCount + 1;
    final beforeLabel = widget.optionalIntensity != null
        ? '${widget.optionalIntensity}'
        : '—';
    final nowLabel = _postIntensity != null ? '$_postIntensity' : '—';

    return Scaffold(
      key: const ValueKey('breathing_completed'),
      bottomNavigationBar: _buildUrgentHelpBottomBar(context),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.softSurfaceGray,
              Color(0xFFF0F8FB),
              Color(0xFFE0F4F8),
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SosCircularCloseButton(
                        tooltip: 'Close breathing summary',
                        onPressed: _commitAndClose,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'You rode it out.',
                      style: sosEditorialHeadingStyle(fontSize: 34),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_durationWord(_selectedMinutes)}, one breath at a time.',
                      style: const TextStyle(
                        color: AppColors.slateText,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Before > Now score comparison
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Column(
                          children: [
                            Text(
                              beforeLabel,
                              style: GoogleFonts.lora(
                                fontSize: 44,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryBlue,
                                height: 1.0,
                              ).copyWith(
                                fontFamilyFallback: const ['Georgia', 'serif'],
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'before',
                              style: TextStyle(
                                color: AppColors.slateMuted,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 24),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.accentCyan,
                          size: 32,
                        ),
                        const SizedBox(width: 24),
                        Column(
                          children: [
                            AnimatedSwitcher(
                              duration: _reduceMotion
                                  ? Duration.zero
                                  : const Duration(milliseconds: 220),
                              child: Text(
                                nowLabel,
                                key: ValueKey(nowLabel),
                                style: GoogleFonts.lora(
                                  fontSize: 44,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryBlue,
                                  height: 1.0,
                                ).copyWith(
                                  fontFamilyFallback: const ['Georgia', 'serif'],
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'now',
                              style: TextStyle(
                                color: AppColors.slateMuted,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Optional "now" rating selector
                    const Text(
                      'How strong is it now? (Optional)',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.slateMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: List.generate(11, (idx) {
                          final selected = _postIntensity == idx;
                          return InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => setState(() {
                              _postIntensity = selected ? null : idx;
                            }),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primaryBlue
                                    : AppColors.baseWhite,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primaryBlue
                                      : AppColors.borderLightGray,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '$idx',
                                style: TextStyle(
                                  color: selected
                                      ? AppColors.baseWhite
                                      : AppColors.primaryBlue,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Insight Box Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.baseWhite,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.accentCyan.withValues(alpha: 0.45),
                          width: 1.2,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0A0C3C60),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            color: AppColors.slateText,
                            fontSize: 15,
                            height: 1.45,
                          ),
                          children: [
                            const TextSpan(
                              text: 'Slow breathing ',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                            TextSpan(
                              text:
                                  "has helped you through $sessionCount ${sessionCount == 1 ? 'craving' : 'cravings'}. We'll keep it at the top of your list.",
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // 1. Primary Blue CTA: "Save & close"
                    ElevatedButton(
                      onPressed: _commitAndClose,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: AppColors.baseWhite,
                        minimumSize: const Size(double.infinity, 56),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: const Text(
                        'Save & close',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 2. Soft Brand Surface CTA: "Still strong, try another tool"
                    OutlinedButton(
                      onPressed: _commitAndClose,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.cardSelectedBg,
                        foregroundColor: AppColors.primaryBlue,
                        side: BorderSide(
                          color: AppColors.primaryBlue.withValues(alpha: 0.25),
                          width: 1.3,
                        ),
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: const Text(
                        'Still strong, try another tool',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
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

  Widget _buildUrgentHelpBottomBar(BuildContext context) {
    return SosUrgentHelpBottomBar(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const UrgentHelpScreen()),
      ),
    );
  }
}
