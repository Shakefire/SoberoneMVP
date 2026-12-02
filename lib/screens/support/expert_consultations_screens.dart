import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../models/support_community_models.dart';
import '../../providers/support_community_provider.dart';
import '../settings/settings_widgets.dart';
import 'support_community_chrome.dart';

String _expertInitials(String name) {
  final parts = name
      .replaceAll('Dr.', '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'E';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}

/// Screen 2 — Find an Expert directory.
class FindExpertScreen extends StatefulWidget {
  const FindExpertScreen({super.key});

  @override
  State<FindExpertScreen> createState() => _FindExpertScreenState();
}

class _FindExpertScreenState extends State<FindExpertScreen> {
  final _searchController = TextEditingController();
  String _selectedChip = 'All';

  static const _filterChips = [
    'All',
    'Video',
    'In-person',
    'Recovery',
    'Counselling',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesChip(ExpertProfile e) {
    switch (_selectedChip) {
      case 'Video':
        return e.formats.contains(ConsultationFormat.video);
      case 'In-person':
        return e.formats.contains(ConsultationFormat.inPerson);
      case 'Recovery':
        return e.expertise.any((x) => x.toLowerCase().contains('recovery')) ||
            e.specialisation.toLowerCase().contains('recovery');
      case 'Counselling':
        return e.expertise.any((x) => x.toLowerCase().contains('counsell')) ||
            e.specialisation.toLowerCase().contains('counsell') ||
            e.specialisation.toLowerCase().contains('psychologist');
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider =
        maybeWatchSettingsProvider<SupportCommunityProvider>(context);
    final experts = provider?.experts ?? const <ExpertProfile>[];

    final query = _searchController.text.trim().toLowerCase();
    final filtered = experts.where((e) {
      final matchesQuery = query.isEmpty ||
          e.name.toLowerCase().contains(query) ||
          e.specialisation.toLowerCase().contains(query) ||
          e.introduction.toLowerCase().contains(query) ||
          e.expertise.any((x) => x.toLowerCase().contains(query));
      return matchesQuery && _matchesChip(e);
    }).toList();

    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);

    return Scaffold(
      backgroundColor: settingsBgColor(context),
      appBar: buildWireframeAppBar(
        context,
        title: 'Find an Expert',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const MyConsultationsScreen(),
                ),
              ),
              child: const Text(
                'Consultations',
                style: TextStyle(
                  color: AppColors.accentCyan,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
              children: [
                WireframeSearchInput(
                  controller: _searchController,
                  hintText: 'Search by name or specialisation',
                  onChanged: (_) => setState(() {}),
                  onClear: () {
                    _searchController.clear();
                    setState(() {});
                  },
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _filterChips.map((chip) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: WireframeFilterChip(
                          label: chip,
                          selected: _selectedChip == chip,
                          onTap: () => setState(() => _selectedChip = chip),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 14),
                if (filtered.isNotEmpty &&
                    (provider?.usesPreviewSamples ?? false))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      'ILLUSTRATIVE DIRECTORY EXAMPLES',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                        color: muted,
                      ),
                    ),
                  ),
                if (filtered.isEmpty)
                  WireframeGroupBox(
                    radius: 16,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 34,
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: wireframeTintBg(context),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.person_search_outlined,
                                color: ink,
                                size: 24,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              experts.isEmpty
                                  ? 'No experts available yet'
                                  : 'No matching experts found',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              experts.isEmpty
                                  ? 'Available professionals will appear here once the directory service is connected.'
                                  : 'Try clearing some filters or searching another specialisation.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: muted,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                else
                  for (var i = 0; i < filtered.length; i++) ...[
                    _ExpertCard(expert: filtered[i]),
                    if (i < filtered.length - 1) const SizedBox(height: 12),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExpertCard extends StatelessWidget {
  final ExpertProfile expert;

  const _ExpertCard({required this.expert});

  @override
  Widget build(BuildContext context) {
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);
    final body = wireframeBodyColor(context);
    final subTitleLine = expert.specialisation.isNotEmpty
        ? expert.specialisation
        : expert.expertise.join(' · ');
    final formatText = expert.formats.map((f) => f.shortLabel).join(' · ');

    return Material(
      color: wireframeSurfaceColor(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: wireframeBorderColor(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ExpertProfileScreen(expert: expert),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: wireframeTintBg(context),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.accentCyan),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _expertInitials(expert.name),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: ink,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          expert.name,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                        if (subTitleLine.isNotEmpty) ...[
                          const SizedBox(height: 1),
                          Text(
                            subTitleLine,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accentCyan,
                            ),
                          ),
                        ],
                        if (expert.introduction.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            expert.introduction,
                            style: TextStyle(
                              fontSize: 12,
                              color: muted,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const WireframeFullDivider(),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    formatText,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: body,
                    ),
                  ),
                  Text(
                    'View profile →',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Screen 3 — Expert Profile (concise, scannable, no invented fees or disclaimers).
class ExpertProfileScreen extends StatelessWidget {
  final ExpertProfile expert;

  const ExpertProfileScreen({super.key, required this.expert});

  Widget _infoBlock(
    BuildContext context, {
    required String label,
    required String value,
    bool boldValue = false,
  }) {
    final muted = wireframeMutedColor(context);
    final body = wireframeBodyColor(context);

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: boldValue ? FontWeight.w600 : FontWeight.w400,
              color: body,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);
    final focusText = expert.about.isNotEmpty
        ? expert.about
        : expert.expertise.join(' · ');

    return WireframePageScaffold(
      title: expert.name,
      children: [
        const SizedBox(height: 6),
        Center(
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: wireframeTintBg(context),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.accentCyan, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  _expertInitials(expert.name),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                expert.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              if (expert.specialisation.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  expert.specialisation,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accentCyan,
                  ),
                ),
              ],
              if (expert.introduction.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  expert.introduction,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: muted,
                    height: 1.45,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        WireframeGroupBox(
          children: [
            if (focusText.isNotEmpty)
              _infoBlock(
                context,
                label: 'AREAS OF FOCUS',
                value: focusText,
                boldValue: true,
              ),
            if (expert.experience.isNotEmpty) ...[
              if (focusText.isNotEmpty) const WireframeFullDivider(),
              _infoBlock(
                context,
                label: 'EXPERIENCE',
                value: expert.experience,
              ),
            ],
            if (focusText.isNotEmpty || expert.experience.isNotEmpty)
              const WireframeFullDivider(),
            _infoBlock(
              context,
              label: 'CONSULTATION FORMATS',
              value: expert.formats.map((f) => f.label).join(' · '),
              boldValue: true,
            ),
          ],
        ),
        const SizedBox(height: 18),
        WireframePrimaryButton(
          label: 'Request a consultation',
          onPressed: expert.formats.isEmpty
              ? null
              : () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ConsultationFormatScreen(expert: expert),
                    ),
                  ),
        ),
      ],
    );
  }
}

/// Screen 4 — Consultation Format selection (Video / In-person).
class ConsultationFormatScreen extends StatefulWidget {
  final ExpertProfile expert;

  const ConsultationFormatScreen({super.key, required this.expert});

  @override
  State<ConsultationFormatScreen> createState() =>
      _ConsultationFormatScreenState();
}

class _ConsultationFormatScreenState extends State<ConsultationFormatScreen> {
  late ConsultationFormat _selectedFormat;

  @override
  void initState() {
    super.initState();
    _selectedFormat = widget.expert.formats.first;
  }

  Widget _formatCard(ConsultationFormat fmt) {
    final selected = _selectedFormat == fmt;
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);
    final body = wireframeBodyColor(context);
    final isVideo = fmt == ConsultationFormat.video;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: selected
            ? wireframeTintBg(context)
            : wireframeSurfaceColor(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected
                ? AppColors.accentCyan
                : wireframeBorderColor(context),
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() => _selectedFormat = fmt),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: selected
                        ? wireframeSurfaceColor(context)
                        : settingsBgColor(context),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isVideo ? Icons.videocam_outlined : Icons.place_outlined,
                    size: 20,
                    color: ink,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            fmt.label,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: wireframeSurfaceColor(context),
                              border: Border.all(
                                color: selected
                                    ? ink
                                    : wireframeOutlineBorderColor(context),
                                width: selected ? 4.5 : 1.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isVideo
                            ? 'Meet privately from your phone or computer.'
                            : 'Meet at an available consultation location.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: selected ? body : muted,
                          height: 1.35,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final muted = wireframeMutedColor(context);

    return WireframePageScaffold(
      title: 'Consultation Format',
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Text(
            'Choose how you would like to meet with ${widget.expert.name}.',
            style: TextStyle(fontSize: 14, color: muted),
          ),
        ),
        for (final fmt in widget.expert.formats) _formatCard(fmt),
        const SizedBox(height: 12),
        WireframePrimaryButton(
          label: 'Continue',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ConsultationDateTimeScreen(
                expert: widget.expert,
                format: _selectedFormat,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Screen 5 — Choose Date and Time (interactive calendar strip & time slots).
class ConsultationDateTimeScreen extends StatefulWidget {
  final ExpertProfile expert;
  final ConsultationFormat format;
  final String? reschedulingAppointmentId;
  final DateTime? initialDate;

  const ConsultationDateTimeScreen({
    super.key,
    required this.expert,
    required this.format,
    this.reschedulingAppointmentId,
    this.initialDate,
  });

  @override
  State<ConsultationDateTimeScreen> createState() =>
      _ConsultationDateTimeScreenState();
}

class _ConsultationDateTimeScreenState
    extends State<ConsultationDateTimeScreen> {
  static const _fallbackSlots = ['10:00 AM', '11:30 AM', '2:00 PM', '4:30 PM'];
  late DateTime _selectedDate;
  late String _selectedTimeSlot;

  List<String> get _slots => widget.expert.availableTimeSlots.isNotEmpty
      ? widget.expert.availableTimeSlots
      : _fallbackSlots;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final base = DateTime(now.year, now.month, now.day);
    final init = widget.initialDate;
    _selectedDate = (init != null && !init.isBefore(base))
        ? DateTime(init.year, init.month, init.day)
        : base.add(const Duration(days: 1));
    _selectedTimeSlot = _slots.first;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final base = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(base) ? base : _selectedDate,
      firstDate: base,
      lastDate: base.add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  List<DateTime> _currentWeekDays() {
    final monday =
        _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
    return List.generate(7, (i) => monday.add(Duration(days: i)));
  }

  @override
  Widget build(BuildContext context) {
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekDays = _currentWeekDays();
    const dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final dateShort = DateFormat('EEE, MMM d').format(_selectedDate);
    final summaryText = 'Selected: $dateShort at $_selectedTimeSlot';

    return WireframePageScaffold(
      title: 'Date and Time',
      children: [
        WireframeGroupBox(
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              DateFormat('MMMM y').format(_selectedDate),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(Icons.calendar_today_outlined,
                                size: 14, color: ink),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            'Local time',
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 28,
                              minHeight: 28,
                            ),
                            tooltip: 'Previous week',
                            onPressed: () {
                              final prev = _selectedDate
                                  .subtract(const Duration(days: 7));
                              setState(() {
                                _selectedDate =
                                    prev.isBefore(today) ? today : prev;
                              });
                            },
                            icon: Icon(Icons.chevron_left_rounded,
                                size: 18, color: muted),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 28,
                              minHeight: 28,
                            ),
                            tooltip: 'Next week',
                            onPressed: () {
                              setState(() {
                                _selectedDate =
                                    _selectedDate.add(const Duration(days: 7));
                              });
                            },
                            icon: Icon(Icons.chevron_right_rounded,
                                size: 18, color: muted),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (var i = 0; i < 7; i++)
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                dayLabels[i],
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: muted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Builder(builder: (_) {
                                final d = weekDays[i];
                                final isPast = d.isBefore(today);
                                final isSelected = d.year == _selectedDate.year &&
                                    d.month == _selectedDate.month &&
                                    d.day == _selectedDate.day;
                                return InkWell(
                                  onTap: isPast
                                      ? null
                                      : () => setState(() => _selectedDate = d),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    width: double.infinity,
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 7),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.primaryBlue
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '${d.day}',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? Colors.white
                                            : (isPast
                                                ? muted.withValues(alpha: 0.45)
                                                : ink),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'EXAMPLE TIME SLOTS (ILLUSTRATIVE)',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
            color: muted,
          ),
        ),
        const SizedBox(height: 8),
        for (var row = 0; row < (_slots.length / 2).ceil(); row++) ...[
          Row(
            children: [
              for (var col = 0; col < 2; col++) ...[
                if (col > 0) const SizedBox(width: 8),
                Expanded(
                  child: (row * 2 + col) < _slots.length
                      ? _TimeSlotTile(
                          label: _slots[row * 2 + col],
                          selected:
                              _selectedTimeSlot == _slots[row * 2 + col],
                          onTap: () => setState(
                            () => _selectedTimeSlot = _slots[row * 2 + col],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: wireframeTintBg(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.accentCyan),
          ),
          child: Text(
            summaryText,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: ink,
            ),
          ),
        ),
        const SizedBox(height: 18),
        WireframePrimaryButton(
          label: widget.reschedulingAppointmentId != null
              ? 'Save new date'
              : 'Continue',
          onPressed: () {
            if (widget.reschedulingAppointmentId != null) {
              maybeReadSettingsProvider<SupportCommunityProvider>(context)
                  ?.rescheduleAppointmentDraft(
                widget.reschedulingAppointmentId!,
                date: _selectedDate,
                timeLabel: _selectedTimeSlot,
              );
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Updated in UI preview. Rescheduling requires a connected booking backend.',
                    ),
                  ),
                );
              Navigator.of(context).pop();
              return;
            }
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ConsultationRequestScreen(
                  expert: widget.expert,
                  format: widget.format,
                  selectedDate: _selectedDate,
                  selectedTimeSlot: _selectedTimeSlot,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _TimeSlotTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TimeSlotTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ink = wireframeInkColor(context);
    final body = wireframeBodyColor(context);

    return Material(
      color: selected
          ? wireframeTintBg(context)
          : wireframeSurfaceColor(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(99),
        side: BorderSide(
          color: selected
              ? AppColors.accentCyan
              : wireframeOutlineBorderColor(context),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected ? ink : body,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Screen 6 — Consultation Request review & optional message.
class ConsultationRequestScreen extends StatefulWidget {
  final ExpertProfile expert;
  final ConsultationFormat format;
  final DateTime selectedDate;
  final String? selectedTimeSlot;

  const ConsultationRequestScreen({
    super.key,
    required this.expert,
    required this.format,
    required this.selectedDate,
    this.selectedTimeSlot,
  });

  @override
  State<ConsultationRequestScreen> createState() =>
      _ConsultationRequestScreenState();
}

class _ConsultationRequestScreenState extends State<ConsultationRequestScreen> {
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Widget _summaryRow(
    BuildContext context, {
    required String label,
    required String value,
    bool boldPrimary = false,
  }) {
    final muted = wireframeMutedColor(context);
    final ink = wireframeInkColor(context);
    final body = wireframeBodyColor(context);

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: muted,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: boldPrimary ? 14.5 : 14,
              fontWeight: boldPrimary ? FontWeight.w700 : FontWeight.w600,
              color: boldPrimary ? ink : body,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final body = wireframeBodyColor(context);
    final muted = wireframeMutedColor(context);
    final dateText = DateFormat('EEE, MMM d, y').format(widget.selectedDate);
    final timeText = widget.selectedTimeSlot ?? '10:00 AM';

    return WireframePageScaffold(
      title: 'Consultation Request',
      children: [
        WireframeGroupBox(
          children: [
            _summaryRow(
              context,
              label: 'EXPERT',
              value: widget.expert.name,
              boldPrimary: true,
            ),
            const WireframeFullDivider(),
            _summaryRow(
              context,
              label: 'FORMAT',
              value: widget.format.label,
            ),
            const WireframeFullDivider(),
            _summaryRow(
              context,
              label: 'DATE & TIME',
              value: '$dateText · $timeText',
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Message to expert (optional)',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: body,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: wireframeSurfaceColor(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: wireframeOutlineBorderColor(context)),
          ),
          child: TextField(
            controller: _messageController,
            maxLines: 3,
            style: TextStyle(fontSize: 13.5, color: body),
            decoration: InputDecoration(
              hintText: "Share what you'd like to discuss...",
              hintStyle: TextStyle(fontSize: 13.5, color: muted),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
        const SizedBox(height: 18),
        WireframePrimaryButton(
          label: 'Submit request',
          onPressed: () {
            maybeReadSettingsProvider<SupportCommunityProvider>(context)
                ?.addAppointmentRequestDraft(
              expert: widget.expert,
              format: widget.format,
              date: widget.selectedDate,
              timeLabel: timeText,
              notes: _messageController.text,
            );
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => RequestSubmittedScreen(
                  expert: widget.expert,
                  format: widget.format,
                  selectedDate: widget.selectedDate,
                  selectedTimeSlot: timeText,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Screen 7 — Request Submitted (clearly awaiting response).
class RequestSubmittedScreen extends StatelessWidget {
  final ExpertProfile expert;
  final ConsultationFormat format;
  final DateTime selectedDate;
  final String selectedTimeSlot;

  const RequestSubmittedScreen({
    super.key,
    required this.expert,
    required this.format,
    required this.selectedDate,
    required this.selectedTimeSlot,
  });

  Widget _kvRow(
    BuildContext context, {
    required String label,
    required String value,
    Color? valueColor,
    FontWeight weight = FontWeight.w600,
  }) {
    final muted = wireframeMutedColor(context);
    final body = wireframeBodyColor(context);

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 13.5, color: muted)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: weight,
                color: valueColor ?? body,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);
    final dateText = DateFormat('MMM d').format(selectedDate);

    return WireframePageScaffold(
      title: 'Request Submitted',
      children: [
        const SizedBox(height: 16),
        Center(
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: wireframeTintBg(context),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.accentCyan),
                ),
                child: Icon(Icons.check_rounded, size: 28, color: ink),
              ),
              const SizedBox(height: 12),
              Text(
                'Consultation request sent',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Your request is awaiting a response. You'll be notified once the schedule is reviewed.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  color: muted,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        WireframeGroupBox(
          children: [
            _kvRow(
              context,
              label: 'Expert',
              value: expert.name,
              valueColor: ink,
              weight: FontWeight.w700,
            ),
            const WireframeFullDivider(),
            _kvRow(context, label: 'Format', value: format.label),
            const WireframeFullDivider(),
            _kvRow(
              context,
              label: 'Requested time',
              value: '$dateText · $selectedTimeSlot',
            ),
            const WireframeFullDivider(),
            _kvRow(
              context,
              label: 'Status',
              value: 'Awaiting response',
              valueColor: AppColors.accentCyan,
              weight: FontWeight.w700,
            ),
          ],
        ),
        const SizedBox(height: 20),
        WireframePrimaryButton(
          label: 'View My Consultations',
          onPressed: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const MyConsultationsScreen(),
            ),
          ),
        ),
      ],
    );
  }
}

typedef MyAppointmentsScreen = MyConsultationsScreen;
typedef AppointmentDetailsScreen = ConsultationDetailsScreen;

/// Screen 8 — My Consultations (grouped Upcoming & Previous list or clean Empty state).
class MyConsultationsScreen extends StatelessWidget {
  const MyConsultationsScreen({super.key});

  Widget _consultationRow(
    BuildContext context,
    AppointmentRecord item, {
    required bool isUpcoming,
  }) {
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);
    final statusLabel = item.isCancelled
        ? 'Cancelled'
        : (item.isPast ? 'Completed' : 'Pending response');
    final statusColor = isUpcoming ? AppColors.accentCyan : muted;

    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ConsultationDetailsScreen(appointment: item),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isUpcoming
                    ? wireframeTintBg(context)
                    : settingsBgColor(context),
                shape: BoxShape.circle,
                border: isUpcoming
                    ? null
                    : Border.all(color: wireframeBorderColor(context)),
              ),
              alignment: Alignment.center,
              child: Text(
                _expertInitials(item.expert.name),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.expert.name,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${DateFormat('MMM d').format(item.date)} · ${item.timeLabel} · ${item.format.shortLabel}',
                    style: TextStyle(fontSize: 12.5, color: muted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    statusLabel,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: muted, size: 18),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider =
        maybeWatchSettingsProvider<SupportCommunityProvider>(context);
    final all = provider?.appointments ?? const <AppointmentRecord>[];
    final upcoming = all.where((a) => !a.isPast && !a.isCancelled).toList();
    final previous = all.where((a) => a.isPast || a.isCancelled).toList();

    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);

    return WireframePageScaffold(
      title: 'My Consultations',
      children: [
        if (all.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 48, 12, 24),
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: wireframeTintBg(context),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.calendar_today_outlined,
                    size: 22,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'No consultations yet',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Browse available experts to request your first consultation.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: muted),
                ),
                const SizedBox(height: 20),
                WireframePrimaryButton(
                  label: 'Find an expert',
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => const FindExpertScreen(),
                    ),
                  ),
                ),
              ],
            ),
          )
        else ...[
          if (upcoming.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'UPCOMING',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: muted,
                ),
              ),
            ),
            WireframeGroupBox(
              children: [
                for (var i = 0; i < upcoming.length; i++) ...[
                  if (i > 0) const WireframeFullDivider(),
                  _consultationRow(context, upcoming[i], isUpcoming: true),
                ],
              ],
            ),
            const SizedBox(height: 18),
          ],
          if (previous.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'PREVIOUS',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: muted,
                ),
              ),
            ),
            WireframeGroupBox(
              children: [
                for (var i = 0; i < previous.length; i++) ...[
                  if (i > 0) const WireframeFullDivider(),
                  _consultationRow(context, previous[i], isUpcoming: false),
                ],
              ],
            ),
          ],
        ],
      ],
    );
  }
}

/// Screen 9 — Consultation Details (Reschedule routes back to Date & Time, Cancel confirmation).
class ConsultationDetailsScreen extends StatelessWidget {
  final AppointmentRecord appointment;

  const ConsultationDetailsScreen({super.key, required this.appointment});

  Widget _detailRow(
    BuildContext context, {
    required String label,
    required String value,
    Color? valueColor,
    FontWeight weight = FontWeight.w500,
  }) {
    final muted = wireframeMutedColor(context);
    final body = wireframeBodyColor(context);

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: muted,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: weight,
              color: valueColor ?? body,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider =
        maybeWatchSettingsProvider<SupportCommunityProvider>(context);
    final current = provider?.appointmentById(appointment.id) ?? appointment;

    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);

    final statusText = current.isCancelled
        ? 'Cancelled'
        : (current.isPast ? 'Completed' : 'Request awaiting response');
    final statusColor = (!current.isCancelled && !current.isPast)
        ? AppColors.accentCyan
        : muted;

    return WireframePageScaffold(
      title: 'Consultation Details',
      children: [
        WireframeGroupBox(
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: wireframeTintBg(context),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _expertInitials(current.expert.name),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          current.expert.name,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                        if (current.expert.specialisation.isNotEmpty)
                          Text(
                            current.expert.specialisation,
                            style: TextStyle(fontSize: 12.5, color: muted),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const WireframeFullDivider(),
            _detailRow(
              context,
              label: 'STATUS',
              value: statusText,
              valueColor: statusColor,
              weight: FontWeight.w700,
            ),
            const WireframeFullDivider(),
            _detailRow(
              context,
              label: 'FORMAT',
              value: current.format.label,
            ),
            const WireframeFullDivider(),
            _detailRow(
              context,
              label: 'DATE & TIME',
              value:
                  '${DateFormat('EEE, MMM d, y').format(current.date)} · ${current.timeLabel}',
            ),
            if (current.notes.isNotEmpty) ...[
              const WireframeFullDivider(),
              _detailRow(
                context,
                label: 'MESSAGE',
                value: current.notes,
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        if (!current.isCancelled && !current.isPast) ...[
          WireframeOutlineButton(
            label: 'Reschedule request',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ConsultationDateTimeScreen(
                  expert: current.expert,
                  format: current.format,
                  reschedulingAppointmentId: current.id,
                  initialDate: current.date,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          WireframeOutlineButton(
            label: 'Cancel request',
            textColor: AppColors.danger,
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: settingsSurfaceColor(ctx),
                  title: const Text('Cancel consultation?'),
                  content: const Text(
                    'Confirm cancellation of this consultation request.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text('Keep'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.danger,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Cancel'),
                    ),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {
                maybeReadSettingsProvider<SupportCommunityProvider>(context)
                    ?.cancelAppointmentDraft(current.id);
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ],
    );
  }
}
