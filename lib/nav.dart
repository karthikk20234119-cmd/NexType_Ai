import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nextype/pages/home_page.dart';
import 'package:nextype/pages/splash_page.dart';
import 'package:nextype/pages/intro_page.dart';
import 'package:nextype/pages/voice_input_page.dart';
import 'package:nextype/pages/grammar_correction_page.dart';
import 'package:nextype/pages/smart_reply_page.dart';
import 'package:nextype/pages/keyboard_demo_page.dart';
import 'package:nextype/pages/privacy_dashboard_page.dart';
import 'package:nextype/pages/settings_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        pageBuilder: (context, state) => const NoTransitionPage(child: SplashPage()),
      ),
      GoRoute(
        path: AppRoutes.intro,
        name: 'intro',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const IntroPage(),
          transitionsBuilder: _sharedAxisFadeScale,
        ),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const HomePage(),
          transitionsBuilder: _sharedAxisFadeScale,
        ),
      ),
      GoRoute(
        path: AppRoutes.voiceInput,
        name: 'voice-input',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const VoiceInputPage(),
          transitionsBuilder: _sharedAxisSlide,
        ),
      ),
      GoRoute(
        path: AppRoutes.grammarCorrection,
        name: 'grammar-correction',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const GrammarCorrectionPage(),
          transitionsBuilder: _sharedAxisSlide,
        ),
      ),
      GoRoute(
        path: AppRoutes.smartReply,
        name: 'smart-reply',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const SmartReplyPage(),
          transitionsBuilder: _sharedAxisSlide,
        ),
      ),
      GoRoute(
        path: AppRoutes.keyboardDemo,
        name: 'keyboard-demo',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const KeyboardDemoPage(),
          transitionsBuilder: _sharedAxisSlide,
        ),
      ),
      GoRoute(
        path: AppRoutes.privacyDashboard,
        name: 'privacy-dashboard',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const PrivacyDashboardPage(),
          transitionsBuilder: _sharedAxisSlide,
        ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const SettingsPage(),
          transitionsBuilder: _sharedAxisSlide,
        ),
      ),
    ],
  );
}

class AppRoutes {
  static const String splash = '/splash';
  static const String intro = '/intro';
  static const String home = '/';
  static const String voiceInput = '/voice-input';
  static const String grammarCorrection = '/grammar-correction';
  static const String smartReply = '/smart-reply';
  static const String keyboardDemo = '/keyboard-demo';
  static const String privacyDashboard = '/privacy-dashboard';
  static const String settings = '/settings';
}

/// App-wide overflow menu for quick navigation between primary screens.
///
/// Usage:
/// actions: const [AppScreenMenuAction()],
class AppScreenMenuAction extends StatelessWidget {
  const AppScreenMenuAction({super.key});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      onSelected: (value) => context.go(value),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: AppRoutes.home,
          child: _MenuItemRow(icon: Icons.home, label: 'Home'),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: AppRoutes.voiceInput,
          child: _MenuItemRow(icon: Icons.mic, label: 'Voice Auto-Stop'),
        ),
        PopupMenuItem(
          value: AppRoutes.grammarCorrection,
          child: _MenuItemRow(icon: Icons.edit, label: 'Grammar Correction'),
        ),
        PopupMenuItem(
          value: AppRoutes.smartReply,
          child: _MenuItemRow(icon: Icons.smart_toy, label: 'Smart Reply'),
        ),
        PopupMenuItem(
          value: AppRoutes.keyboardDemo,
          child: _MenuItemRow(icon: Icons.keyboard, label: 'Keyboard Demo'),
        ),
        PopupMenuItem(
          value: AppRoutes.privacyDashboard,
          child: _MenuItemRow(icon: Icons.security, label: 'Privacy Dashboard'),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: AppRoutes.settings,
          child: _MenuItemRow(icon: Icons.settings, label: 'Settings'),
        ),
      ],
    );
  }
}

class _MenuItemRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MenuItemRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.onSurface),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

Widget _sharedAxisFadeScale(BuildContext context, Animation<double> animation, Animation<double> secondary, Widget child) {
  final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
  return FadeTransition(
    opacity: curved,
    child: ScaleTransition(
      scale: Tween<double>(begin: 0.98, end: 1).animate(curved),
      child: child,
    ),
  );
}

Widget _sharedAxisSlide(BuildContext context, Animation<double> animation, Animation<double> secondary, Widget child) {
  final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
  return SlideTransition(
    position: Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero).animate(curved),
    child: FadeTransition(opacity: curved, child: child),
  );
}
