import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nextype/theme.dart';
import 'package:nextype/nav.dart';
import 'package:flutter_animate/flutter_animate.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.paddingLg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.xl),
              
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Image.asset('assets/images/Futuristic_AI_keyboard_logo_minimal_gradient_blue_1767346920668.png'),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    'NexType AI',
                    style: context.textStyles.displaySmall?.bold.withColor(
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.3, end: 0),
              
              const SizedBox(height: AppSpacing.sm),
              
              Text(
                'The Future of Intelligent Typing',
                style: context.textStyles.titleLarge?.withColor(
                  Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ).animate(delay: 200.ms).fadeIn(duration: 600.ms),
              
              const SizedBox(height: AppSpacing.xxl),
              
              FeatureCard(
                icon: Icons.mic,
                iconColor: Theme.of(context).colorScheme.secondary,
                title: 'Voice Auto-Stop',
                description: 'Speak naturally and stop automatically after 5-7 seconds of silence',
                route: AppRoutes.voiceInput,
              ).animate(delay: 400.ms).fadeIn(duration: 600.ms).slideX(begin: -0.2, end: 0),
              
              const SizedBox(height: AppSpacing.md),
              
              FeatureCard(
                icon: Icons.edit,
                iconColor: Theme.of(context).colorScheme.tertiary,
                title: 'Grammar Correction',
                description: 'Automatic grammar fixing when you type a period',
                route: AppRoutes.grammarCorrection,
              ).animate(delay: 500.ms).fadeIn(duration: 600.ms).slideX(begin: -0.2, end: 0),
              
              const SizedBox(height: AppSpacing.md),
              
              FeatureCard(
                icon: Icons.smart_toy,
                iconColor: Theme.of(context).colorScheme.primary,
                title: 'Smart Reply',
                description: 'One-click intelligent message replies',
                route: AppRoutes.smartReply,
              ).animate(delay: 600.ms).fadeIn(duration: 600.ms).slideX(begin: -0.2, end: 0),
              
              const SizedBox(height: AppSpacing.md),
              
              FeatureCard(
                icon: Icons.keyboard,
                iconColor: LightModeColors.lightSuccess,
                title: 'Keyboard Demo',
                description: 'Try all features in our simulated keyboard',
                route: AppRoutes.keyboardDemo,
              ).animate(delay: 700.ms).fadeIn(duration: 600.ms).slideX(begin: -0.2, end: 0),
              
              const SizedBox(height: AppSpacing.md),
              
              FeatureCard(
                icon: Icons.security,
                iconColor: Theme.of(context).colorScheme.secondary,
                title: 'Privacy Dashboard',
                description: 'Blockchain-secured audit trail',
                route: AppRoutes.privacyDashboard,
              ).animate(delay: 800.ms).fadeIn(duration: 600.ms).slideX(begin: -0.2, end: 0),
              
              const SizedBox(height: AppSpacing.md),
              
              FeatureCard(
                icon: Icons.settings,
                iconColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                title: 'Settings',
                description: 'API keys, preferences, and customization',
                route: AppRoutes.settings,
              ).animate(delay: 900.ms).fadeIn(duration: 600.ms).slideX(begin: -0.2, end: 0),
              
              const SizedBox(height: AppSpacing.xxl),
              
              Container(
                padding: AppSpacing.paddingLg,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                      Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'About This Demo',
                          style: context.textStyles.titleLarge?.bold,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'NexType AI Keyboard is a demonstration app showcasing revolutionary keyboard features including voice recognition with auto-stop, grammar correction, smart replies, and blockchain privacy. This is a simulated experience - Flutter cannot create actual system keyboards.',
                      style: context.textStyles.bodyMedium?.withColor(
                        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ).animate(delay: 1000.ms).fadeIn(duration: 600.ms).scale(begin: const Offset(0.95, 0.95)),
              
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}

class FeatureCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final String route;

  const FeatureCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => context.push(route),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: AppSpacing.paddingLg,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 28),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.textStyles.titleMedium?.bold,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: context.textStyles.bodySmall?.withColor(
                        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
