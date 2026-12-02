import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/sobriety_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/sos_provider.dart';
import 'providers/check_in_provider.dart';
import 'providers/community_provider.dart';
import 'providers/support_community_provider.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'services/auth_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LocalAuthService.hydrateSession();
  runApp(const SoberOneApp());
}

class SoberOneApp extends StatelessWidget {
  final AuthService authService;

  const SoberOneApp({
    super.key,
    this.authService = const LocalAuthService(),
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>.value(value: authService),
        ChangeNotifierProvider(create: (_) => SobrietyProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => SosProvider()),
        ChangeNotifierProvider(create: (_) => CheckInProvider()),
        ChangeNotifierProvider(create: (_) => CommunityProvider()),
        ChangeNotifierProvider(create: (_) => SupportCommunityProvider()),
      ],
      child: Builder(
        builder: (context) {
          final themeMode = context.select<SettingsProvider, ThemeMode>(
            (s) => s.themeMode,
          );
          return MaterialApp(
            title: 'SoberOne',
            debugShowCheckedModeBanner: false,
            scrollBehavior: const _AppScrollBehavior(),
            themeMode: themeMode,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: const OnboardingScreen(),
          );
        },
      ),
    );
  }
}

class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}
