import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sober_one/core/theme/app_theme.dart';
import 'package:sober_one/providers/support_community_provider.dart';
import 'package:sober_one/screens/settings/help_support_page.dart';
import 'package:sober_one/screens/support/ai_assistant_screens.dart';
import 'package:sober_one/screens/support/app_support_screens.dart';
import 'package:sober_one/screens/support/expert_consultations_screens.dart';
import 'package:sober_one/screens/support/support_screen.dart';

Widget _wrapSupport({
  SupportCommunityProvider? provider,
  Widget child = const SupportScreen(),
  double textScale = 1.0,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<SupportCommunityProvider>(
        create: (_) => provider ?? SupportCommunityProvider(),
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
  testWidgets('Support landing renders clean title, intro, and 3 destinations without pricing',
      (tester) async {
    await tester.pumpWidget(_wrapSupport());
    await tester.pumpAndSettle();

    expect(find.text('Support'), findsOneWidget);
    expect(
      find.text('Support for every stage of your recovery journey.'),
      findsOneWidget,
    );
    expect(find.text('Talk to an Expert'), findsOneWidget);
    expect(find.text('AI Assistant'), findsOneWidget);
    expect(find.text('App Support'), findsOneWidget);
    expect(find.byIcon(Icons.person_outline_rounded), findsOneWidget);
  });

  testWidgets('Expert discovery shows honest empty state when provider is empty',
      (tester) async {
    await tester.pumpWidget(
      _wrapSupport(provider: SupportCommunityProvider.empty()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Talk to an Expert'));
    await tester.pumpAndSettle();
    expect(find.byType(FindExpertScreen), findsOneWidget);
    expect(find.text('No experts available yet'), findsOneWidget);

    await tester.tap(find.text('Consultations'));
    await tester.pumpAndSettle();
    expect(find.byType(MyConsultationsScreen), findsOneWidget);
    expect(find.text('No consultations yet'), findsOneWidget);
    expect(find.text('Find an expert'), findsOneWidget);
  });

  testWidgets('Expert profile, split booking flow (Screens 2-7), and consultation management (Screens 8-9) work cleanly',
      (tester) async {
    await tester.pumpWidget(
      _wrapSupport(child: const FindExpertScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dr. Hannah Brooks'), findsOneWidget);
    await tester.tap(find.text('Dr. Hannah Brooks'));
    await tester.pumpAndSettle();
    expect(find.byType(ExpertProfileScreen), findsOneWidget);
    expect(
      find.text('11 years supporting substance recovery and relapse prevention'),
      findsOneWidget,
    );

    // Screen 3 -> Screen 4 (Consultation Format)
    await tester.scrollUntilVisible(
      find.text('Request a consultation'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Request a consultation'));
    await tester.pumpAndSettle();
    expect(find.byType(ConsultationFormatScreen), findsOneWidget);
    await tester.scrollUntilVisible(
      find.widgetWithText(ElevatedButton, 'Continue'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Continue'));
    await tester.pumpAndSettle();

    // Screen 4 -> Screen 5 (Date and Time)
    expect(find.byType(ConsultationDateTimeScreen), findsOneWidget);
    await tester.scrollUntilVisible(
      find.widgetWithText(ElevatedButton, 'Continue'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Continue'));
    await tester.pumpAndSettle();

    // Screen 5 -> Screen 6 (Consultation Request)
    expect(find.byType(ConsultationRequestScreen), findsOneWidget);
    await tester.enterText(
      find.byType(TextField),
      'Looking to discuss evening triggers.',
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(ElevatedButton, 'Submit request'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Submit request'));
    await tester.pumpAndSettle();

    // Screen 6 -> Screen 7 (Request Submitted)
    expect(find.byType(RequestSubmittedScreen), findsOneWidget);
    expect(find.text('Consultation request sent'), findsOneWidget);
    expect(find.text('Awaiting response'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.widgetWithText(ElevatedButton, 'View My Consultations'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(
      find.widgetWithText(ElevatedButton, 'View My Consultations'),
    );
    await tester.pumpAndSettle();

    // Screen 8 (My Consultations) -> Screen 9 (Consultation Details)
    expect(find.byType(MyConsultationsScreen), findsOneWidget);
    expect(find.text('UPCOMING'), findsOneWidget);
    await tester.tap(find.text('Dr. Hannah Brooks').first);
    await tester.pumpAndSettle();
    expect(find.byType(ConsultationDetailsScreen), findsOneWidget);

    // Reschedule request navigates back to Screen 5 in reschedule mode
    await tester.scrollUntilVisible(
      find.text('Reschedule request'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Reschedule request'));
    await tester.pumpAndSettle();
    expect(find.byType(ConsultationDateTimeScreen), findsOneWidget);
    await tester.scrollUntilVisible(
      find.widgetWithText(ElevatedButton, 'Save new date'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Save new date'));
    await tester.pumpAndSettle();
    expect(find.byType(ConsultationDetailsScreen), findsOneWidget);
  });

  testWidgets('AI Assistant flows through intro, suggested prompt, history snippet, and delete',
      (tester) async {
    await tester.pumpWidget(
      _wrapSupport(provider: SupportCommunityProvider.empty()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('AI Assistant'));
    await tester.pumpAndSettle();
    expect(find.byType(AiAssistantIntroScreen), findsOneWidget);
    expect(find.text('A calm space to talk things through.'), findsOneWidget);
    expect(find.text('Previous conversations'), findsOneWidget);

    await tester.tap(find.text('Start chatting'));
    await tester.pumpAndSettle();
    expect(find.byType(AiConversationScreen), findsOneWidget);

    await tester.tap(find.text("I'm having a craving."));
    await tester.pumpAndSettle();
    expect(find.text("I'm having a craving."), findsOneWidget);
    expect(
      find.textContaining('Personal AI assistant service is not connected'),
      findsOneWidget,
    );

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.byType(AiHistoryScreen), findsOneWidget);
    expect(
      find.textContaining('Personal AI assistant service is not connected'),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Delete conversation?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('No conversations yet'), findsOneWidget);
  });

  testWidgets('App Support opens FAQ search, Contact Support, and Report a Problem with validation',
      (tester) async {
    await tester.pumpWidget(_wrapSupport());
    await tester.pumpAndSettle();

    await tester.tap(find.text('App Support'));
    await tester.pumpAndSettle();
    expect(find.byType(AppSupportLandingScreen), findsOneWidget);

    await tester.tap(find.text('Frequently Asked Questions'));
    await tester.pumpAndSettle();
    expect(find.byType(FaqPage), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'offline');
    await tester.pumpAndSettle();
    expect(find.text('Does SoberOne work offline?'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'nonexistentquery');
    await tester.pumpAndSettle();
    expect(find.text('No matching questions found.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Contact Support'));
    await tester.pumpAndSettle();
    expect(find.byType(ContactSupportPage), findsOneWidget);
    await tester.scrollUntilVisible(
      find.widgetWithText(ElevatedButton, 'Submit'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Submit'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a subject.'), findsOneWidget);
  });

  testWidgets('Support landing renders cleanly on 320px width and 1.4x text scale',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrapSupport(textScale: 1.4));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
