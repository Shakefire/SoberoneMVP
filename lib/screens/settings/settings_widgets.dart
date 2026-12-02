import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';

T? maybeReadSettingsProvider<T>(BuildContext context) {
  try {
    return Provider.of<T>(context, listen: false);
  } on ProviderNotFoundException {
    return null;
  }
}

T? maybeWatchSettingsProvider<T>(BuildContext context) {
  try {
    return Provider.of<T>(context);
  } on ProviderNotFoundException {
    return null;
  }
}

Color settingsBgColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.backgroundDark
        : AppColors.softSurfaceGray;

Color settingsSurfaceColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.surfaceDark
        : AppColors.baseWhite;

Color settingsDividerColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.borderDark
        : AppColors.borderLight;

Color settingsPrimaryTextColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimaryLight;

Color settingsMutedTextColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;

Color settingsAccentColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.accentCyan
        : AppColors.primaryBlue;

class SettingsPageShell extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const SettingsPageShell({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final bg = settingsBgColor(context);
    final ink = settingsPrimaryTextColor(context);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: ink),
        title: Text(
          title,
          style: TextStyle(
            color: ink,
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

class SettingsGroupHeader extends StatelessWidget {
  final String label;

  const SettingsGroupHeader(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.7,
          color: settingsMutedTextColor(context),
        ),
      ),
    );
  }
}

class SettingsGroupContainer extends StatelessWidget {
  final List<Widget> children;

  const SettingsGroupContainer({
    super.key,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: settingsSurfaceColor(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: settingsDividerColor(context),
          width: 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

class SettingsDivider extends StatelessWidget {
  const SettingsDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 52,
      color: settingsDividerColor(context),
    );
  }
}

class SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Color? titleColor;
  final Color? iconColor;
  final bool showChevron;

  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.titleColor,
    this.iconColor,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    final primaryInk = settingsPrimaryTextColor(context);
    final mutedInk = settingsMutedTextColor(context);
    final accent = settingsAccentColor(context);

    return ListTile(
      minTileHeight: 54,
      leading: Icon(
        icon,
        size: 22,
        color: iconColor ?? accent,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w600,
          color: titleColor ?? primaryInk,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                color: mutedInk,
              ),
            )
          : null,
      trailing: showChevron
          ? Icon(
              Icons.chevron_right_rounded,
              color: mutedInk,
            )
          : null,
      onTap: onTap,
    );
  }
}

void showSoberOneLegalSheet(
  BuildContext context, {
  required String title,
  required String body,
}) {
  final surface = settingsSurfaceColor(context);
  final headingColor = settingsPrimaryTextColor(context);
  final bodyColor = settingsMutedTextColor(context);

  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) => Container(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: headingColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                body,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: bodyColor,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
