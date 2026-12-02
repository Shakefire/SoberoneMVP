import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/time_formatter.dart';
import '../../providers/onboarding_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/sobriety_provider.dart';
import 'settings_widgets.dart';

/// Page D — Recovery preferences (goal, substances, start date, recovery plan).
/// Keeps historical records intact and avoids progress statistics clutter.
class RecoveryPreferencesPage extends StatelessWidget {
  const RecoveryPreferencesPage({super.key});

  Future<void> _selectGoal(
    BuildContext context,
    SettingsProvider? settings,
  ) async {
    if (settings == null) return;
    final current = settings.recoveryGoal;
    final picked = await showModalBottomSheet<RecoveryGoalMode>(
      context: context,
      backgroundColor: settingsSurfaceColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: RadioGroup<RecoveryGoalMode>(
          groupValue: current,
          onChanged: (val) => Navigator.of(ctx).pop(val),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 18, 20, 8),
                child: Text(
                  'Recovery goal',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ...RecoveryGoalMode.values.map(
                (mode) => RadioListTile<RecoveryGoalMode>(
                  value: mode,
                  activeColor: AppColors.primaryBlue,
                  title: Text(mode.label),
                  subtitle: Text(
                    mode == RecoveryGoalMode.quit
                        ? 'Stay abstinent and track consecutive days'
                        : 'Cut down use at your own pace without resetting history',
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (picked != null && picked != current) {
      settings.setRecoveryGoal(picked);
    }
  }

  Future<void> _editSubstances(
    BuildContext context,
    SobrietyProvider? sobriety,
  ) async {
    if (sobriety == null) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: settingsSurfaceColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setSheetState) {
          final active = sobriety.trackers.map((t) => t.habitName).toSet();
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Substances',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Switch active tracker or add a substance. Removing a tracker only hides it from quick switching if multiple exist.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: settingsMutedTextColor(context),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppConstants.habitCategories.map((habit) {
                      final isAdded = active.contains(habit);
                      return FilterChip(
                        selected: isAdded,
                        label: Text(habit),
                        selectedColor: AppColors.cardSelectedBg,
                        checkmarkColor: AppColors.primaryBlue,
                        onSelected: (_) {
                          if (!isAdded) {
                            sobriety.addTracker(habit);
                          } else {
                            sobriety.switchTracker(habit);
                          }
                          setSheetState(() {});
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                    ),
                    child: const Text('Done'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _changeStartDate(
    BuildContext context,
    SobrietyProvider? sobriety,
  ) async {
    if (sobriety == null) return;
    final profile = sobriety.profile;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: settingsSurfaceColor(context),
        title: const Text('Change start date?'),
        content: const Text(
          'Updating your start date recalculates your current streak and savings from the new date while preserving any completed intervals.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Choose date'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: profile.quitDate.isAfter(now) ? now : profile.quitDate,
      firstDate: DateTime(2010),
      lastDate: now,
    );
    if (picked == null || !context.mounted) return;

    final updated = DateTime(
      picked.year,
      picked.month,
      picked.day,
      profile.quitDate.hour,
      profile.quitDate.minute,
    );
    sobriety.updateProfile(quitDate: updated);
  }

  Future<void> _editRecoveryPlanReasons(
    BuildContext context,
    SobrietyProvider? sobriety,
  ) async {
    if (sobriety == null) return;
    final selected = Set<String>.from(sobriety.profile.recoveryReasons);
    final options = LifeGoal.values.map((g) => g.label).toList();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: settingsSurfaceColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Recovery plan & reasons',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: {...options, ...selected}.map((reason) {
                    final chosen = selected.contains(reason);
                    return FilterChip(
                      selected: chosen,
                      label: Text(reason),
                      selectedColor: AppColors.cardSelectedBg,
                      checkmarkColor: AppColors.primaryBlue,
                      onSelected: (v) => setSheetState(() {
                        if (v) {
                          selected.add(reason);
                        } else {
                          selected.remove(reason);
                        }
                      }),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    sobriety.updateRecoveryReasons(selected.toList());
                    Navigator.of(ctx).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                  child: const Text('Save'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = maybeWatchSettingsProvider<SettingsProvider>(context);
    final sobriety = maybeWatchSettingsProvider<SobrietyProvider>(context);
    final profile = sobriety?.profile;
    final trackers = sobriety?.trackers ?? const [];
    final substanceSummary = trackers.isNotEmpty
        ? trackers.map((t) => t.habitName).join(', ')
        : (profile?.habitName ?? 'Not set');

    return SettingsPageShell(
      title: 'Recovery preferences',
      children: [
        SettingsGroupContainer(
          children: [
            SettingsRow(
              icon: Icons.flag_outlined,
              title: 'Recovery goal',
              subtitle: settings?.recoveryGoal.label ?? 'Quit',
              onTap: () => _selectGoal(context, settings),
            ),
            const SettingsDivider(),
            SettingsRow(
              icon: Icons.category_outlined,
              title: 'Substances',
              subtitle: substanceSummary,
              onTap: () => _editSubstances(context, sobriety),
            ),
            const SettingsDivider(),
            SettingsRow(
              icon: Icons.calendar_today_outlined,
              title: 'Recovery start date',
              subtitle: profile != null
                  ? TimeFormatter.formatDateTime(profile.quitDate)
                  : 'Not set',
              onTap: () => _changeStartDate(context, sobriety),
            ),
            const SettingsDivider(),
            SettingsRow(
              icon: Icons.favorite_border_rounded,
              title: 'Recovery plan',
              subtitle: profile != null && profile.recoveryReasons.isNotEmpty
                  ? profile.recoveryReasons.join(', ')
                  : 'Select personal recovery reasons',
              onTap: () => _editRecoveryPlanReasons(context, sobriety),
            ),
          ],
        ),
      ],
    );
  }
}
