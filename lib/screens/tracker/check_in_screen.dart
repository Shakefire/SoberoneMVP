import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/check_in.dart';
import '../../providers/check_in_provider.dart';

/// Streamlined 3-second daily check-in screen:
/// 1) Select "How are you feeling today?"
/// 2) Tap "Check in" -> trigger pop-up ("Yes" -> select/add triggers -> save,
///    or "No" -> immediate check-in).
class CheckInScreen extends StatefulWidget {
  final bool isEmbeddedTab;

  const CheckInScreen({super.key, this.isEmbeddedTab = false});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  MoodLevel _selectedMood = MoodLevel.good;
  final Set<String> _selectedTriggers = {};
  final List<String> _customTriggers = [];

  @override
  void initState() {
    super.initState();
    final today = context.read<CheckInProvider>().todayCheckIn;
    if (today != null) {
      _selectedMood = today.mood;
      _selectedTriggers
        ..clear()
        ..addAll(today.triggers);
      for (final t in today.triggers) {
        if (!AppConstants.triggerOptions.contains(t) &&
            !_customTriggers.contains(t)) {
          _customTriggers.add(t);
        }
      }
    }
  }

  Future<void> _saveCheckIn({required List<String> triggers}) async {
    final provider = context.read<CheckInProvider>();
    await provider.addCheckIn(
      mood: _selectedMood,
      cravingLevel: triggers.isEmpty ? 1 : 4,
      triggers: triggers,
      note: '',
      gratitude: '',
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppColors.primaryBlue,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: AppColors.accentCyan),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Check-in saved! Keep up the great work.',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    if (!widget.isEmbeddedTab && Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  void _openTriggerPopup() {
    bool showTriggerSelector = false;
    final Set<String> workingTriggers = Set<String>.from(_selectedTriggers);
    final List<String> workingCustom = List<String>.from(_customTriggers);
    final customController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final allTriggers = <String>{
              ...AppConstants.triggerOptions,
              ...workingCustom,
              ...workingTriggers,
            }.toList();

            return AlertDialog(
              backgroundColor: AppColors.baseWhite,
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: const BorderSide(color: AppColors.borderLightGray),
              ),
              contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: !showTriggerSelector
                      ? Column(
                          key: const ValueKey('ask_trigger'),
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Any triggers today?',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Were you triggered by anything today?',
                              style: TextStyle(
                                fontSize: 14.5,
                                color: AppColors.slateText,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _selectedTriggers.clear();
                                });
                                Navigator.of(dialogCtx).pop();
                                _saveCheckIn(triggers: const []);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryBlue,
                                foregroundColor: AppColors.baseWhite,
                                minimumSize: const Size(double.infinity, 50),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'No, check in now',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton(
                              onPressed: () {
                                setDialogState(
                                  () => showTriggerSelector = true,
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColors.cardSelectedBg,
                                foregroundColor: AppColors.primaryBlue,
                                side: BorderSide(
                                  color: AppColors.primaryBlue
                                      .withValues(alpha: 0.35),
                                ),
                                minimumSize: const Size(double.infinity, 50),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'Yes, select triggers',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        )
                      : SingleChildScrollView(
                          key: const ValueKey('select_triggers'),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'Select triggers',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryBlue,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Pick what came up today, or add a new trigger.',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.slateMuted,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: allTriggers.map((trigger) {
                                  final selected =
                                      workingTriggers.contains(trigger);
                                  return FilterChip(
                                    selected: selected,
                                    label: Text(
                                      trigger,
                                      style: TextStyle(
                                        color: selected
                                            ? AppColors.baseWhite
                                            : AppColors.primaryBlue,
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    checkmarkColor: AppColors.baseWhite,
                                    selectedColor: AppColors.primaryBlue,
                                    backgroundColor: AppColors.softSurfaceGray,
                                    side: BorderSide(
                                      color: selected
                                          ? AppColors.primaryBlue
                                          : AppColors.borderLightGray,
                                    ),
                                    onSelected: (val) {
                                      setDialogState(() {
                                        if (val) {
                                          workingTriggers.add(trigger);
                                        } else {
                                          workingTriggers.remove(trigger);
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
                                        hintText: 'Add new trigger...',
                                        filled: true,
                                        fillColor: AppColors.softSurfaceGray,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          borderSide: const BorderSide(
                                            color: AppColors.borderLightGray,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          borderSide: const BorderSide(
                                            color: AppColors.borderLightGray,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: () {
                                      final text = customController.text.trim();
                                      if (text.isEmpty) return;
                                      setDialogState(() {
                                        if (!workingCustom.contains(text)) {
                                          workingCustom.add(text);
                                        }
                                        workingTriggers.add(text);
                                        customController.clear();
                                      });
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.cardSelectedBg,
                                      foregroundColor: AppColors.primaryBlue,
                                      elevation: 0,
                                      minimumSize: const Size(0, 44),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text(
                                      'Add',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              ElevatedButton(
                                onPressed: () {
                                  final finalList = workingTriggers.toList();
                                  setState(() {
                                    _selectedTriggers
                                      ..clear()
                                      ..addAll(finalList);
                                    for (final c in workingCustom) {
                                      if (!_customTriggers.contains(c)) {
                                        _customTriggers.add(c);
                                      }
                                    }
                                  });
                                  Navigator.of(dialogCtx).pop();
                                  _saveCheckIn(triggers: finalList);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryBlue,
                                  foregroundColor: AppColors.baseWhite,
                                  minimumSize: const Size(double.infinity, 50),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: const Text(
                                  'Complete Check-in',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = context.watch<CheckInProvider>().todayCheckIn;

    return Scaffold(
      backgroundColor: AppColors.softSurfaceGray,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              children: [
                // Top App Bar
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    children: [
                      if (!widget.isEmbeddedTab)
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: AppColors.primaryBlue,
                            size: 24,
                          ),
                          constraints:
                              const BoxConstraints(minWidth: 44, minHeight: 44),
                          tooltip: 'Back',
                        )
                      else
                        const SizedBox(width: 44),
                      const Expanded(
                        child: Center(
                          child: Text(
                            'Daily Check-In',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryBlue,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 44),
                    ],
                  ),
                ),

                // Main single-screen quick mood selector
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      12,
                      20,
                      widget.isEmbeddedTab ? 104 : 24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (today != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.cardSelectedBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.accentCyan
                                    .withValues(alpha: 0.45),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_outline_rounded,
                                  color: AppColors.primaryBlue,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Logged today: ${today.mood.label}${today.triggers.isNotEmpty ? ' · ${today.triggers.join(', ')}' : ''}',
                                    style: const TextStyle(
                                      color: AppColors.primaryBlue,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        const Text(
                          'How are you feeling today?',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryBlue,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Pick your mood and check in within seconds.',
                          style: TextStyle(
                            fontSize: 15,
                            color: AppColors.slateMuted,
                          ),
                        ),
                        const SizedBox(height: 20),

                        ...MoodLevel.values.map((mood) {
                          final isSelected = _selectedMood == mood;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Semantics(
                              button: true,
                              selected: isSelected,
                              label: 'Feeling ${mood.label}',
                              child: Material(
                                color: isSelected
                                    ? AppColors.cardSelectedBg
                                    : AppColors.baseWhite,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(
                                    color: isSelected
                                        ? AppColors.primaryBlue
                                        : AppColors.borderLightGray,
                                    width: isSelected ? 1.8 : 1.2,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () =>
                                      setState(() => _selectedMood = mood),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 16,
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          mood.emoji,
                                          style: const TextStyle(fontSize: 24),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Text(
                                            mood.label,
                                            style: TextStyle(
                                              fontSize: 17,
                                              fontWeight: isSelected
                                                  ? FontWeight.w800
                                                  : FontWeight.w600,
                                              color: AppColors.primaryBlue,
                                            ),
                                          ),
                                        ),
                                        if (isSelected)
                                          const Icon(
                                            Icons.check_circle_rounded,
                                            color: AppColors.primaryBlue,
                                            size: 22,
                                          )
                                        else
                                          const Icon(
                                            Icons.radio_button_unchecked_rounded,
                                            color: AppColors.borderLightGray,
                                            size: 22,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 14),

                        ElevatedButton(
                          onPressed: _openTriggerPopup,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryBlue,
                            foregroundColor: AppColors.baseWhite,
                            minimumSize: const Size(double.infinity, 56),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Check in',
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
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
