import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/onboarding_provider.dart';
import '../../providers/sobriety_provider.dart';
import '../../screens/main_navigation_screen.dart';
import '../auth/login_screen.dart';
import '../auth/sign_up_screen.dart';
import 'widgets/onboarding_widgets.dart';
import 'steps/step0_substances.dart';
import 'steps/step1_goal.dart';
import 'steps/step2_frequency.dart';
import 'steps/step3_start_date.dart';
import 'steps/step4_life_goals.dart';
import 'steps/step5_support_style.dart';
import 'steps/step6_about_you.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  void _onSignIn(BuildContext context) {
    Navigator.of(context).push(LoginScreen.route());
  }

  void _onCreateAccount(BuildContext context) {
    Navigator.of(context).push(SignUpScreen.route());
  }

  void _onExploreGuest(BuildContext context) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (c2, a1, a2) => const MainNavigationScreen(),
        transitionsBuilder: (c2, animation, a2, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 280),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor =
        isDark ? AppColors.backgroundDark : AppColors.warmNeutralSurface;
    final headingColor =
        isDark ? AppColors.textPrimaryDark : AppColors.primaryBlue;
    final bodyColor =
        isDark ? AppColors.textSecondaryDark : AppColors.slateText;
    final primaryButtonColor =
        isDark ? AppColors.secondary : AppColors.primaryBlue;
    final secondaryButtonBg =
        isDark ? AppColors.surfaceDark : const Color(0xFFE7ECF0);
    final secondaryButtonFg =
        isDark ? AppColors.textPrimaryDark : AppColors.primaryBlue;
    final guestTextColor =
        isDark ? AppColors.accentCyan : AppColors.primaryBlue;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            const verticalPadding = 24.0;
            final minBodyHeight =
                (constraints.maxHeight - verticalPadding * 2)
                    .clamp(0.0, double.infinity);

            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: verticalPadding,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minBodyHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Prominent existing SoberOne logo (no decorative box or shadow)
                        Image.asset(
                          'assets/images/icon.png',
                          width: 84,
                          height: 84,
                          fit: BoxFit.contain,
                          semanticLabel: 'SoberOne logo',
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'SOBERONE',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: headingColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 3.0,
                          ),
                        ),

                        const SizedBox(height: 36),

                        // Main Heading (36px, bold, strong contrast)
                        Text(
                          'A better day starts here.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.displayLarge?.copyWith(
                            color: headingColor,
                            fontSize: 36,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.9,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Supporting Copy (18px, comfortable line height)
                        Text(
                          'Support for your recovery, one step at a time.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: bodyColor,
                            fontSize: 18,
                            height: 1.45,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 44),

                        // 1. Primary CTA — Sign in (solid deep brand colour)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => _onSignIn(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryButtonColor,
                              foregroundColor: AppColors.baseWhite,
                              minimumSize: const Size(double.infinity, 58),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 16,
                              ),
                              elevation: 0,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              'Sign in',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: AppColors.baseWhite,
                                fontSize: 16.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // 2. Secondary CTA — Create account (soft contrasting brand surface)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => _onCreateAccount(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: secondaryButtonBg,
                              foregroundColor: secondaryButtonFg,
                              minimumSize: const Size(double.infinity, 58),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 16,
                              ),
                              elevation: 0,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              'Create account',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: secondaryButtonFg,
                                fontSize: 16.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // 3. Third action — Explore without an account (simple text action)
                        TextButton(
                          onPressed: () => _onExploreGuest(context),
                          style: TextButton.styleFrom(
                            foregroundColor: guestTextColor,
                            minimumSize: const Size(double.infinity, 48),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Explore without an account',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: guestTextColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The 7-step onboarding flow with Segmented Progress Bar and Shared X-Axis Transitions.
class OnboardingFlowScreen extends StatelessWidget {
  const OnboardingFlowScreen({super.key});

  void _navigateToHome(BuildContext context) {
    final onboarding = context.read<OnboardingProvider>().state;
    try {
      final sobriety = context.read<SobrietyProvider>();
      final startDate =
          onboarding.startWhen == StartWhen.chooseDate &&
                  onboarding.customStartDate != null
              ? onboarding.customStartDate!
              : DateTime.now();
      final reasons = onboarding.lifeGoals.map((g) => g.label).toList();
      sobriety.applyOnboardingSetup(
        substances: onboarding.selectedSubstances,
        startDate: startDate,
        reasons: reasons,
        country: onboarding.country,
      );
    } on ProviderNotFoundException {
      // Standalone test mounts without SobrietyProvider.
    }

    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (c2, a1, a2) => const MainNavigationScreen(),
        transitionsBuilder: (c2, animation, a2, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 350),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OnboardingProvider>();
    final step = provider.currentStep;
    final isForward = provider.isMovingForward;

    return Theme(
      data: AppTheme.lightTheme,
      child: Scaffold(
        backgroundColor: AppColors.softSurfaceGray,
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation Bar with Back Button and Segmented Progress Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                children: [
                  if (step > 0)
                    OnboardingBackButton(
                      onTap: () => provider.previousStep(),
                    )
                  else
                    const SizedBox(width: 40, height: 40),
                  const SizedBox(width: 14),
                  Expanded(
                    child: SegmentedProgressBar(
                      totalSegments: OnboardingProvider.totalSteps,
                      currentSegment: step,
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Symmetric empty spacer to balance the back button
                  const SizedBox(width: 40, height: 40),
                ],
              ),
            ),

            // Question Content with Shared X-Axis Transition
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    transitionBuilder: (child, animation) {
                      // Shared X-Axis transition:
                      // Forward: new enters from right (+0.08), old exits to left (-0.08)
                      // Backward: new enters from left (-0.08), old exits to right (+0.08)
                      final offsetBegin = isForward
                          ? const Offset(0.08, 0.0)
                          : const Offset(-0.08, 0.0);

                      final curvedAnimation = CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      );

                      return SlideTransition(
                        position: Tween<Offset>(
                          begin: offsetBegin,
                          end: Offset.zero,
                        ).animate(curvedAnimation),
                        child: FadeTransition(
                          opacity: curvedAnimation,
                          child: child,
                        ),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey<int>(step),
                      child: _buildStepContent(
                        context,
                        step,
                        () => _navigateToHome(context),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildStepContent(
      BuildContext context, int step, VoidCallback onComplete) {
    switch (step) {
      case 0:
        return const SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 12, 24, 36),
          child: Step0Substances(),
        );
      case 1:
        return const Step1Goal();
      case 2:
        return const Step2Frequency();
      case 3:
        return const Step3StartDate();
      case 4:
        return const SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 12, 24, 36),
          child: Step4LifeGoals(),
        );
      case 5:
        return const Step5SupportStyle();
      case 6:
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
          child: Step6AboutYou(onComplete: onComplete),
        );
      default:
        return const Step0Substances();
    }
  }
}
