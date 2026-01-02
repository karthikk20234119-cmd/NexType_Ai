import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nextype/providers/app_provider.dart';
import 'package:nextype/nav.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _routeNext());
  }

  Future<void> _routeNext() async {
    final provider = context.read<AppProvider>();
    // Wait until provider finishes initial load
    while (provider.isLoading) {
      await Future.delayed(const Duration(milliseconds: 50));
    }

    final completed = provider.preferences.onboardingCompleted;
    if (!mounted) return;
    if (completed) {
      context.go(AppRoutes.home);
    } else {
      context.go(AppRoutes.intro);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(Icons.keyboard, color: color, size: 44)
                    .animate(onPlay: (c) => c.repeat())
                    .shimmer(duration: 1200.ms),
              ),
              const SizedBox(height: 16),
              Text('NexType', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: color)),
              const SizedBox(height: 8),
              Text('Loading...', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6))),
            ],
          ),
        ),
      ),
    );
  }
}
