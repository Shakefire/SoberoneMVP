import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/check_in.dart';
import '../../providers/check_in_provider.dart';
import '../../providers/onboarding_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/sobriety_provider.dart';
import '../profile/profile_screen.dart';
import '../progress/progress_screen.dart';
import '../settings/settings_widgets.dart';
import '../tracker/check_in_screen.dart';
import 'widgets/sobriety_arc_gauge.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onOpenTodayTab;

  const HomeScreen({super.key, this.onOpenTodayTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  bool _startedEntrance = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (!_startedEntrance) {
      _startedEntrance = true;
      if (_reduceMotion) {
        _entranceController.value = 1.0;
      } else {
        _entranceController.forward();
      }
    } else if (_reduceMotion && _entranceController.value != 1.0) {
      _entranceController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  Widget _staggeredReveal({
    required double start,
    required double end,
    required Widget child,
  }) {
    if (_reduceMotion) return child;
    final curve = CurvedAnimation(
      parent: _entranceController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.045),
          end: Offset.zero,
        ).animate(curve),
        child: child,
      ),
    );
  }

  String _timeOfDayPeriod(DateTime now) {
    final hour = now.hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }

  String _buildGreeting(String userName, DateTime now) {
    final period = _timeOfDayPeriod(now).toLowerCase();
    final trimmed = userName.trim();
    if (trimmed.isEmpty) {
      return 'Good $period';
    }
    return 'Good $period, $trimmed';
  }

  @override
  Widget build(BuildContext context) {
    final sobriety = context.watch<SobrietyProvider>();
    final checkInProvider = context.watch<CheckInProvider>();
    final profile = sobriety.profile;
    final milestoneInfo = sobriety.milestoneProgressInfo;
    final todayEntry = checkInProvider.todayCheckIn;
    final hasCheckedInToday = todayEntry != null;
    final now = DateTime.now();
    final period = _timeOfDayPeriod(now);

    return Container(
      color: AppColors.quitCreamBg,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Pinned top navigation bar with clearly visible outline
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: _buildTopBar(
                    context,
                    sobriety: sobriety,
                    milestoneInfo: milestoneInfo,
                    activeHabit: profile.habitName,
                    hasCheckedInToday: hasCheckedInToday,
                    period: period,
                  ),
                ),
              ),
            ),

            // Scrollable dashboard content
            Expanded(
              child: RefreshIndicator(
                color: AppColors.quitOrange,
                onRefresh: () async {
                  await Future.delayed(const Duration(milliseconds: 350));
                },
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 114),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: (constraints.maxHeight - 124)
                              .clamp(0.0, double.infinity),
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 460),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // 2. Readable contextual greeting
                                _staggeredReveal(
                                  start: 0.0,
                                  end: 0.45,
                                  child: Text(
                                    _buildGreeting(sobriety.userName, now),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.quitSecondaryInk,
                                      letterSpacing: -0.2,
                                      height: 1.25,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),

                                // 3. Animated Semicircular Sobriety Progress Visual
                                _staggeredReveal(
                                  start: 0.08,
                                  end: 0.65,
                                  child: Center(
                                    child: SobrietyArcGauge(
                                      progress: milestoneInfo.progress,
                                      days: profile.displayStreakDays,
                                      subtitle: profile.displaySubstanceFreeLabel,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // 4. Next Milestone Pill Badge
                                _staggeredReveal(
                                  start: 0.2,
                                  end: 0.78,
                                  child: Center(
                                    child: _MilestoneBadge(
                                      label: milestoneInfo.remainingText,
                                      reduceMotion: _reduceMotion,
                                      onTap: () => Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => const ProgressScreen(),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 22),

                                // 5. Three-column recovery statistics with vertical dividers
                                _staggeredReveal(
                                  start: 0.3,
                                  end: 0.88,
                                  child: _buildStatsRow(context, sobriety),
                                ),
                                const SizedBox(height: 20),

                                // 6. White Daily Check-in Card
                                _staggeredReveal(
                                  start: 0.4,
                                  end: 0.95,
                                  child: _buildCheckInCard(
                                    context,
                                    period: period,
                                    todayEntry: todayEntry,
                                    hasCheckedInToday: hasCheckedInToday,
                                  ),
                                ),
                                const SizedBox(height: 20),

                                // 7. Personal Recovery Reasons
                                _staggeredReveal(
                                  start: 0.5,
                                  end: 1.0,
                                  child: _buildReasonsSection(
                                    context,
                                    sobriety,
                                    profile.recoveryReasons,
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(
    BuildContext context, {
    required SobrietyProvider sobriety,
    required MilestoneProgressInfo milestoneInfo,
    required String activeHabit,
    required bool hasCheckedInToday,
    required String period,
  }) {
    final settings = maybeWatchSettingsProvider<SettingsProvider>(context);
    final isQuietHours = settings?.isWithinQuietHours(DateTime.now()) ?? false;
    final dailyEnabled =
        settings?.notifDailyCheckIn ?? sobriety.dailyReminderEnabled;
    final showAlertDot = dailyEnabled && !isQuietHours && !hasCheckedInToday;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.quitTopBarSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.quitBorderWarm,
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D1F242B),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Substance selector pill
          Flexible(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _showSubstanceSelectorSheet(context, sobriety),
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.quitCreamBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.quitBorderWarm,
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          activeHabit,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.quitDarkInk,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: AppColors.quitDarkInk,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Right controls: Notifications bell button + Profile/Account button
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _TopCircleButton(
                icon: Icons.notifications_none_rounded,
                tooltip: 'Notifications',
                showBadgeDot: showAlertDot,
                onTap: () => _showTopNotificationsPanel(
                  context,
                  sobriety: sobriety,
                  milestoneInfo: milestoneInfo,
                  hasCheckedInToday: hasCheckedInToday,
                  period: period,
                ),
              ),
              const SizedBox(width: 10),
              _TopCircleButton(
                icon: Icons.person_outline_rounded,
                tooltip: 'Profile & Account',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(
    BuildContext context,
    SobrietyProvider sobriety,
  ) {
    final profile = sobriety.profile;
    final totalDaysValue = '${profile.displayTotalDays}';
    final longestStreakValue = '${profile.displayLongestStreakDays}';

    final String savedValue;
    if (!profile.hasSpendingBaseline) {
      savedValue = 'Set up';
    } else {
      savedValue = sobriety.formatSavings(profile.totalMoneySaved);
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.quitBorderWarm, width: 1.0),
          bottom: BorderSide(color: AppColors.quitBorderWarm, width: 1.0),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _StatColumn(
                value: totalDaysValue,
                label: 'Total days',
              ),
            ),
            const VerticalDivider(
              width: 1,
              thickness: 1,
              color: AppColors.quitBorderWarm,
            ),
            Expanded(
              child: _StatColumn(
                value: longestStreakValue,
                label: 'Longest streak',
              ),
            ),
            const VerticalDivider(
              width: 1,
              thickness: 1,
              color: AppColors.quitBorderWarm,
            ),
            Expanded(
              child: _StatColumn(
                value: savedValue,
                label: 'Saved',
                onTap: !profile.hasSpendingBaseline
                    ? () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ProfileScreen(),
                          ),
                        )
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckInCard(
    BuildContext context, {
    required String period,
    required CheckInEntry? todayEntry,
    required bool hasCheckedInToday,
  }) {
    final title = hasCheckedInToday
        ? '$period check-in completed'
        : '$period check-in';
    final subtitle = hasCheckedInToday
        ? 'Logged today · Tap to review'
        : 'Takes about 3 seconds';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.baseWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.quitBorderWarm,
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D1F242B),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            if (hasCheckedInToday && todayEntry != null) {
              _showTodayCheckInSummary(context, todayEntry);
            } else if (widget.onOpenTodayTab != null) {
              widget.onOpenTodayTab!();
            } else {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CheckInScreen()),
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                AnimatedSwitcher(
                  duration: _reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 260),
                  child: Container(
                    key: ValueKey(hasCheckedInToday),
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: hasCheckedInToday
                          ? AppColors.quitMilestoneMint
                          : AppColors.quitPeachBg,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      hasCheckedInToday
                          ? Icons.check_circle_outline_rounded
                          : Icons.event_available_outlined,
                      color: hasCheckedInToday
                          ? AppColors.quitMilestoneGreen
                          : AppColors.quitOrange,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.quitDarkInk,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.quitSecondaryInk,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.quitSecondaryInk,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReasonsSection(
    BuildContext context,
    SobrietyProvider sobriety,
    List<String> reasons,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Your reasons',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.quitDarkInk,
              ),
            ),
            TextButton(
              onPressed: () => _showManageReasonsSheet(context, sobriety),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.quitMilestoneGreen,
                minimumSize: const Size(0, 36),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              ),
              child: const Text(
                'Manage',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (reasons.isEmpty)
          GestureDetector(
            onTap: () => _showManageReasonsSheet(context, sobriety),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.baseWhite,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.quitBorderWarm,
                  width: 1.2,
                ),
              ),
              child: const Text(
                '+ Select recovery reasons',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.quitSecondaryInk,
                ),
              ),
            ),
          )
        else
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: reasons.map((reason) {
              return GestureDetector(
                onTap: () => _showManageReasonsSheet(context, sobriety),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.baseWhite,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: AppColors.quitBorderWarm,
                      width: 1.2,
                    ),
                  ),
                  child: Text(
                    reason,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.quitDarkInk,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  void _showTopNotificationsPanel(
    BuildContext context, {
    required SobrietyProvider sobriety,
    required MilestoneProgressInfo milestoneInfo,
    required bool hasCheckedInToday,
    required String period,
  }) {
    final profile = sobriety.profile;
    final settings = maybeReadSettingsProvider<SettingsProvider>(context);
    final hideSensitive = settings?.hideNotificationPreviews ?? false;
    final isQuietHours = settings?.isWithinQuietHours(DateTime.now()) ?? false;
    final showCheckInNotice = settings?.notifDailyCheckIn ?? true;
    final showMilestoneNotice = settings?.notifMilestones ?? true;

    final checkInTitle = hideSensitive
        ? (hasCheckedInToday
            ? 'Daily reflection logged'
            : 'Daily reflection ready')
        : (hasCheckedInToday
            ? '$period check-in logged'
            : '$period check-in ready');

    final milestoneSubtitle = hideSensitive
        ? 'New milestone progress available'
        : '${milestoneInfo.remainingText} (${profile.habitName})';

    final summaryLine = hideSensitive
        ? 'Details hidden while preview privacy is on.'
        : 'Day ${profile.displayStreakDays} ${profile.displaySubstanceFreeLabel}. Keep going one moment at a time.';

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss notifications',
      barrierColor: Colors.black38,
      transitionDuration: _reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 240),
      pageBuilder: (dialogCtx, _, _) {
        return SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Material(
                  color: AppColors.baseWhite,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                    side: const BorderSide(
                      color: AppColors.quitBorderWarm,
                      width: 1.4,
                    ),
                  ),
                  elevation: 10,
                  shadowColor: const Color(0x261F242B),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 14, 10, 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.notifications_none_rounded,
                                  color: AppColors.primaryBlue,
                                  size: 22,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Notifications',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.quitDarkInk,
                                  ),
                                ),
                              ],
                            ),
                            IconButton(
                              tooltip: 'Close notifications',
                              onPressed: () => Navigator.of(dialogCtx).pop(),
                              icon: const Icon(
                                Icons.close_rounded,
                                color: AppColors.quitSecondaryInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isQuietHours)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 8,
                          ),
                          color: AppColors.quitCreamBg,
                          child: const Text(
                            'Quiet hours active — alert badges paused.',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.quitSecondaryInk,
                            ),
                          ),
                        ),
                      const Divider(height: 1, color: AppColors.quitBorderWarm),
                      if (showCheckInNotice) ...[
                        ListTile(
                          leading: Icon(
                            hasCheckedInToday
                                ? Icons.check_circle_outline_rounded
                                : Icons.notifications_active_outlined,
                            color: hasCheckedInToday
                                ? AppColors.quitMilestoneGreen
                                : AppColors.quitOrange,
                          ),
                          title: Text(
                            checkInTitle,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.quitDarkInk,
                            ),
                          ),
                          subtitle: Text(
                            hasCheckedInToday
                                ? 'Your reflection is saved for today.'
                                : 'Tap to check in in a few seconds.',
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.quitSecondaryInk,
                            ),
                          ),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.quitSecondaryInk,
                          ),
                          onTap: () {
                            Navigator.of(dialogCtx).pop();
                            if (widget.onOpenTodayTab != null) {
                              widget.onOpenTodayTab!();
                            } else {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const CheckInScreen(),
                                ),
                              );
                            }
                          },
                        ),
                        const Divider(
                          height: 1,
                          color: AppColors.quitBorderWarm,
                        ),
                      ],
                      if (showMilestoneNotice) ...[
                        ListTile(
                          leading: const Icon(
                            Icons.star_border_rounded,
                            color: AppColors.quitMilestoneGreen,
                          ),
                          title: const Text(
                            'Milestone update',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.quitDarkInk,
                            ),
                          ),
                          subtitle: Text(
                            milestoneSubtitle,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.quitSecondaryInk,
                            ),
                          ),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.quitSecondaryInk,
                          ),
                          onTap: () {
                            Navigator.of(dialogCtx).pop();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ProgressScreen(),
                              ),
                            );
                          },
                        ),
                        const Divider(
                          height: 1,
                          color: AppColors.quitBorderWarm,
                        ),
                      ],
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.wb_sunny_outlined,
                              size: 19,
                              color: AppColors.primaryBlue,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                summaryLine,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.quitSecondaryInk,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (ctx, animation, _, child) {
        if (_reduceMotion) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -0.14),
            end: Offset.zero,
          ).animate(curved),
          child: FadeTransition(opacity: curved, child: child),
        );
      },
    );
  }

  void _showTodayCheckInSummary(BuildContext context, CheckInEntry entry) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.baseWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Today's Check-In Logged",
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.quitDarkInk,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mood: ${entry.mood.emoji} ${entry.mood.label}',
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: AppColors.quitDarkInk,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Craving intensity: ${entry.cravingLevel}/10',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.quitMutedText,
              ),
            ),
            if (entry.note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                entry.note,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.slateText,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Done'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CheckInScreen()),
              );
            },
            child: const Text('Update Entry'),
          ),
        ],
      ),
    );
  }

  void _showSubstanceSelectorSheet(
    BuildContext context,
    SobrietyProvider sobriety,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final trackers = sobriety.trackers;
        final activeHabit = sobriety.profile.habitName;
        final availableToAdd = AppConstants.habitCategories
            .where((h) => !trackers.any((t) => t.habitName == h))
            .toList();

        final screenHeight = MediaQuery.sizeOf(sheetCtx).height;
        return Material(
          color: AppColors.baseWhite,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: screenHeight > 0 ? screenHeight * 0.75 : 540.0,
              ),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderLightGray,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Your Trackers',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppColors.quitDarkInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Each substance maintains its own independent streak and history.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppColors.quitMutedText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...trackers.map((tracker) {
                    final isSelected = tracker.habitName == activeHabit;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Material(
                        color: isSelected
                            ? AppColors.quitCreamBg
                            : AppColors.baseWhite,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.quitOrange
                                : AppColors.quitBorderWarm,
                            width: isSelected ? 1.5 : 1.0,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          title: Text(
                            tracker.habitName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.quitDarkInk,
                            ),
                          ),
                          subtitle: Text(
                            '${tracker.displayStreakDays} ${tracker.displaySubstanceFreeLabel} · ${tracker.displayTotalDays} total days',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.quitMutedText,
                            ),
                          ),
                          trailing: isSelected
                              ? const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.quitOrange,
                                )
                              : const Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppColors.quitMutedText,
                                ),
                          onTap: () {
                            sobriety.switchTracker(tracker.habitName);
                            Navigator.pop(sheetCtx);
                          },
                        ),
                      ),
                    );
                  }),
                  if (availableToAdd.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    const Text(
                      'Add another substance',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.quitMutedText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: availableToAdd.map((habit) {
                        return ActionChip(
                          backgroundColor: AppColors.quitCreamBg,
                          side: const BorderSide(
                            color: AppColors.quitBorderWarm,
                          ),
                          label: Text(
                            '+ $habit',
                            style: const TextStyle(
                              color: AppColors.quitDarkInk,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          onPressed: () {
                            sobriety.addTracker(habit);
                            Navigator.pop(sheetCtx);
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showManageReasonsSheet(
    BuildContext context,
    SobrietyProvider sobriety,
  ) {
    final selected = Set<String>.from(sobriety.profile.recoveryReasons);
    final customController = TextEditingController();
    final presets = LifeGoal.values.map((g) => g.label).toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            final allOptions = {
              ...presets,
              ...selected,
            }.toList();

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(modalCtx).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                decoration: const BoxDecoration(
                  color: AppColors.baseWhite,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.borderLightGray,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Your Recovery Reasons',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: AppColors.quitDarkInk,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Select or add personal reasons you want to stay on track.',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: AppColors.quitMutedText,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: allOptions.map((option) {
                          final isChosen = selected.contains(option);
                          return FilterChip(
                            selected: isChosen,
                            backgroundColor: AppColors.quitCreamBg,
                            selectedColor: AppColors.quitMilestoneMint,
                            checkmarkColor: AppColors.quitMilestoneGreen,
                            side: BorderSide(
                              color: isChosen
                                  ? AppColors.quitMilestoneGreen
                                  : AppColors.quitBorderWarm,
                            ),
                            label: Text(
                              option,
                              style: TextStyle(
                                color: isChosen
                                    ? AppColors.quitMilestoneGreen
                                    : AppColors.quitDarkInk,
                                fontWeight: isChosen
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            onSelected: (val) {
                              setModalState(() {
                                if (val) {
                                  selected.add(option);
                                } else {
                                  selected.remove(option);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: customController,
                              decoration: InputDecoration(
                                hintText: 'Add a custom reason (e.g. My kids)',
                                filled: true,
                                fillColor: AppColors.quitCreamBg,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: AppColors.quitBorderWarm,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: AppColors.quitBorderWarm,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () {
                              final txt = customController.text.trim();
                              if (txt.isNotEmpty) {
                                setModalState(() {
                                  selected.add(txt);
                                  customController.clear();
                                });
                              }
                            },
                            child: const Text('Add'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton(
                        onPressed: () {
                          sobriety.updateRecoveryReasons(selected.toList());
                          Navigator.pop(sheetCtx);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.quitNavNavy,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 50),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Save Reasons',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _TopCircleButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool showBadgeDot;

  const _TopCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.showBadgeDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.quitCreamBg,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.quitBorderWarm,
                      width: 1.2,
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: 22,
                    color: AppColors.quitDarkInk,
                  ),
                ),
                if (showBadgeDot)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: AppColors.quitOrange,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.quitTopBarSurface,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MilestoneBadge extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool reduceMotion;

  const _MilestoneBadge({
    required this.label,
    required this.onTap,
    this.reduceMotion = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: AnimatedContainer(
          duration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 240),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.quitMilestoneMint,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: AppColors.quitMilestoneBorder,
              width: 1.1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.star_border_rounded,
                size: 18,
                color: AppColors.quitMilestoneGreen,
              ),
              const SizedBox(width: 7),
              AnimatedSwitcher(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                child: Text(
                  label,
                  key: ValueKey(label),
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.quitMilestoneGreen,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String value;
  final String label;
  final VoidCallback? onTap;

  const _StatColumn({
    required this.value,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Text(
              value,
              key: ValueKey(value),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.quitDarkInk,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.quitSecondaryInk,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: content,
    );
  }
}
