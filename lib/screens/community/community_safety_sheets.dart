import 'package:flutter/material.dart';
import '../settings/settings_widgets.dart';
import '../support/support_community_chrome.dart';

const List<String> kCommunityReportReasons = [
  'Harassment or bullying',
  'Inappropriate content',
  'Dangerous advice',
  'Scam or exploitation',
  'Sharing personal information',
  'Other',
];

/// Screen 31 — Report Member or Content shared sheet matching wireframe layout.
Future<void> showReportConcernSheet(
  BuildContext context, {
  required String targetLabel,
}) async {
  String selectedReason = kCommunityReportReasons.first;
  final detailsController = TextEditingController();

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: settingsBgColor(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (modalCtx, setSheetState) {
        final ink = wireframeInkColor(modalCtx);
        final muted = wireframeMutedColor(modalCtx);
        final body = wireframeBodyColor(modalCtx);

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              18,
              18,
              18,
              MediaQuery.of(modalCtx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Report a Concern',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tell us why $targetLabel needs review.',
                    style: TextStyle(fontSize: 13.5, color: muted),
                  ),
                  const SizedBox(height: 14),
                  WireframeGroupBox(
                    children: [
                      for (var i = 0; i < kCommunityReportReasons.length; i++) ...[
                        if (i > 0) const WireframeFullDivider(),
                        InkWell(
                          onTap: () => setSheetState(
                            () => selectedReason = kCommunityReportReasons[i],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    kCommunityReportReasons[i],
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: ink,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: wireframeSurfaceColor(modalCtx),
                                    border: Border.all(
                                      color: selectedReason ==
                                              kCommunityReportReasons[i]
                                          ? ink
                                          : wireframeOutlineBorderColor(
                                              modalCtx,
                                            ),
                                      width: selectedReason ==
                                              kCommunityReportReasons[i]
                                          ? 4.5
                                          : 1.2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: wireframeSurfaceColor(modalCtx),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: wireframeOutlineBorderColor(modalCtx),
                      ),
                    ),
                    child: TextField(
                      controller: detailsController,
                      maxLines: 2,
                      style: TextStyle(fontSize: 13.5, color: body),
                      decoration: InputDecoration(
                        hintText: 'Additional details (optional)...',
                        hintStyle: TextStyle(fontSize: 13.5, color: muted),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: WireframeOutlineButton(
                          label: 'Cancel',
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: WireframePrimaryButton(
                          label: 'Submit report',
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Report preview completed. Moderator delivery awaits backend moderation.',
                                  ),
                                ),
                              );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );

  detailsController.dispose();
}

/// Screen 32 — Block Member confirmation dialog matching wireframe card.
Future<bool> showBlockMemberDialog(
  BuildContext context, {
  required String memberDisplayName,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      final ink = wireframeInkColor(ctx);
      final muted = wireframeMutedColor(ctx);

      return Dialog(
        backgroundColor: wireframeSurfaceColor(ctx),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: wireframeBorderColor(ctx)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: wireframeTintBg(ctx),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.shield_outlined, size: 22, color: ink),
              ),
              const SizedBox(height: 14),
              Text(
                'Block $memberDisplayName?',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "You won't be matched with this member in Live Chat, and their interactions will be hidden where community blocking applies.",
                style: TextStyle(
                  fontSize: 13.5,
                  color: muted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: WireframeOutlineButton(
                      label: 'Cancel',
                      onPressed: () => Navigator.of(ctx).pop(false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: WireframeDangerButton(
                      label: 'Block member',
                      onPressed: () => Navigator.of(ctx).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );

  if (confirmed == true && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Block action noted in UI preview for $memberDisplayName.',
          ),
        ),
      );
    return true;
  }
  return false;
}
