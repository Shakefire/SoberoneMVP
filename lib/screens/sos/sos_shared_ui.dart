import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../services/emergency_service.dart';

/// Safely reads an optional ancestor provider without crashing isolated widget tests.
T? maybeReadProvider<T>(BuildContext context) {
  try {
    return Provider.of<T>(context, listen: false);
  } on ProviderNotFoundException {
    return null;
  }
}

/// Safely watches an optional ancestor provider without crashing isolated tests.
T? maybeWatchProvider<T>(BuildContext context) {
  try {
    return Provider.of<T>(context);
  } on ProviderNotFoundException {
    return null;
  }
}

TextStyle sosEditorialHeadingStyle({double fontSize = 32}) {
  return GoogleFonts.lora(
    fontSize: fontSize,
    fontWeight: FontWeight.w700,
    color: AppColors.primaryBlue,
    height: 1.16,
    letterSpacing: -0.6,
  ).copyWith(
    fontFamilyFallback: const ['Georgia', 'Times New Roman', 'serif'],
  );
}

class SosCircularCloseButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String tooltip;
  final IconData icon;

  const SosCircularCloseButton({
    super.key,
    required this.onPressed,
    this.tooltip = 'Close SOS support',
    this.icon = Icons.close_rounded,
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
            onTap: onPressed,
            customBorder: const CircleBorder(),
            splashColor: AppColors.accentCyan.withValues(alpha: 0.22),
            highlightColor: AppColors.accentCyan.withValues(alpha: 0.12),
            child: Ink(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.baseWhite,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.borderLightGray,
                  width: 1.4,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A0C3C60),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                icon,
                color: AppColors.primaryBlue,
                size: 22,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<bool> confirmLeaveActiveSosExercise(
  BuildContext context, {
  required String activityName,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        backgroundColor: AppColors.baseWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.borderLightGray),
        ),
        title: Text(
          'Leave $activityName?',
          style: const TextStyle(
            color: AppColors.primaryBlue,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: const Text(
          'Your activity is still in progress. You can pause instead or leave anytime.',
          style: TextStyle(
            color: AppColors.slateText,
            fontSize: 15,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Stay',
              style: TextStyle(
                color: AppColors.primaryBlue,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: AppColors.baseWhite,
              elevation: 0,
            ),
            child: const Text('Leave activity'),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

void showDeviceActionFeedback(
  BuildContext context,
  DeviceActionResult result,
) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primaryBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        content: Text(
          result.message,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
}

/// Pinned bottom urgent-help bar shared across SOS screens so urgent support
/// stays anchored consistently at the bottom of the viewport.
class SosUrgentHelpBottomBar extends StatelessWidget {
  final VoidCallback onPressed;

  const SosUrgentHelpBottomBar({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.softSurfaceGray,
        border: Border(
          top: BorderSide(color: AppColors.borderLightGray, width: 1.0),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: Center(
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Semantics(
                button: true,
                label: 'Not safe? Get urgent help',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onPressed,
                    borderRadius: BorderRadius.circular(28),
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(minHeight: 54),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.baseWhite,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: AppColors.primaryBlue,
                          width: 1.3,
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.phone_outlined,
                            color: AppColors.primaryBlue,
                            size: 20,
                          ),
                          SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              'Not safe? Get urgent help',
                              style: TextStyle(
                                color: AppColors.primaryBlue,
                                fontSize: 15.5,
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
          ),
        ),
      ),
    );
  }
}
