import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nextype/theme.dart';
import 'package:nextype/providers/app_provider.dart';
import 'package:nextype/nav.dart';
import 'package:nextype/services/voice_recognition_service.dart';
import 'package:flutter_animate/flutter_animate.dart';

class VoiceInputPage extends StatefulWidget {
  const VoiceInputPage({super.key});

  @override
  State<VoiceInputPage> createState() => _VoiceInputPageState();
}

class _VoiceInputPageState extends State<VoiceInputPage> {
  bool _isRecording = false;
  String _transcription = '';
  String _translatedText = '';
  int _countdown = -1;
  double _audioLevel = 0.0;
  bool _isTranslating = false;
  bool _autoTranslate = true;
  SpeechLanguage _selectedLanguage = SpeechLanguage.tamil;
  List<SpeechLanguage> _availableLanguages = SpeechLanguage.all;
  String _detectedLanguage = '';

  @override
  void initState() {
    super.initState();
    _initializeVoiceService();
  }

  Future<void> _initializeVoiceService() async {
    final provider = context.read<AppProvider>();
    
    // Initialize speech recognition
    await provider.voiceService.initialize();
    
    // Get available languages
    final languages = await provider.voiceService.getAvailableLanguages();
    if (mounted) {
      setState(() {
        _availableLanguages = languages;
        if (!languages.contains(_selectedLanguage) && languages.isNotEmpty) {
          _selectedLanguage = languages.first;
        }
      });
    }
    
    // Listen to audio level changes
    provider.voiceService.audioLevelStream.listen((level) {
      if (mounted) {
        setState(() => _audioLevel = level);
      }
    });
    
    // Listen to silence countdown
    provider.voiceService.silenceCountdownStream.listen((countdown) {
      if (mounted) {
        setState(() => _countdown = countdown);
      }
    });
    
    // Listen to real-time transcription
    provider.voiceService.transcriptStream.listen((transcript) {
      if (mounted && transcript.isNotEmpty) {
        setState(() => _transcription = transcript);
      }
    });
  }

  Future<void> _toggleRecording() async {
    final provider = context.read<AppProvider>();
    
    if (_isRecording) {
      await provider.voiceService.stopRecording();
      setState(() {
        _isRecording = false;
        _countdown = -1;
      });
      
      // Get transcription result
      final result = await provider.voiceService.getTranscriptionResult(
        durationSeconds: 5,
        language: _selectedLanguage.code,
      );
      
      setState(() {
        _transcription = result.transcription;
        _detectedLanguage = result.language;
      });
      
      // Auto-translate if enabled and not English
      if (_autoTranslate && !_selectedLanguage.code.startsWith('en') && _transcription.isNotEmpty) {
        await _translateToEnglish();
      }
      
      provider.blockchainService.logAction('voice_recording', {
        'duration': 5,
        'language': result.language,
        'auto_translated': _autoTranslate,
      });
    } else {
      // Reset state
      setState(() {
        _transcription = '';
        _translatedText = '';
        _detectedLanguage = '';
      });
      
      await provider.voiceService.startRecording(language: _selectedLanguage.code);
      setState(() {
        _isRecording = true;
      });
      
      // Start silence detection
      final autoStopDuration = provider.preferences.autoStopDuration;
      provider.voiceService.startSilenceDetection(autoStopDuration, () {
        _toggleRecording();
      });
    }
  }

  Future<void> _translateToEnglish() async {
    if (_transcription.isEmpty) return;
    
    setState(() => _isTranslating = true);
    
    try {
      final provider = context.read<AppProvider>();
      final enhanced = await provider.enhancementService.enhanceText(
        _transcription,
        'translate_any_en',
      );
      
      if (mounted) {
        setState(() {
          _translatedText = enhanced.enhancedText;
          _isTranslating = false;
        });
      }
    } catch (e) {
      debugPrint('[VoiceInputPage] Translation error: $e');
      if (mounted) {
        setState(() => _isTranslating = false);
      }
    }
  }

  void _cancelAutoStop() {
    final provider = context.read<AppProvider>();
    provider.voiceService.cancelAutoStop();
    setState(() => _countdown = -1);
  }

  void _useTranslation() {
    setState(() {
      _transcription = _translatedText;
      _translatedText = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Auto-Stop'),
        actions: const [AppScreenMenuAction()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.paddingLg,
          child: Column(
            children: [
              // Language Selector
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.language,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<SpeechLanguage>(
                          value: _selectedLanguage,
                          isExpanded: true,
                          icon: Icon(
                            Icons.arrow_drop_down,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          items: _availableLanguages.map((lang) {
                            return DropdownMenuItem<SpeechLanguage>(
                              value: lang,
                              child: Text('${lang.flag}  ${lang.name}'),
                            );
                          }).toList(),
                          onChanged: _isRecording ? null : (lang) {
                            if (lang != null) {
                              setState(() => _selectedLanguage = lang);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: AppSpacing.md),
              
              // Auto-translate toggle
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.translate,
                      size: 20,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Auto-translate to English',
                        style: context.textStyles.bodyMedium,
                      ),
                    ),
                    Switch(
                      value: _autoTranslate,
                      onChanged: _isRecording ? null : (value) {
                        setState(() => _autoTranslate = value);
                      },
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: AppSpacing.xl),
              
              // Recording button
              GestureDetector(
                onTap: _toggleRecording,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: _isRecording
                          ? [
                              Theme.of(context).colorScheme.error,
                              Theme.of(context).colorScheme.error.withValues(alpha: 0.7),
                            ]
                          : [
                              Theme.of(context).colorScheme.secondary,
                              Theme.of(context).colorScheme.secondary.withValues(alpha: 0.7),
                            ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (_isRecording
                                ? Theme.of(context).colorScheme.error
                                : Theme.of(context).colorScheme.secondary)
                            .withValues(alpha: 0.4),
                        blurRadius: 24,
                        spreadRadius: _isRecording ? 8 : 0,
                      ),
                    ],
                  ),
                  child: Icon(
                    _isRecording ? Icons.stop : Icons.mic,
                    size: 64,
                    color: Colors.white,
                  ),
                )
                    .animate(
                      onPlay: (controller) => controller.repeat(),
                      target: _isRecording ? 1 : 0,
                    )
                    .scaleXY(
                      begin: 1.0,
                      end: 1.1,
                      duration: 1000.ms,
                      curve: Curves.easeInOut,
                    ),
              ),
              
              const SizedBox(height: AppSpacing.xl),
              
              Text(
                _isRecording ? 'Recording... (${_selectedLanguage.name})' : 'Tap to Start',
                style: context.textStyles.headlineSmall?.bold,
              ),
              
              const SizedBox(height: AppSpacing.md),
              
              // Audio level indicator
              if (_isRecording)
                Column(
                  children: [
                    Container(
                      height: 40,
                      width: 200,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: _audioLevel,
                          backgroundColor: Colors.transparent,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Theme.of(context).colorScheme.secondary,
                          ),
                        ),
                      ),
                    )
                        .animate(onPlay: (controller) => controller.repeat())
                        .shimmer(duration: 1500.ms),
                    
                    const SizedBox(height: AppSpacing.md),
                    
                    Text(
                      'Listening...',
                      style: context.textStyles.bodySmall?.withColor(
                        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    
                    // Show real-time transcription while recording
                    if (_transcription.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: AppSpacing.paddingSm,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.tertiaryContainer.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Text(
                          _transcription,
                          style: context.textStyles.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ],
                ),
              
              // Countdown warning
              if (_countdown > 0)
                Container(
                  padding: AppSpacing.paddingMd,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Stopping in $_countdown seconds...',
                        style: context.textStyles.bodyLarge?.bold.withColor(
                          Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextButton(
                        onPressed: _cancelAutoStop,
                        child: const Text('Cancel'),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 200.ms)
                    .scaleXY(begin: 0.9, end: 1.0),
              
              const SizedBox(height: AppSpacing.xl),
              
              // Auto-stop info
              Container(
                padding: AppSpacing.paddingMd,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.settings,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Auto-stop after ${provider.preferences.autoStopDuration} seconds of silence',
                        style: context.textStyles.bodySmall?.withColor(
                          Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Transcription result
              if (_transcription.isNotEmpty && !_isRecording) ...[
                const SizedBox(height: AppSpacing.xxl),
                
                Container(
                  width: double.infinity,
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
                          Icon(
                            Icons.check_circle,
                            color: LightModeColors.lightSuccess,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'Transcription',
                            style: context.textStyles.titleMedium?.bold,
                          ),
                          const Spacer(),
                          if (_detectedLanguage.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _detectedLanguage.toUpperCase(),
                                style: context.textStyles.labelSmall?.withColor(
                                  Theme.of(context).colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SelectableText(
                        _transcription,
                        style: context.textStyles.bodyLarge,
                      ),
                      
                      // Translation section
                      if (_isTranslating) ...[
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Translating to English...',
                              style: context.textStyles.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                            ),
                          ],
                        ),
                      ],
                      
                      if (_translatedText.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.lg),
                        Container(
                          width: double.infinity,
                          padding: AppSpacing.paddingMd,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.translate,
                                    size: 16,
                                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'English Translation',
                                    style: context.textStyles.labelMedium?.bold.withColor(
                                      Theme.of(context).colorScheme.onSecondaryContainer,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              SelectableText(
                                _translatedText,
                                style: context.textStyles.bodyLarge?.withColor(
                                  Theme.of(context).colorScheme.onSecondaryContainer,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextButton.icon(
                                onPressed: _useTranslation,
                                icon: const Icon(Icons.check, size: 18),
                                label: const Text('Use Translation'),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      
                      // Action buttons
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (_translatedText.isEmpty && !_isTranslating)
                            TextButton.icon(
                              onPressed: _translateToEnglish,
                              icon: const Icon(Icons.translate),
                              label: const Text('Translate to English'),
                            ),
                          TextButton.icon(
                            onPressed: () async {
                              final provider = context.read<AppProvider>();
                              final res = await provider.grammarService.correctSentence(
                                _translatedText.isNotEmpty ? _translatedText : _transcription,
                                provider.preferences.correctionMode,
                              );
                              setState(() => _transcription = res.correctedText);
                            },
                            icon: const Icon(Icons.spellcheck),
                            label: const Text('Correct Grammar'),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.2, end: 0),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
