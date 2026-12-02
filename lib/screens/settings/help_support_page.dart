import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../support/support_community_chrome.dart';
import 'settings_widgets.dart';

/// Help & support screen reused by Settings.
/// Lists FAQs, Contact support, Report a problem, Terms of service, and Privacy.
class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsPageShell(
      title: 'Help & support',
      children: [
        SettingsGroupContainer(
          children: [
            SettingsRow(
              icon: Icons.quiz_outlined,
              title: 'Frequently asked questions',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const FaqPage()),
              ),
            ),
            const SettingsDivider(),
            SettingsRow(
              icon: Icons.support_agent_rounded,
              title: 'Contact support',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ContactSupportPage(),
                ),
              ),
            ),
            const SettingsDivider(),
            SettingsRow(
              icon: Icons.bug_report_outlined,
              title: 'Report a problem',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ReportProblemPage(),
                ),
              ),
            ),
            const SettingsDivider(),
            SettingsRow(
              icon: Icons.description_outlined,
              title: 'Terms of service',
              onTap: () => showSoberOneLegalSheet(
                context,
                title: 'Terms of service',
                body:
                    'SoberOne is a private self-management and recovery-support companion. It is not a substitute for emergency medical care or licensed clinical treatment. If you are in immediate danger, contact local emergency services.',
              ),
            ),
            const SettingsDivider(),
            SettingsRow(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy policy',
              onTap: () => showSoberOneLegalSheet(
                context,
                title: 'Privacy policy',
                body:
                    'Your recovery entries, daily check-ins, craving logs, and trusted contacts remain private on your device. SoberOne does not sell personal information or share recovery activity with third parties.',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FaqEntry {
  final String category;
  final String question;
  final String answer;

  const _FaqEntry({
    required this.category,
    required this.question,
    required this.answer,
  });
}

/// Screen 14 — FAQs with search input and grouped `+` / `−` rows.
class FaqPage extends StatefulWidget {
  const FaqPage({super.key});

  @override
  State<FaqPage> createState() => _FaqPageState();
}

class _FaqPageState extends State<FaqPage> {
  final _searchController = TextEditingController();
  final Set<String> _expandedQuestions = {'Does SoberOne work offline?'};

  static const _entries = <_FaqEntry>[
    _FaqEntry(
      category: 'Using SoberOne',
      question: 'Does SoberOne work offline?',
      answer:
          'Yes. Your start dates, daily check-ins, SOS tools, and saved contacts stay stored on your device.',
    ),
    _FaqEntry(
      category: 'Using SoberOne',
      question: 'How do I track more than one goal?',
      answer:
          'Use the tracker selector from Today or Home to switch between or manage multiple recovery goals.',
    ),
    _FaqEntry(
      category: 'Privacy & Account',
      question: 'Who sees my check-in notes?',
      answer:
          'Your recovery check-ins, trigger logs, and trusted contacts stay private on your device and are never shared automatically.',
    ),
    _FaqEntry(
      category: 'Privacy & Account',
      question: 'Will logging out delete my recovery history?',
      answer:
          'No. Logging out returns you to sign in without erasing saved recovery progress on this device.',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);
    final query = _searchController.text.trim().toLowerCase();

    final filtered = _entries.where((e) {
      return query.isEmpty ||
          e.question.toLowerCase().contains(query) ||
          e.answer.toLowerCase().contains(query) ||
          e.category.toLowerCase().contains(query);
    }).toList();

    final grouped = <String, List<_FaqEntry>>{};
    for (final entry in filtered) {
      grouped.putIfAbsent(entry.category, () => []).add(entry);
    }

    return WireframePageScaffold(
      title: 'FAQs',
      children: [
        WireframeSearchInput(
          controller: _searchController,
          hintText: 'Search questions',
          onChanged: (_) => setState(() {}),
          onClear: () {
            _searchController.clear();
            setState(() {});
          },
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Column(
              children: [
                Icon(Icons.search_off_rounded, size: 36, color: muted),
                const SizedBox(height: 10),
                Text(
                  'No matching questions found.',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Try another search word.',
                  style: TextStyle(fontSize: 13.5, color: muted),
                ),
              ],
            ),
          )
        else
          for (final section in grouped.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 8),
              child: Text(
                section.key.toUpperCase(),
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: muted,
                ),
              ),
            ),
            WireframeGroupBox(
              children: [
                for (var i = 0; i < section.value.length; i++) ...[
                  if (i > 0) const WireframeFullDivider(),
                  _FaqRow(
                    entry: section.value[i],
                    expanded:
                        _expandedQuestions.contains(section.value[i].question),
                    onToggle: () {
                      setState(() {
                        final q = section.value[i].question;
                        if (!_expandedQuestions.remove(q)) {
                          _expandedQuestions.add(q);
                        }
                      });
                    },
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _FaqRow extends StatelessWidget {
  final _FaqEntry entry;
  final bool expanded;
  final VoidCallback onToggle;

  const _FaqRow({
    required this.entry,
    required this.expanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final ink = wireframeInkColor(context);
    final muted = wireframeMutedColor(context);

    return InkWell(
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    entry.question,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: expanded ? FontWeight.w700 : FontWeight.w600,
                      color: ink,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  expanded ? '−' : '+',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
              ],
            ),
            if (expanded) ...[
              const SizedBox(height: 6),
              Text(
                entry.answer,
                style: TextStyle(
                  fontSize: 12.5,
                  color: muted,
                  height: 1.45,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Screen 15 — Contact Support single-card form with optional attachment notice.
class ContactSupportPage extends StatefulWidget {
  const ContactSupportPage({super.key});

  @override
  State<ContactSupportPage> createState() => _ContactSupportPageState();
}

class _ContactSupportPageState extends State<ContactSupportPage> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  String? _statusMessage;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _statusMessage =
          'Support delivery is unavailable because no support service is connected yet. Nothing was sent.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final body = wireframeBodyColor(context);
    final muted = wireframeMutedColor(context);

    return WireframePageScaffold(
      title: 'Contact Support',
      children: [
        WireframeGroupBox(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Subject',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: body,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _subjectController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: 'Question about my account',
                      ),
                      validator: (val) => (val == null || val.trim().isEmpty)
                          ? 'Please enter a subject.'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Message',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: body,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _messageController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'How can we help?',
                      ),
                      validator: (val) =>
                          (val == null || val.trim().length < 10)
                              ? 'Please describe your question (at least 10 characters).'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    _OptionalAttachmentBox(
                      label: 'Add optional screenshot or file',
                      onTap: () {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text(
                                'File selection will be available when support upload is connected.',
                              ),
                            ),
                          );
                      },
                    ),
                    if (_statusMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _statusMessage!,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accentCyan,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    WireframePrimaryButton(
                      label: 'Submit',
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Your recovery entries are never attached unless you choose to include them.',
          style: TextStyle(fontSize: 11.5, color: muted),
        ),
      ],
    );
  }
}

/// Screen 16 — Report a Problem form.
class ReportProblemPage extends StatefulWidget {
  const ReportProblemPage({super.key});

  @override
  State<ReportProblemPage> createState() => _ReportProblemPageState();
}

class _ReportProblemPageState extends State<ReportProblemPage> {
  final _formKey = GlobalKey<FormState>();
  final _detailsController = TextEditingController();
  String _category = 'App performance or crash';
  String? _statusMessage;

  static const _categories = [
    'App performance or crash',
    'Login problem',
    'Notification problem',
    'Other',
  ];

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _statusMessage =
          'Problem report submission is unavailable until a support backend is connected. No personal recovery data was attached.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final body = wireframeBodyColor(context);
    final muted = wireframeMutedColor(context);

    return WireframePageScaffold(
      title: 'Report a Problem',
      children: [
        WireframeGroupBox(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Issue category',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: body,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      items: _categories
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: body,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _detailsController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText:
                            'Describe what happened and what screen you were on...',
                      ),
                      validator: (val) =>
                          (val == null || val.trim().length < 10)
                              ? 'Please include a short description (at least 10 characters).'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    _OptionalAttachmentBox(
                      label: 'Optional attachment',
                      onTap: () {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text(
                                'File selection will be available when support upload is connected.',
                              ),
                            ),
                          );
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Private recovery entries are never attached automatically.',
                      style: TextStyle(fontSize: 11.5, color: muted),
                    ),
                    if (_statusMessage != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _statusMessage!,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accentCyan,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    WireframePrimaryButton(
                      label: 'Submit report',
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OptionalAttachmentBox extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _OptionalAttachmentBox({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final muted = wireframeMutedColor(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: CustomPaint(
        painter: _DashedRectPainter(
          color: wireframeOutlineBorderColor(context),
          radius: 12,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Icon(Icons.attach_file_rounded, size: 16, color: muted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 12.5, color: muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double radius;

  const _DashedRectPainter({
    required this.color,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dashWidth = 5.0;
    const dashSpace = 4.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter oldDelegate) =>
      color != oldDelegate.color || radius != oldDelegate.radius;
}
