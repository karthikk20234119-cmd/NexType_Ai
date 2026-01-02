import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nextype/theme.dart';
import 'package:nextype/providers/app_provider.dart';
import 'package:nextype/nav.dart';
import 'package:nextype/widgets/ai_action_bar.dart';
import 'package:nextype/widgets/pro_keyboard.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/services.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';

/// Enterprise-level keyboard demo page with all NexType features
class KeyboardDemoPage extends StatefulWidget {
  const KeyboardDemoPage({super.key});

  @override
  State<KeyboardDemoPage> createState() => _KeyboardDemoPageState();
}

class _KeyboardDemoPageState extends State<KeyboardDemoPage> with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  
  bool _isUppercase = false;
  bool _isCapsLock = false;
  bool _isGrammarActive = true;
  bool _isProcessing = false;
  String _currentTone = 'Auto';
  String _detectedApp = 'General';
  
  // Enhancement panel state
  bool _showEnhancementPanel = false;
  String _enhancementType = '';
  
  // Translation state
  String _translateDirection = 'TA→EN'; // Default: Tamil to English

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // ... existing methods ...

  Future<void> _onTranslate() async {
    // If text is empty, show language selector
    if (_controller.text.isEmpty) {
      _showTranslateOptions();
      return;
    }
    
    setState(() => _isProcessing = true);
    
    try {
      final provider = context.read<AppProvider>();
      String diffType = 'translate_any_en';
      
      // Map direction to enhancement type
      if (_translateDirection == 'TA→EN') diffType = 'translate_ta_en';
      if (_translateDirection == 'EN→TA') diffType = 'translate_en_ta';
      if (_translateDirection == 'HI→EN') diffType = 'translate_hi_en';
      if (_translateDirection == 'EN→HI') diffType = 'translate_en_hi';
      if (_translateDirection == 'TE→EN') diffType = 'translate_te_en';
      
      final result = await provider.enhancementService.enhanceText(
        _controller.text,
        diffType,
      );
      
      _controller.text = result.enhancedText;
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      );
      
      provider.blockchainService.logAction('translate_keyboard', {
        'direction': _translateDirection,
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.translate, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text('Translated: $_translateDirection'),
              ],
            ),
            action: SnackBarAction(
              label: 'CHANGE',
              textColor: Colors.white,
              onPressed: _showTranslateOptions,
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(bottom: 300, left: 16, right: 16),
          ),
        );
      }
    } catch (e) {
      debugPrint('Translation failed: $e');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _showTranslateOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Translation Direction',
              style: Theme.of(context).textTheme.titleLarge?.bold,
            ),
            const SizedBox(height: 16),
            _buildLangOption('TA→EN', 'Tamil to English'),
            _buildLangOption('EN→TA', 'English to Tamil'),
            _buildLangOption('HI→EN', 'Hindi to English'),
            _buildLangOption('EN→HI', 'English to Hindi'),
            _buildLangOption('TE→EN', 'Telugu to English'),
          ],
        ),
      ),
    );
  }

  Widget _buildLangOption(String code, String label) {
    final isSelected = _translateDirection == code;
    final scheme = Theme.of(context).colorScheme;
    
    return ListTile(
      leading: Icon(Icons.translate, color: isSelected ? scheme.primary : scheme.onSurface),
      title: Text(code, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? scheme.primary : scheme.onSurface)),
      subtitle: Text(label),
      trailing: isSelected ? Icon(Icons.check_circle, color: scheme.primary) : null,
      onTap: () {
        setState(() => _translateDirection = code);
        Navigator.pop(context);
      },
    );
  }

  void _showPlatformSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Simulate Platform Context',
              style: Theme.of(context).textTheme.titleLarge?.bold,
            ),
            const SizedBox(height: 16),
            _buildPlatformOption('WhatsApp', Icons.chat),
            _buildPlatformOption('Gmail', Icons.mail), // Changed from Email to Gmail as detectedApp defaults logic uses Gmail
            _buildPlatformOption('Email', Icons.email), // Also support generic Email
            _buildPlatformOption('Slack', Icons.tag),
            _buildPlatformOption('LinkedIn', Icons.business),
            _buildPlatformOption('Instagram', Icons.camera_alt),
            _buildPlatformOption('General', Icons.apps),
          ],
        ),
      ),
    );
  }

  Widget _buildPlatformOption(String name, IconData icon) {
    final isSelected = _detectedApp == name;
    final scheme = Theme.of(context).colorScheme;
    
    return ListTile(
      leading: Icon(icon, color: isSelected ? scheme.primary : scheme.onSurface),
      title: Text(name, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? scheme.primary : scheme.onSurface)),
      trailing: isSelected ? Icon(Icons.check_circle, color: scheme.primary) : null,
      onTap: () {
        setState(() => _detectedApp = name); // Directly update state
        Navigator.pop(context);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Switched context to $name'),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 1),
          ),
        );
      },
    );
  }

  // ... existing methods ...

  void _insertText(String text) {
    final currentText = _controller.text;
    final selection = _controller.selection;
    
    // Handle cursor position
    final start = selection.isValid ? selection.start : currentText.length;
    final end = selection.isValid ? selection.end : currentText.length;
    
    final newText = currentText.replaceRange(start, end, text);
    _controller.text = newText;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: start + text.length),
    );
    
    // Auto-correct after sentence end
    if (text == '.' || text == '!' || text == '?') {
      _autoCorrectLastSentence();
    }
    
    // Double space to period
    if (text == ' ' && currentText.endsWith(' ') && !currentText.endsWith('. ')) {
      _controller.text = currentText.substring(0, currentText.length - 1) + '. ';
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      );
      _autoCorrectLastSentence();
    }
    
    // Auto lowercase after first capital (unless caps lock)
    if (_isUppercase && !_isCapsLock && text.length == 1) {
      setState(() => _isUppercase = false);
    }
  }

  void _backspace() {
    HapticFeedback.lightImpact();
    final currentText = _controller.text;
    if (currentText.isNotEmpty) {
      _controller.text = currentText.substring(0, currentText.length - 1);
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      );
    }
  }

  void _toggleCase() {
    setState(() {
      _isUppercase = !_isUppercase;
    });
  }

  void _toggleCapsLock() {
    HapticFeedback.heavyImpact();
    setState(() {
      _isCapsLock = !_isCapsLock;
      _isUppercase = _isCapsLock;
    });
  }

  Future<void> _autoCorrectLastSentence() async {
    if (!_isGrammarActive) return;
    
    final provider = context.read<AppProvider>();
    final text = _controller.text;
    final sentence = provider.grammarService.extractLastSentence(text);
    
    if (sentence.isEmpty || sentence.length < 3) return;
    
    try {
      final res = await provider.grammarService.correctSentence(
        sentence, 
        provider.preferences.correctionMode,
        platform: _detectedApp,
      );
      
      if (res.correctedText != sentence) {
        final idx = text.lastIndexOf(sentence);
        if (idx >= 0) {
          _controller.text = text.replaceRange(idx, idx + sentence.length, res.correctedText);
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length),
          );
          
          // Show subtle feedback
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    const Text('Grammar corrected'),
                  ],
                ),
                backgroundColor: const Color(0xFF00E676),
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 1),
                margin: const EdgeInsets.only(bottom: 300, left: 16, right: 16),
              ),
            );
          }
        }
      }
    } catch (e) {
      debugPrint('Auto-correct failed: $e');
    }
  }

  Future<void> _onVoiceInput() async {
    context.push(AppRoutes.voiceInput);
  }

  void _toggleGrammar() {
    setState(() => _isGrammarActive = !_isGrammarActive);
    HapticFeedback.selectionClick();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isGrammarActive ? 'Grammar correction enabled' : 'Grammar correction disabled'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
        margin: const EdgeInsets.only(bottom: 300, left: 16, right: 16),
      ),
    );
  }



  void _onToneSelect() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ToneSelectorDialog(
        currentTone: _currentTone,
        onToneSelected: (tone) {
          setState(() => _currentTone = tone);
          _applyTone(tone);
        },
      ),
    );
  }

  Future<void> _applyTone(String tone) async {
    if (_controller.text.isEmpty || tone == 'Auto') return;
    
    setState(() => _isProcessing = true);
    
    try {
      final provider = context.read<AppProvider>();
      final result = await provider.enhancementService.enhanceText(
        _controller.text,
        tone.toLowerCase(),
      );
      
      _controller.text = result.enhancedText;
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      );
      
      provider.blockchainService.logAction('tone_change', {'tone': tone});
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tone changed to $tone'),
            backgroundColor: Theme.of(context).colorScheme.tertiary,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(bottom: 300, left: 16, right: 16),
          ),
        );
      }
    } catch (e) {
      debugPrint('Tone change failed: $e');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _onSmartReply() {
    context.push(AppRoutes.smartReply);
  }

  Future<void> _onPaste() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      if (data?.text != null && data!.text!.isNotEmpty) {
        _insertText(data.text!);
        HapticFeedback.mediumImpact();
        context.read<AppProvider>().blockchainService.logAction('paste', {'length': data.text!.length});
      }
    } catch (e) {
      debugPrint('Paste failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [scheme.primary, scheme.secondary],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.keyboard, size: 18, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: const Text(
                'NexType',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          // App Context Indicator
            GestureDetector(
            onTap: _showPlatformSelector,
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: scheme.primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_getAppIcon(_detectedApp), size: 16, color: scheme.primary),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      _detectedApp,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: scheme.primary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_drop_down, size: 16, color: scheme.primary),
                ],
              ),
            ),
          ),
          const AppScreenMenuAction(),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Setup Guide (Onboarding)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.keyboard_alt_outlined, color: Theme.of(context).colorScheme.onPrimaryContainer),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Enable NexType', style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onPrimaryContainer)),
                        Text('Tap here to turn on keyboard', style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onPrimaryContainer.withOpacity(0.8))),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      const intent = AndroidIntent(
                        action: 'android.settings.INPUT_METHOD_SETTINGS',
                        flags: [Flag.FLAG_ACTIVITY_NEW_TASK],
                      );
                      await intent.launch();
                    },
                    style: TextButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.onPrimaryContainer.withOpacity(0.1)),
                    child: const Text('OPEN SETTINGS'),
                  ),
                ],
              ),
            ),

            // Text Input Area
            Expanded(
              child: GestureDetector(
                onTap: () => _focusNode.requestFocus(),
                child: Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: scheme.outline.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        children: [
                          Icon(Icons.edit_note, size: 20, color: scheme.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Compose Message',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurface.withValues(alpha: 0.7),
                            ),
                          ),
                          const Spacer(),
                          // Character count
                          Text(
                            '${_controller.text.length}',
                            style: TextStyle(
                              fontSize: 12,
                              color: scheme.onSurface.withValues(alpha: 0.5),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      
                      // Text Field
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          focusNode: _focusNode,
                          maxLines: null,
                          expands: true,
                          style: context.textStyles.bodyLarge,
                          decoration: InputDecoration(
                            hintText: 'Start typing or use voice input...',
                            border: InputBorder.none,
                            hintStyle: TextStyle(
                              color: scheme.onSurface.withValues(alpha: 0.4),
                            ),
                          ),
                          // Hide system keyboard - we use custom keyboard
                          keyboardType: TextInputType.none,
                          showCursor: true,
                          onChanged: (text) => setState(() {}),
                        ),
                      ),
                      
                      // Quick Actions
                      if (_controller.text.isNotEmpty)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _QuickActionChip(
                              icon: Icons.copy,
                              label: 'Copy',
                              onTap: () {
                                Clipboard.setData(ClipboardData(text: _controller.text));
                                HapticFeedback.selectionClick();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Copied to clipboard'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                            ),
                            _QuickActionChip(
                              icon: Icons.clear,
                              label: 'Clear',
                              onTap: () {
                                _controller.clear();
                                setState(() {});
                                HapticFeedback.selectionClick();
                              },
                            ),
                            _QuickActionChip(
                              icon: Icons.send,
                              label: 'Send',
                              isPrimary: true,
                              onTap: () {
                                HapticFeedback.heavyImpact();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text('Message ready to send!'),
                                    backgroundColor: scheme.primary,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                            ),
                          ],
                        ).animate().fadeIn(duration: 200.ms),
                    ],
                  ),
                ),
              ),
            ),
            
            // AI Action Bar
            AIActionBar(
              onVoice: _onVoiceInput,
              onGrammar: _toggleGrammar,
              onTranslate: _onTranslate,
              onTone: _onToneSelect,
              onSmartReply: _onSmartReply,
              onPaste: _onPaste,
              isGrammarActive: _isGrammarActive,
              currentTone: _currentTone,
              isProcessing: _isProcessing,
              translateLabel: _translateDirection,
            ),
            
            // Professional Keyboard
            ProKeyboard(
              onKeyTap: _insertText,
              onBackspace: _backspace,
              onEnter: () => _insertText('\n'),
              isUppercase: _isUppercase,
              onToggleCase: _toggleCase,
              onShiftLongPress: _toggleCapsLock,
            ),
          ],
        ),
      ),
    );
  }

  IconData _getAppIcon(String app) {
    switch (app.toLowerCase()) {
      case 'whatsapp':
        return Icons.chat;
      case 'gmail':
        return Icons.mail;
      case 'slack':
        return Icons.tag;
      case 'linkedin':
        return Icons.business;
      default:
        return Icons.apps;
    }
  }
}

class _QuickActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;

  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    
    return ActionChip(
      avatar: Icon(
        icon,
        size: 16,
        color: isPrimary ? scheme.onPrimary : scheme.primary,
      ),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: isPrimary ? scheme.onPrimary : scheme.onSurface,
        ),
      ),
      backgroundColor: isPrimary ? scheme.primary : scheme.surface,
      side: isPrimary ? BorderSide.none : BorderSide(color: scheme.outline.withValues(alpha: 0.3)),
      onPressed: onTap,
    );
  }
}
