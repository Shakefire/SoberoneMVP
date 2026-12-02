import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

/// Animated semicircular sobriety progress gauge matching the Quit Mode design.
///
/// Draws a faint dotted semicircular guide, a subtle warm dome background,
/// an animated orange progress stroke, and a glowing circular endpoint dot
/// that settles into a gentle breathing pulse unless reduced motion is enabled.
class SobrietyArcGauge extends StatefulWidget {
  final double progress;
  final int days;
  final String subtitle;

  const SobrietyArcGauge({
    super.key,
    required this.progress,
    required this.days,
    required this.subtitle,
  });

  @override
  State<SobrietyArcGauge> createState() => _SobrietyArcGaugeState();
}

class _SobrietyArcGaugeState extends State<SobrietyArcGauge>
    with TickerProviderStateMixin {
  late final AnimationController _drawController;
  late final AnimationController _pulseController;
  late Animation<double> _arcAnimation;
  bool _hasStartedInitial = false;
  bool _reduceMotion = false;

  double _effectiveTarget(double raw) {
    final clamped = raw.clamp(0.0, 1.0);
    if (widget.days >= 1 && clamped < 0.06) {
      return 0.06;
    }
    return clamped;
  }

  @override
  void initState() {
    super.initState();
    _drawController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _arcAnimation = Tween<double>(
      begin: 0.0,
      end: _effectiveTarget(widget.progress),
    ).animate(
      CurvedAnimation(
        parent: _drawController,
        curve: Curves.easeOutCubic,
      ),
    );

    _drawController.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_reduceMotion && mounted) {
        if (!_pulseController.isAnimating) {
          _pulseController.repeat(reverse: true);
        }
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    _reduceMotion = disableAnimations;

    if (!_hasStartedInitial) {
      _hasStartedInitial = true;
      if (_reduceMotion) {
        _drawController.value = 1.0;
        _pulseController.stop();
      } else {
        _drawController.forward(from: 0.0);
      }
    } else if (_reduceMotion) {
      _drawController.value = 1.0;
      _pulseController.stop();
      _pulseController.value = 0.0;
    } else if (_drawController.isCompleted && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant SobrietyArcGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldTarget = _effectiveTarget(oldWidget.progress);
    final newTarget = _effectiveTarget(widget.progress);

    // Ignore sub-0.5% ticks from the 1-second sobriety timer so ordinary
    // rebuilds never restart the draw animation.
    if ((newTarget - oldTarget).abs() >= 0.005 ||
        oldWidget.days != widget.days) {
      final currentRendered = _arcAnimation.value;
      _arcAnimation = Tween<double>(
        begin: currentRendered,
        end: newTarget,
      ).animate(
        CurvedAnimation(
          parent: _drawController,
          curve: Curves.easeOutCubic,
        ),
      );
      if (_reduceMotion) {
        _drawController.value = 1.0;
      } else if ((newTarget - oldTarget).abs() >= 0.005) {
        _pulseController.stop();
        _drawController.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _drawController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final gaugeWidth = (screenWidth - 40).clamp(240.0, 340.0);
    final arcRadius = gaugeWidth * 0.43;
    final gaugeHeight = arcRadius + 30;
    final dayFontSize = screenWidth < 360 ? 58.0 : 68.0;
    final effectiveProgress = _effectiveTarget(widget.progress);

    final dayText = '${widget.days}';
    final labelText = widget.subtitle;

    return Semantics(
      label:
          '${widget.days} ${widget.subtitle}. ${(widget.progress * 100).round()} percent toward next milestone.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: gaugeWidth,
            height: gaugeHeight,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: AnimatedBuilder(
                      animation:
                          Listenable.merge([_drawController, _pulseController]),
                      builder: (context, _) {
                        return CustomPaint(
                          painter: _SobrietyArcPainter(
                            progress: _reduceMotion
                                ? effectiveProgress
                                : _arcAnimation.value,
                            pulseValue:
                                _reduceMotion ? 0.0 : _pulseController.value,
                            arcRadius: arcRadius,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: AnimatedSwitcher(
                    duration: _reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 280),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.92, end: 1.0).animate(anim),
                        child: child,
                      ),
                    ),
                    child: Text(
                      dayText,
                      key: ValueKey(dayText),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.lora(
                        fontSize: dayFontSize,
                        fontWeight: FontWeight.w700,
                        height: 1.0,
                        letterSpacing: -1.5,
                        color: AppColors.quitDarkInk,
                      ).copyWith(
                        fontFamilyFallback: const [
                          'Georgia',
                          'Times New Roman',
                          'serif',
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: _reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 240),
            child: Text(
              labelText,
              key: ValueKey(labelText),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.quitSecondaryInk,
                letterSpacing: -0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SobrietyArcPainter extends CustomPainter {
  final double progress;
  final double pulseValue;
  final double arcRadius;

  const _SobrietyArcPainter({
    required this.progress,
    required this.pulseValue,
    required this.arcRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 8);
    final arcRect = Rect.fromCircle(center: center, radius: arcRadius);

    // 1. Subtle warm dome tint inside the semicircle
    final domePath = Path()
      ..addArc(arcRect, math.pi, math.pi)
      ..close();
    final domePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, 0.35),
        radius: 0.95,
        colors: [
          AppColors.quitDomeTint.withValues(alpha: 0.55),
          AppColors.quitDomeTint.withValues(alpha: 0.95),
        ],
      ).createShader(arcRect);
    canvas.drawPath(domePath, domePaint);

    // Subtle horizontal horizon rule at base of semicircle
    final horizonPaint = Paint()
      ..color = AppColors.quitBorderWarm.withValues(alpha: 0.7)
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(0, center.dy),
      Offset(size.width, center.dy),
      horizonPaint,
    );

    // 2. Faint dotted semicircular guide slightly outside the main stroke
    final guideRadius = arcRadius + 10;
    final dotPaint = Paint()
      ..color = AppColors.quitMutedText.withValues(alpha: 0.28)
      ..style = PaintingStyle.fill;
    const int dotCount = 38;
    for (int i = 0; i <= dotCount; i++) {
      final angle = math.pi + (math.pi * i / dotCount);
      final dx = center.dx + guideRadius * math.cos(angle);
      final dy = center.dy + guideRadius * math.sin(angle);
      canvas.drawCircle(Offset(dx, dy), 1.15, dotPaint);
    }

    // 3. Orange progress arc stroke
    final clampedProgress = progress.clamp(0.0, 1.0);
    if (clampedProgress > 0.002) {
      final arcPaint = Paint()
        ..color = AppColors.quitOrange
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        arcRect,
        math.pi,
        math.pi * clampedProgress,
        false,
        arcPaint,
      );
    }

    // 4. Glowing circular indicator at endpoint (with gentle breathing pulse)
    final endpointAngle = math.pi + (math.pi * clampedProgress);
    final endpoint = Offset(
      center.dx + arcRadius * math.cos(endpointAngle),
      center.dy + arcRadius * math.sin(endpointAngle),
    );

    final glowAlpha = 0.30 + (0.18 * pulseValue);
    final glowRadius = 15.0 + (4.0 * pulseValue);
    final glowPaint = Paint()
      ..color = AppColors.quitOrange.withValues(alpha: glowAlpha)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);
    canvas.drawCircle(endpoint, glowRadius, glowPaint);

    final ringPaint = Paint()
      ..color = AppColors.quitOrange
      ..style = PaintingStyle.fill;
    canvas.drawCircle(endpoint, 10.5, ringPaint);

    final innerDotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(endpoint, 6.0, innerDotPaint);
  }

  @override
  bool shouldRepaint(covariant _SobrietyArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.pulseValue != pulseValue ||
        oldDelegate.arcRadius != arcRadius;
  }
}
