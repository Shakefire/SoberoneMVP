import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_widgets.dart';

bool wireframeIsDark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

Color wireframeInkColor(BuildContext context) => wireframeIsDark(context)
    ? AppColors.textPrimaryDark
    : AppColors.primaryBlue;

Color wireframeMutedColor(BuildContext context) => wireframeIsDark(context)
    ? AppColors.textSecondaryDark
    : AppColors.slateMuted;

Color wireframeBodyColor(BuildContext context) => wireframeIsDark(context)
    ? AppColors.textSecondaryDark
    : AppColors.slateText;

Color wireframeSurfaceColor(BuildContext context) => settingsSurfaceColor(context);

Color wireframeBorderColor(BuildContext context) => wireframeIsDark(context)
    ? AppColors.borderDark
    : AppColors.borderLight;

Color wireframeOutlineBorderColor(BuildContext context) =>
    wireframeIsDark(context)
        ? AppColors.borderDark
        : AppColors.borderLightGray;

Color wireframeTintBg(BuildContext context) => wireframeIsDark(context)
    ? AppColors.surfaceDarkLight.withValues(alpha: 0.45)
    : AppColors.cardSelectedBg;

Color wireframeCyanColor(BuildContext context) => AppColors.accentCyan;

/// Wireframe-matched circular white back button / profile icon button.
class WireframeHeaderCircleButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const WireframeHeaderCircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: wireframeSurfaceColor(context),
        shape: CircleBorder(
          side: BorderSide(color: wireframeBorderColor(context)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(
              icon,
              size: 20,
              color: wireframeInkColor(context),
            ),
          ),
        ),
      ),
    );
  }
}

/// Top app bar matching `soberone_support_community_wireframes.html`.
PreferredSizeWidget buildWireframeAppBar(
  BuildContext context, {
  required String title,
  bool showBack = true,
  bool showProfileAction = false,
  List<Widget>? actions,
  Widget? leadingOverride,
}) {
  final ink = wireframeInkColor(context);
  final bg = settingsBgColor(context);

  return AppBar(
    backgroundColor: bg,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    automaticallyImplyLeading: false,
    leadingWidth: showBack ? 56 : null,
    leading: leadingOverride ??
        (showBack
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: WireframeHeaderCircleButton(
                    icon: Icons.chevron_left_rounded,
                    tooltip: 'Back',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              )
            : null),
    titleSpacing: showBack ? 4 : 16,
    title: Text(
      title,
      style: TextStyle(
        color: ink,
        fontSize: showBack ? 18 : 22,
        fontWeight: FontWeight.w800,
      ),
    ),
    actions: actions ??
        (showProfileAction
            ? [
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: WireframeHeaderCircleButton(
                      icon: Icons.person_outline_rounded,
                      tooltip: 'Settings',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ProfileScreen(),
                        ),
                      ),
                    ),
                  ),
                ),
              ]
            : null),
  );
}

/// Reusable scrollable scaffold matching all wireframe subpages & root screens.
class WireframePageScaffold extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final bool showBack;
  final bool showProfileAction;
  final List<Widget>? actions;
  final EdgeInsetsGeometry padding;

  const WireframePageScaffold({
    super.key,
    required this.title,
    required this.children,
    this.showBack = true,
    this.showProfileAction = false,
    this.actions,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 36),
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: settingsBgColor(context),
      appBar: buildWireframeAppBar(
        context,
        title: title,
        showBack: showBack,
        showProfileAction: showProfileAction,
        actions: actions,
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: padding,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// 40x40 `#EFF9FB` rounded icon badge from the wireframes.
class WireframeIconBox extends StatelessWidget {
  final IconData icon;
  final double size;

  const WireframeIconBox({
    super.key,
    required this.icon,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: wireframeTintBg(context),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        size: 20,
        color: wireframeInkColor(context),
      ),
    );
  }
}

/// Grouped white container (`so-group`) with `1px` `#E2E8F0` border.
class WireframeGroupBox extends StatelessWidget {
  final List<Widget> children;
  final double radius;

  const WireframeGroupBox({
    super.key,
    required this.children,
    this.radius = 14,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: wireframeSurfaceColor(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: wireframeBorderColor(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

class WireframeFullDivider extends StatelessWidget {
  const WireframeFullDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: wireframeBorderColor(context),
    );
  }
}

class WireframeSearchInput extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;

  const WireframeSearchInput({
    super.key,
    required this.controller,
    required this.hintText,
    this.onChanged,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final muted = wireframeMutedColor(context);
    final body = wireframeBodyColor(context);

    return Container(
      decoration: BoxDecoration(
        color: wireframeSurfaceColor(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: wireframeOutlineBorderColor(context)),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: TextStyle(fontSize: 13.5, color: body),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(fontSize: 13.5, color: muted),
          prefixIcon: Icon(Icons.search_rounded, size: 19, color: muted),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  tooltip: 'Clear search',
                  onPressed: onClear,
                  icon: Icon(Icons.close_rounded, size: 18, color: muted),
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          isDense: true,
        ),
      ),
    );
  }
}

class WireframeFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const WireframeFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = wireframeIsDark(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? wireframeTintBg(context)
              : wireframeSurfaceColor(context),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected
                ? AppColors.accentCyan
                : wireframeOutlineBorderColor(context),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected
                ? (isDark ? AppColors.textPrimaryDark : AppColors.primaryBlue)
                : wireframeBodyColor(context),
          ),
        ),
      ),
    );
  }
}

class WireframePrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const WireframePrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 48),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
      ),
    );
  }
}

class WireframeOutlineButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color? textColor;

  const WireframeOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: wireframeSurfaceColor(context),
        foregroundColor: textColor ?? wireframeInkColor(context),
        side: BorderSide(color: wireframeOutlineBorderColor(context)),
        minimumSize: const Size(double.infinity, 46),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    );
  }
}

class WireframeDangerButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const WireframeDangerButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.danger,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 46),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    );
  }
}
