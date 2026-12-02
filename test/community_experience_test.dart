import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sober_one/core/theme/app_theme.dart';
import 'package:sober_one/providers/sobriety_provider.dart';
import 'package:sober_one/providers/support_community_provider.dart';
import 'package:sober_one/screens/community/community_screen.dart';
import 'package:sober_one/screens/community/groups_screens.dart';
import 'package:sober_one/screens/community/live_chat_screens.dart';

Widget _wrapCommunity({
  SupportCommunityProvider? provider,
  SobrietyProvider? sobriety,
  Widget child = const CommunityScreen(),
  double textScale = 1.0,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<SupportCommunityProvider>(
        create: (_) => provider ?? SupportCommunityProvider(),
      ),
      ChangeNotifierProvider<SobrietyProvider>(
        lazy: sobriety == null,
        create: (_) => sobriety ?? SobrietyProvider(),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      builder: (ctx, c) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: c ?? const SizedBox.shrink(),
      ),
      home: child,
    ),
  );
}

void main() {
  testWidgets('Community landing shows Live Chat and Groups destination cards cleanly',
      (tester) async {
    await tester.pumpWidget(_wrapCommunity());
    await tester.pumpAndSettle();

    expect(find.text('Community'), findsOneWidget);
    expect(
      find.text(
        'Connect privately one-to-one or join supportive recovery groups.',
      ),
      findsOneWidget,
    );
    expect(find.text('Live Chat'), findsOneWidget);
    expect(find.text('Open Live Chat'), findsOneWidget);
    expect(find.text('Groups'), findsOneWidget);
    expect(find.text('Explore Groups'), findsOneWidget);
    expect(find.text('Publish Story'), findsNothing);
  });

  testWidgets('Live chat topic selection, anonymous identity, matching waiting screen, conversation, and end flow work cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sobriety = SobrietyProvider()..updateUserName('RealAccountName');

    await tester.pumpWidget(_wrapCommunity(sobriety: sobriety));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Live Chat'));
    await tester.pumpAndSettle();
    expect(find.byType(LiveChatIntroScreen), findsOneWidget);
    expect(find.text('One-to-one peer conversations.'), findsOneWidget);

    await tester.tap(find.text('Choose a topic'));
    await tester.pumpAndSettle();
    expect(find.byType(LiveChatTopicScreen), findsOneWidget);
    await tester.tap(find.text('Staying sober'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.byType(LiveChatIdentityScreen), findsOneWidget);
    // Registered account name must NOT appear as the suggested anonymous identity.
    expect(find.text('RealAccountName'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Continue'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(FindingMatchScreen), findsOneWidget);
    expect(find.text('Looking for someone to talk to...'), findsOneWidget);

    await tester.ensureVisible(find.text('Preview conversation screen'));
    await tester.tap(find.text('Preview conversation screen'));
    await tester.pumpAndSettle();
    expect(find.byType(LiveChatConversationScreen), findsOneWidget);

    // Open safety menu -> Report
    await tester.tap(find.byTooltip('Conversation options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();
    expect(find.text('Harassment or bullying'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Open safety menu -> Block
    await tester.tap(find.byTooltip('Conversation options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();
    expect(find.text('Block member'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Open safety menu -> End chat
    await tester.tap(find.text('End'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'End chat'));
    await tester.pumpAndSettle();

    expect(find.byType(LiveChatEndedScreen), findsOneWidget);
    expect(find.text('Conversation ended.'), findsOneWidget);
    expect(find.text('Helpful'), findsOneWidget);
    await tester.tap(find.text('Helpful'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Groups explore directory, empty state, creation validation, details, requests, and members work cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Default populated preview groups
    await tester.pumpWidget(_wrapCommunity());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore Groups'));
    await tester.pumpAndSettle();
    expect(find.byType(ExploreGroupsScreen), findsOneWidget);
    expect(find.text('Evening Check-In Circle'), findsOneWidget);

    // Empty state check + Create Group flow
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      _wrapCommunity(provider: SupportCommunityProvider.empty()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore Groups'));
    await tester.pumpAndSettle();
    expect(find.text('No groups available yet'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Create a group'));
    await tester.pumpAndSettle();
    expect(find.byType(CreateGroupScreen), findsOneWidget);

    // Submit empty -> validation error
    await tester.scrollUntilVisible(
      find.widgetWithText(ElevatedButton, 'Create group'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create group'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a group name (at least 3 characters).'),
      findsOneWidget,
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Evening Check Circle');
    await tester.enterText(
      fields.at(1),
      'Supportive check-in space for quiet evenings.',
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(ElevatedButton, 'Create group'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create group'));
    await tester.pumpAndSettle();

    expect(find.byType(GroupDetailsScreen), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Manage group'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Manage group'));
    await tester.pumpAndSettle();
    expect(find.byType(GroupManagementScreen), findsOneWidget);

    await tester.tap(find.text('Membership requests'));
    await tester.pumpAndSettle();
    expect(find.byType(MembershipRequestsScreen), findsOneWidget);
    expect(find.text('GentleMeadow19'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Group members & moderators'));
    await tester.pumpAndSettle();
    expect(find.byType(GroupMembersScreen), findsOneWidget);
    expect(find.text('MANAGERS'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edit group info & image'));
    await tester.pumpAndSettle();
    expect(find.byType(EditGroupScreen), findsOneWidget);
  });

  testWidgets('Community landing renders without overflow on 320px width and 1.4x text scale',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrapCommunity(textScale: 1.4));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
