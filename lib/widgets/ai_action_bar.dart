import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Enterprise-level AI Action Bar for NexType Keyboard
/// Provides quick access to all AI features
class AIActionBar extends StatelessWidget {
  final VoidCallback onVoice;
  final VoidCallback onGrammar;
  final VoidCallback onTranslate;
  final VoidCallback onTone;
  final VoidCallback onSmartReply;
  final VoidCallback? onPaste;
  final bool isGrammarActive;
  final String currentTone;
  final bool isProcessing;
  final String translateLabel;

  const AIActionBar({
    super.key,
    required this.onVoice,
    required this.onGrammar,
    required this.onTranslate,
    required this.onTone,
    required this.onSmartReply,
    this.onPaste,
    this.isGrammarActive = true,
    this.currentTone = 'Auto',
    this.isProcessing = false,
    this.translateLabel = 'TA→EN',
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    
    return Container(
      // Height auto to accommodate content, but min 56
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            scheme.primaryContainer.withValues(alpha: 0.3),
            scheme.secondaryContainer.withValues(alpha: 0.3),
          ],
        ),
        border: Border(
          bottom: BorderSide(
            color: scheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min, // shrink wrap
          children: [
            // Voice Input
             SizedBox(
               width: 70, // Fixed width for buttons to ensure consistency
               child: _AIActionButton(
                icon: Icons.mic,
                label: 'Voice',
                color: scheme.secondary,
                onTap: () {
                  HapticFeedback.mediumImpact();
                  onVoice();
                },
                isProcessing: isProcessing,
              ),
             ),
            
            const SizedBox(width: 6),
            
            // Grammar Correction
            SizedBox(
              width: 70,
              child: _AIActionButton(
                icon: Icons.spellcheck,
                label: 'Grammar',
                color: isGrammarActive ? const Color(0xFF00E676) : scheme.onSurface.withValues(alpha: 0.5),
                onTap: () {
                  HapticFeedback.selectionClick();
                  onGrammar();
                },
                badge: isGrammarActive ? '✓' : null,
              ),
            ),
            
            const SizedBox(width: 6),
            
            // Translate
            SizedBox(
              width: 70,
              child: _AIActionButton(
                icon: Icons.translate,
                label: translateLabel,
                color: scheme.primary,
                onTap: () {
                  HapticFeedback.mediumImpact();
                  onTranslate();
                },
              ),
            ),
            
            const SizedBox(width: 6),
            
            // Tone Selector
            SizedBox(
              width: 70,
              child: _AIActionButton(
                icon: Icons.psychology,
                label: currentTone,
                color: scheme.tertiary,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onTone();
                },
              ),
            ),
            
            const SizedBox(width: 6),
            
            // Smart Reply / AI Compose
            SizedBox(
              width: 70,
              child: _AIActionButton(
                icon: Icons.auto_awesome,
                label: 'AI',
                color: const Color(0xFFFF6BB5),
                onTap: () {
                  HapticFeedback.mediumImpact();
                  onSmartReply();
                },
                isPremium: true,
              ),
            ),
            
            if (onPaste != null) ...[
              const SizedBox(width: 6),
              SizedBox(
                width: 70,
                child: _AIActionButton(
                  icon: Icons.content_paste,
                  label: 'Paste',
                  color: scheme.onSurface.withValues(alpha: 0.6),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onPaste!();
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AIActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final String? badge;
  final bool isPremium;
  final bool isProcessing;

  const _AIActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.badge,
    this.isPremium = false,
    this.isProcessing = false,
  });

  @override
  State<_AIActionButton> createState() => _AIActionButtonState();
}

class _AIActionButtonState extends State<_AIActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: widget.color.withValues(alpha: _isPressed ? 0.25 : 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: widget.color.withValues(alpha: _isPressed ? 0.5 : 0.2),
              width: 1,
            ),
            boxShadow: _isPressed ? [
              BoxShadow(
                color: widget.color.withValues(alpha: 0.3),
                blurRadius: 8,
                spreadRadius: 0,
              ),
            ] : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  widget.isProcessing
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: widget.color,
                          ),
                        )
                      : Icon(widget.icon, color: widget.color, size: 20),
                  if (widget.badge != null)
                    Positioned(
                      right: -6,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00E676),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          widget.badge!,
                          style: const TextStyle(fontSize: 8, color: Colors.white),
                        ),
                      ),
                    ),
                  if (widget.isPremium)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Icon(
                        Icons.star,
                        size: 10,
                        color: Colors.amber,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                widget.label,
                style: TextStyle(
                  color: widget.color,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
    );
  }
}

/// Tone Selector Dialog
class ToneSelectorDialog extends StatelessWidget {
  final String currentTone;
  final ValueChanged<String> onToneSelected;

  const ToneSelectorDialog({
    super.key,
    required this.currentTone,
    required this.onToneSelected,
  });

  static final tones = [
    {'name': 'Auto', 'icon': Icons.auto_awesome, 'desc': 'AI detects best tone'},
    {'name': 'Professional', 'icon': Icons.business_center, 'desc': 'Formal business communication'},
    {'name': 'Casual', 'icon': Icons.sentiment_satisfied, 'desc': 'Relaxed, friendly style'},
    {'name': 'Friendly', 'icon': Icons.favorite, 'desc': 'Warm and approachable'},
    {'name': 'Assertive', 'icon': Icons.gavel, 'desc': 'Confident and direct'},
    {'name': 'Empathetic', 'icon': Icons.volunteer_activism, 'desc': 'Understanding and supportive'},
    {'name': 'Concise', 'icon': Icons.short_text, 'desc': 'Brief and to the point'},
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.psychology, color: scheme.primary),
              const SizedBox(width: 8),
              Text(
                'Select Tone',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...tones.map((tone) => _ToneOption(
            name: tone['name'] as String,
            icon: tone['icon'] as IconData,
            description: tone['desc'] as String,
            isSelected: currentTone == tone['name'],
            onTap: () {
              HapticFeedback.selectionClick();
              onToneSelected(tone['name'] as String);
              Navigator.pop(context);
            },
          )),
        ],
      ),
    );
  }
}

class _ToneOption extends StatelessWidget {
  final String name;
  final IconData icon;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToneOption({
    required this.name,
    required this.icon,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: isSelected ? scheme.primaryContainer : null,
          borderRadius: BorderRadius.circular(12),
          border: isSelected ? Border.all(color: scheme.primary, width: 2) : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? scheme.primary : scheme.onSurface),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isSelected ? scheme.primary : scheme.onSurface,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: scheme.primary),
          ],
        ),
      ),
    );
  }
}
