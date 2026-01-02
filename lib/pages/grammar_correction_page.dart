import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nextype/theme.dart';
import 'package:nextype/providers/app_provider.dart';
import 'package:nextype/nav.dart';
import 'package:flutter_animate/flutter_animate.dart';

class GrammarCorrectionPage extends StatefulWidget {
  const GrammarCorrectionPage({super.key});

  @override
  State<GrammarCorrectionPage> createState() => _GrammarCorrectionPageState();
}

class _GrammarCorrectionPageState extends State<GrammarCorrectionPage> {
  final TextEditingController _controller = TextEditingController();
  String _correctedText = '';
  bool _showUndo = false;
  String _originalText = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged(String text) {
    final provider = context.read<AppProvider>();
    
    if (provider.grammarService.detectPeriod(text)) {
      final sentence = provider.grammarService.extractLastSentence(text);
      if (sentence.isNotEmpty) {
        _correctText(sentence);
      }
    }
  }

  Future<void> _correctText(String sentence) async {
    final provider = context.read<AppProvider>();
    
    try {
      final result = await provider.grammarService.correctSentence(
        sentence,
        provider.preferences.correctionMode,
      );
      
      setState(() {
        _originalText = result.originalText;
        _correctedText = result.correctedText;
        
        final currentText = _controller.text;
        final lastPeriodIndex = currentText.lastIndexOf('.');
        if (lastPeriodIndex != -1) {
          final beforeSentence = currentText.substring(0, lastPeriodIndex - sentence.length);
          _controller.text = beforeSentence + result.correctedText + '.';
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length),
          );
        }
        
        _showUndo = true;
      });
      
      provider.blockchainService.logAction('grammar_correction', {
        'original': result.originalText,
        'corrected': result.correctedText,
        'changes': result.changes.length,
      });
      
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() => _showUndo = false);
        }
      });
    } catch (e) {
      debugPrint('Error correcting text: $e');
    }
  }

  void _undoCorrection() {
    if (_originalText.isNotEmpty) {
      final currentText = _controller.text;
      final correctedSentence = _correctedText;
      
      _controller.text = currentText.replaceFirst(correctedSentence, _originalText);
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      );
      
      setState(() {
        _showUndo = false;
        _originalText = '';
        _correctedText = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Grammar Correction'),
        actions: const [AppScreenMenuAction()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.paddingLg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: AppSpacing.paddingMd,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Theme.of(context).colorScheme.onSecondaryContainer,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Type a sentence and end with a period (.) to trigger automatic correction',
                        style: context.textStyles.bodySmall?.withColor(
                          Theme.of(context).colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: AppSpacing.xl),
              
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 2,
                  ),
                ),
                child: TextField(
                  controller: _controller,
                  onChanged: _onTextChanged,
                  maxLines: 8,
                  style: context.textStyles.bodyLarge,
                  decoration: InputDecoration(
                    hintText: 'Start typing here...',
                    border: InputBorder.none,
                    contentPadding: AppSpacing.paddingLg,
                    hintStyle: context.textStyles.bodyLarge?.withColor(
                      Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                ),
              ),
              
              if (_showUndo) ...[
                const SizedBox(height: AppSpacing.md),
                
                Container(
                  padding: AppSpacing.paddingMd,
                  decoration: BoxDecoration(
                    color: LightModeColors.lightSuccess.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: LightModeColors.lightSuccess,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: LightModeColors.lightSuccess,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Corrected automatically!',
                          style: context.textStyles.bodyMedium?.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: _undoCorrection,
                        child: const Text('UNDO'),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 200.ms)
                    .slideY(begin: -0.2, end: 0),
              ],
              
              const SizedBox(height: AppSpacing.xl),
              
              Row(
                children: [
                  Icon(
                    Icons.tune,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Correction Mode',
                    style: context.textStyles.titleMedium?.bold,
                  ),
                ],
              ),
              
              const SizedBox(height: AppSpacing.md),
              
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _buildModeChip(context, 'conservative', provider),
                  _buildModeChip(context, 'balanced', provider),
                  _buildModeChip(context, 'aggressive', provider),
                ],
              ),
              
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
                    Text(
                      'How it works',
                      style: context.textStyles.titleMedium?.bold,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _buildFeatureItem(
                      '• Conservative: Fixes only obvious errors',
                    ),
                    _buildFeatureItem(
                      '• Balanced: Default mode with smart corrections',
                    ),
                    _buildFeatureItem(
                      '• Aggressive: Maximum polish and formalization',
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

  Widget _buildModeChip(BuildContext context, String mode, AppProvider provider) {
    final isSelected = provider.preferences.correctionMode == mode;
    
    return FilterChip(
      label: Text(
        mode.toUpperCase(),
        style: TextStyle(
          color: isSelected
              ? Theme.of(context).colorScheme.onPrimary
              : Theme.of(context).colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          provider.updatePreference('correctionMode', mode);
        }
      },
      selectedColor: Theme.of(context).colorScheme.primary,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: context.textStyles.bodyMedium,
      ),
    );
  }
}
