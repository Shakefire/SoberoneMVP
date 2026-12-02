import 'package:flutter/material.dart';
import '../settings/settings_screen.dart';

/// Profile & Settings entrypoint retained for existing navigation routes.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SettingsScreen();
  }
}
