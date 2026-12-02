import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import 'home/home_screen.dart';
import 'tracker/check_in_screen.dart';
import 'community/community_screen.dart';
import 'support/support_screen.dart';
import 'sos/sos_start_screen.dart';
import 'widgets/tracker_selection_drawer.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialTabIndex;

  const MainNavigationScreen({super.key, this.initialTabIndex = 0});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  // Exact 5-position navigation layout matching the Quit Mode reference:
  // Slot 1: Home (0)
  // Slot 2: Today (1)
  // Slot 3: Center floating SOS button
  // Slot 4: Community (2)
  // Slot 5: Support (3)
  late int _activeTabIndex;

  @override
  void initState() {
    super.initState();
    _activeTabIndex = widget.initialTabIndex.clamp(0, 3);
  }

  void _selectTab(int index) {
    if (_activeTabIndex != index) {
      setState(() => _activeTabIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    const double barHeight = 64.0;
    final totalBarHeight = barHeight + bottomPadding;
    const double sosButtonSize = 66.0;

    final screens = <Widget>[
      HomeScreen(onOpenTodayTab: () => _selectTab(1)),
      const CheckInScreen(isEmbeddedTab: true),
      const CommunityScreen(),
      const SupportScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.quitCreamBg,
      drawer: const TrackerSelectionDrawer(),
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: IndexedStack(
              index: _activeTabIndex,
              children: screens,
            ),
          ),

          // Warm off-white bottom navigation bar with crisp top outline
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: totalBarHeight,
              padding: EdgeInsets.only(bottom: bottomPadding),
              decoration: const BoxDecoration(
                color: AppColors.quitTopBarSurface,
                border: Border(
                  top: BorderSide(
                    color: AppColors.quitBorderWarm,
                    width: 1.4,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _NavDestination(
                      label: 'Home',
                      icon: Icons.home_outlined,
                      isSelected: _activeTabIndex == 0,
                      onTap: () => _selectTab(0),
                    ),
                  ),
                  Expanded(
                    child: _NavDestination(
                      label: 'Today',
                      icon: Icons.event_available_outlined,
                      isSelected: _activeTabIndex == 1,
                      onTap: () => _selectTab(1),
                    ),
                  ),
                  // Center gap accommodating floating SOS button without obscuring adjacent labels
                  const SizedBox(width: 78),
                  Expanded(
                    child: _NavDestination(
                      label: 'Community',
                      icon: Icons.people_outline_rounded,
                      isSelected: _activeTabIndex == 2,
                      onTap: () => _selectTab(2),
                    ),
                  ),
                  Expanded(
                    child: _NavDestination(
                      label: 'Support',
                      icon: Icons.favorite_border_rounded,
                      isSelected: _activeTabIndex == 3,
                      onTap: () => _selectTab(3),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Central floating dark navy circular SOS button
          Positioned(
            left: 0,
            right: 0,
            bottom: totalBarHeight - (sosButtonSize * 0.62),
            child: Center(
              child: Semantics(
                button: true,
                label: 'SOS emergency support toolkit',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => SosStartScreen.open(context),
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: sosButtonSize,
                      height: sosButtonSize,
                      decoration: BoxDecoration(
                        color: AppColors.quitNavNavy,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 3.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x33162744),
                            blurRadius: 14,
                            spreadRadius: 1,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.nightlight_outlined,
                            color: AppColors.quitMoonAccent,
                            size: 20,
                          ),
                          SizedBox(height: 2),
                          Text(
                            'SOS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                              height: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavDestination extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavDestination({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        isSelected ? AppColors.quitDarkInk : AppColors.quitMutedText;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return InkWell(
      onTap: onTap,
      splashColor: AppColors.quitOrange.withValues(alpha: 0.08),
      highlightColor: Colors.transparent,
      child: SizedBox(
        height: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.08 : 1.0,
              duration: disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: color,
                letterSpacing: -0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
