import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nextype/theme.dart';
import 'package:nextype/providers/app_provider.dart';
import 'package:nextype/nav.dart';
import 'package:nextype/models/blockchain_audit_model.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

class PrivacyDashboardPage extends StatelessWidget {
  const PrivacyDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final stats = provider.blockchainService.getPrivacyStats();
    final auditTrail = provider.blockchainService.getAuditTrail(limit: 20);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Dashboard'),
        actions: const [AppScreenMenuAction()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.paddingLg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: AppSpacing.paddingLg,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.secondary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.security, color: Colors.white, size: 32),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            'Blockchain Protected',
                            style: context.textStyles.headlineSmall?.bold.withColor(Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      stats['user_did'] ?? 'No DID created',
                      style: context.textStyles.bodySmall?.withColor(
                        Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2, end: 0),
              
              const SizedBox(height: AppSpacing.xl),
              
              Text(
                'Privacy Statistics',
                style: context.textStyles.titleLarge?.bold,
              ),
              
              const SizedBox(height: AppSpacing.md),
              
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      context,
                      Icons.shield_outlined,
                      '${stats['total_actions']}',
                      'Total Actions',
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _buildStatCard(
                      context,
                      Icons.lock_outline,
                      '${stats['encrypted_actions']}',
                      'Encrypted',
                      LightModeColors.lightSuccess,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: AppSpacing.md),
              
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      context,
                      Icons.privacy_tip_outlined,
                      '${stats['high_privacy']}',
                      'High Privacy',
                      Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _buildStatCard(
                      context,
                      Icons.info_outline,
                      '${stats['medium_privacy']}',
                      'Medium Privacy',
                      Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: AppSpacing.xl),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Audit Trail',
                    style: context.textStyles.titleLarge?.bold,
                  ),
                  TextButton.icon(
                    onPressed: () {
                      provider.blockchainService.clearAuditTrail();
                    },
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Clear'),
                  ),
                ],
              ),
              
              const SizedBox(height: AppSpacing.md),
              
              if (auditTrail.isEmpty)
                Container(
                  padding: AppSpacing.paddingXl,
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      Icon(
                        Icons.history,
                        size: 48,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'No actions recorded yet',
                        style: context.textStyles.bodyMedium?.withColor(
                          Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...auditTrail.asMap().entries.map((entry) {
                  final index = entry.key;
                  final audit = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildAuditLogCard(context, audit),
                  )
                      .animate(delay: (index * 50).ms)
                      .fadeIn(duration: 300.ms)
                      .slideX(begin: -0.1, end: 0);
                }),
              
              const SizedBox(height: AppSpacing.xl),
              
              Container(
                padding: AppSpacing.paddingLg,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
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
                          'About Blockchain Privacy',
                          style: context.textStyles.titleMedium?.bold,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      '• Decentralized Identity (DID) for permanent user ownership\n'
                      '• Zero-Knowledge Proofs for data verification\n'
                      '• Immutable audit trail (metadata only, never actual content)\n'
                      '• AES-256 encryption for high-privacy actions\n'
                      '• Your data never leaves your device',
                      style: context.textStyles.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, IconData icon, String value, String label, Color color) {
    return Card(
      child: Padding(
        padding: AppSpacing.paddingMd,
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: AppSpacing.sm),
            Text(
              value,
              style: context.textStyles.headlineMedium?.bold.withColor(color),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: context.textStyles.bodySmall?.withColor(
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAuditLogCard(BuildContext context, BlockchainAuditModel audit) {
    Color privacyColor;
    IconData privacyIcon;
    
    switch (audit.privacyLevel) {
      case 'high':
        privacyColor = Theme.of(context).colorScheme.error;
        privacyIcon = Icons.shield;
        break;
      case 'medium':
        privacyColor = Theme.of(context).colorScheme.secondary;
        privacyIcon = Icons.security;
        break;
      default:
        privacyColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
        privacyIcon = Icons.info_outline;
    }

    return Card(
      child: Padding(
        padding: AppSpacing.paddingMd,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: privacyColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(privacyIcon, color: privacyColor, size: 20),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    audit.action.replaceAll('_', ' ').toUpperCase(),
                    style: context.textStyles.bodyMedium?.bold,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('MMM dd, yyyy • HH:mm').format(audit.timestamp),
                    style: context.textStyles.bodySmall?.withColor(
                      Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            if (audit.encrypted)
              Icon(
                Icons.lock,
                color: LightModeColors.lightSuccess,
                size: 16,
              ),
          ],
        ),
      ),
    );
  }
}
