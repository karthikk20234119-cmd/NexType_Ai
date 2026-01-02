import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nextype/providers/app_provider.dart';
import 'package:nextype/theme.dart';
import 'package:nextype/nav.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';

class IntroPage extends StatefulWidget {
  const IntroPage({super.key});

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> {
  final PageController _controller = PageController();
  int _index = 0;
  bool _enableE2E = false;
  final TextEditingController _passController = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    _passController.dispose();
    super.dispose();
  }

  void _next() {
    if (_index < 2) {
      _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    final provider = context.read<AppProvider>();
    try {
      await provider.updatePreference('onboardingCompleted', true);
      if (_enableE2E) {
        if (_passController.text.trim().isNotEmpty) {
          await provider.encryptionService.setPassphrase(_passController.text.trim());
          await provider.updatePreference('e2eEnabled', true);
        }
      }
      if (!mounted) return;
      context.go(AppRoutes.home);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Setup error: $e'), behavior: SnackBarBehavior.floating),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _index = i),
                children: [
                  _IntroSlide(
                    imagePath: 'assets/images/Futuristic_AI_keyboard_logo_minimal_gradient_blue_1767346920668.png',
                    title: 'Type Smarter, Faster',
                    subtitle: 'Voice auto-stop, instant grammar correction, and one-tap smart replies.',
                    primary: colorScheme.primary,
                  ),
                  _IntroSlide(
                    imagePath: 'assets/images/Neural_wave_gradient_icon_for_typing_app_turquoise_1767346921717.png',
                    title: 'Multilingual Magic',
                    subtitle: 'Optimized Tamil-English typing and context-aware suggestions across apps.',
                    primary: colorScheme.secondary,
                  ),
                  _SecuritySlide(
                    imagePath: 'assets/images/Modern_swift_key_abstract_logo_lilac_1767346922859.png',
                    enableE2E: _enableE2E,
                    onToggle: (v) => setState(() => _enableE2E = v),
                    passController: _passController,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _Dots(count: 3, index: _index),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => _finish(),
                    child: const Text('Skip'),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: _next,
                    icon: Icon(_index < 2 ? Icons.arrow_forward : Icons.check, color: Theme.of(context).colorScheme.onPrimary),
                    label: Text(_index < 2 ? 'Next' : 'Get Started'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IntroSlide extends StatelessWidget {
  final String imagePath;
  final String title;
  final String subtitle;
  final Color primary;
  const _IntroSlide({required this.imagePath, required this.title, required this.subtitle, required this.primary});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.paddingXl,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 160,
            width: 160,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [primary.withValues(alpha: 0.15), Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.1)]),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Image.asset(
              imagePath,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stack) => Icon(Icons.image_not_supported, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
            ).animate().fadeIn(duration: const Duration(milliseconds: 400)).scale(begin: const Offset(0.98, 0.98), end: const Offset(1, 1)),
          ),
          const SizedBox(height: 24),
          Text(title, style: Theme.of(context).textTheme.headlineSmall?.bold, textAlign: TextAlign.center)
              .animate()
              .fadeIn(duration: const Duration(milliseconds: 300))
              .slideY(begin: 0.1, end: 0),
          const SizedBox(height: 8),
          Text(subtitle, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)), textAlign: TextAlign.center)
              .animate()
              .fadeIn(duration: const Duration(milliseconds: 300))
              .slideY(begin: 0.08, end: 0),
        ],
      ),
    );
  }
}

class _SecuritySlide extends StatelessWidget {
  final String imagePath;
  final bool enableE2E;
  final ValueChanged<bool> onToggle;
  final TextEditingController passController;
  const _SecuritySlide({required this.imagePath, required this.enableE2E, required this.onToggle, required this.passController});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.paddingXl,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 160,
            width: 160,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Theme.of(context).colorScheme.primary.withValues(alpha: 0.15), Theme.of(context).colorScheme.secondary.withValues(alpha: 0.15)]),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Image.asset(
              imagePath,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stack) => Icon(Icons.image_not_supported, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
            ).animate().fadeIn(duration: const Duration(milliseconds: 400)).scale(begin: const Offset(0.98, 0.98), end: const Offset(1, 1)),
          ),
          const SizedBox(height: 24),
          Text('Private by Design', style: Theme.of(context).textTheme.headlineSmall?.bold, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text('End-to-end encryption keeps your content on-device and unreadable to anyone else.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          SwitchListTile(
            value: enableE2E,
            onChanged: onToggle,
            secondary: Icon(Icons.lock, color: Theme.of(context).colorScheme.secondary),
            title: const Text('Enable End-to-End Encryption'),
            subtitle: const Text('Encrypt sensitive actions like voice and corrections'),
          ),
          if (enableE2E) ...[
            const SizedBox(height: 8),
            TextField(
              controller: passController,
              decoration: const InputDecoration(hintText: 'Create a passphrase'),
              obscureText: true,
            ),
          ],
          const SizedBox(height: 8),
          Text('Note: System-wide keyboard switching (like SwiftKey) requires native OS extensions. This demo simulates the experience within the app.', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  final int count;
  final int index;
  const _Dots({required this.count, required this.index});

  @override
  Widget build(BuildContext context) {
    final active = Theme.of(context).colorScheme.primary;
    final inactive = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 8,
          width: i == index ? 20 : 8,
          decoration: BoxDecoration(color: i == index ? active : inactive, borderRadius: BorderRadius.circular(6)),
        );
      }),
    );
  }
}
