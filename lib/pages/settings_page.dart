import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:nextype/theme.dart';
import 'package:nextype/providers/app_provider.dart';
import 'package:nextype/nav.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/services.dart';
import 'package:nextype/services/groq_client.dart';
import 'package:nextype/services/deepgram_service.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final Map<String, TextEditingController> _apiKeyControllers = {
    'deepgram': TextEditingController(),
    'groq': TextEditingController(),
    'mistral': TextEditingController(),
  };
  final TextEditingController _passphraseController = TextEditingController();
  bool _testingGroq = false;
  bool _testingDeepgram = false;
  String? _groqStatus;
  String? _deepgramStatus;

  @override
  void dispose() {
    for (final controller in _apiKeyControllers.values) {
      controller.dispose();
    }
    _passphraseController.dispose();
    super.dispose();
  }

  String _getHapticLabel(int intensity) {
    switch (intensity) {
      case 0: return 'Off';
      case 1: return 'Light';
      case 2: return 'Medium';
      case 3: return 'Strong';
      default: return 'Medium';
    }
  }

  Future<void> _saveAPIKey(String service) async {
    final provider = context.read<AppProvider>();
    final key = _apiKeyControllers[service]!.text.trim();

    if (key.isEmpty) return;

    final isValid = await provider.apiKeyService.validateAPIKey(service, key);

    if (!mounted) return;

    if (isValid) {
      await provider.apiKeyService.storeAPIKey(service, key);
      _apiKeyControllers[service]!.clear();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${provider.apiKeyService.getAPIKeyName(service)} API key saved!'),
          backgroundColor: LightModeColors.lightSuccess,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid API key format'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: const [AppScreenMenuAction()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.paddingLg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'API Keys',
                style: context.textStyles.titleLarge?.bold,
              ),
              
              const SizedBox(height: AppSpacing.sm),
              
              Text(
                'Configure Enterprise AI Services to enable advanced features',
                style: context.textStyles.bodyMedium?.withColor(
                  Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              
              const SizedBox(height: AppSpacing.lg),
              
              _buildAPIKeySection('deepgram'),
              const SizedBox(height: AppSpacing.md),
              _buildAPIKeySection('groq'),
              const SizedBox(height: AppSpacing.md),
              _buildAPIKeySection('mistral'),
              
              const SizedBox(height: AppSpacing.xxl),

              Text(
                'Diagnostics',
                style: context.textStyles.titleLarge?.bold,
              ),

              const SizedBox(height: AppSpacing.lg),

              Card(
                child: Padding(
                  padding: AppSpacing.paddingMd,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(Icons.health_and_safety, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(width: AppSpacing.sm),
                        Text('Service Health Checks', style: context.textStyles.titleMedium?.bold),
                      ]),
                      const SizedBox(height: AppSpacing.md),
                      Row(children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _testingGroq
                                ? null
                                : () async {
                                    setState(() => _testingGroq = true);
                                    final ok = await GroqClient().ping();
                                    setState(() {
                                      _testingGroq = false;
                                      _groqStatus = ok ? 'Groq OK' : 'Groq failed';
                                    });
                                  },
                            icon: Icon(Icons.smart_toy, color: Theme.of(context).colorScheme.onPrimary),
                            label: Text(_testingGroq ? 'Testing Groq…' : 'Test Groq'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _testingDeepgram
                                ? null
                                : () async {
                                    setState(() => _testingDeepgram = true);
                                    final ok = await DeepgramService().checkAuth();
                                    setState(() {
                                      _testingDeepgram = false;
                                      _deepgramStatus = ok ? 'Deepgram OK' : 'Deepgram failed';
                                    });
                                  },
                            icon: Icon(Icons.mic, color: Theme.of(context).colorScheme.onPrimary),
                            label: Text(_testingDeepgram ? 'Testing Deepgram…' : 'Test Deepgram'),
                          ),
                        ),
                      ]),
                      const SizedBox(height: AppSpacing.sm),
                      if (_groqStatus != null || _deepgramStatus != null)
                        Text(
                          [if (_groqStatus != null) _groqStatus!, if (_deepgramStatus != null) _deepgramStatus!].join(' • '),
                          style: context.textStyles.labelMedium?.withColor(Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                        ),
                    ],
                  ),
                ),
              ),
              
              Text(
                'Preferences',
                style: context.textStyles.titleLarge?.bold,
              ),
              
              const SizedBox(height: AppSpacing.lg),
              
              Card(
                child: Padding(
                  padding: AppSpacing.paddingMd,
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.timer, color: Theme.of(context).colorScheme.primary),
                        title: const Text('Auto-Stop Duration'),
                        subtitle: Text('${provider.preferences.autoStopDuration} seconds'),
                        trailing: DropdownButton<int>(
                          value: provider.preferences.autoStopDuration,
                          items: [3, 5, 6, 7, 10, 15]
                              .map((seconds) => DropdownMenuItem(
                                    value: seconds,
                                    child: Text('$seconds s'),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              provider.updatePreference('autoStopDuration', value);
                            }
                          },
                        ),
                      ),
                      
                      const Divider(),
                      
                      ListTile(
                        leading: Icon(Icons.edit, color: Theme.of(context).colorScheme.tertiary),
                        title: const Text('Correction Mode'),
                        subtitle: Text(provider.preferences.correctionMode.toUpperCase()),
                        trailing: DropdownButton<String>(
                          value: provider.preferences.correctionMode,
                          items: ['conservative', 'balanced', 'aggressive']
                              .map((mode) => DropdownMenuItem(
                                    value: mode,
                                    child: Text(mode.toUpperCase()),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              provider.updatePreference('correctionMode', value);
                            }
                          },
                        ),
                      ),
                      
                      const Divider(),
                      
                      SwitchListTile(
                        secondary: Icon(Icons.security, color: Theme.of(context).colorScheme.secondary),
                        title: const Text('Privacy Mode'),
                        subtitle: const Text('Enhanced blockchain protection'),
                        value: provider.preferences.privacyMode,
                        onChanged: (value) {
                          provider.updatePreference('privacyMode', value);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: AppSpacing.lg),
              
              Text(
                'Keyboard Settings',
                style: context.textStyles.titleLarge?.bold,
              ),
              
              const SizedBox(height: AppSpacing.lg),
              
              Card(
                child: Padding(
                  padding: AppSpacing.paddingMd,
                  child: Column(
                    children: [
                      // Haptic Feedback
                      ListTile(
                        leading: Icon(Icons.vibration, color: Theme.of(context).colorScheme.primary),
                        title: const Text('Haptic Feedback'),
                        subtitle: Text(_getHapticLabel(provider.preferences.hapticIntensity)),
                        trailing: DropdownButton<int>(
                          value: provider.preferences.hapticIntensity,
                          items: const [
                            DropdownMenuItem(value: 0, child: Text('Off')),
                            DropdownMenuItem(value: 1, child: Text('Light')),
                            DropdownMenuItem(value: 2, child: Text('Medium')),
                            DropdownMenuItem(value: 3, child: Text('Strong')),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              provider.updatePreference('hapticIntensity', value);
                              // Demo the haptic
                              if (value == 1) HapticFeedback.selectionClick();
                              if (value == 2) HapticFeedback.mediumImpact();
                              if (value == 3) HapticFeedback.heavyImpact();
                            }
                          },
                        ),
                      ),
                      
                      const Divider(),
                      
                      // Auto-Punctuation
                      SwitchListTile(
                        secondary: Icon(Icons.auto_fix_high, color: Theme.of(context).colorScheme.tertiary),
                        title: const Text('Auto-Punctuation'),
                        subtitle: const Text('Double-space adds period'),
                        value: provider.preferences.autoPunctuation,
                        onChanged: (value) {
                          provider.updatePreference('autoPunctuation', value);
                        },
                      ),
                      
                      const Divider(),
                      
                      // Auto-Capitalize
                      SwitchListTile(
                        secondary: Icon(Icons.format_size, color: Theme.of(context).colorScheme.secondary),
                        title: const Text('Auto-Capitalize'),
                        subtitle: const Text('Capitalize after sentence end'),
                        value: provider.preferences.autoCapitalize,
                        onChanged: (value) {
                          provider.updatePreference('autoCapitalize', value);
                        },
                      ),
                      
                      const Divider(),
                      
                      // Sound Feedback
                      SwitchListTile(
                        secondary: Icon(Icons.volume_up, color: Theme.of(context).colorScheme.primary),
                        title: const Text('Key Sound'),
                        subtitle: const Text('Play sound on keypress'),
                        value: provider.preferences.keySound,
                        onChanged: (value) {
                          provider.updatePreference('keySound', value);
                        },
                      ),
                      
                      const Divider(),
                      
                      // Show Number Row
                      SwitchListTile(
                        secondary: Icon(Icons.onetwothree, color: Theme.of(context).colorScheme.tertiary),
                        title: const Text('Number Row'),
                        subtitle: const Text('Show numbers above keyboard'),
                        value: provider.preferences.showNumberRow,
                        onChanged: (value) {
                          provider.updatePreference('showNumberRow', value);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: AppSpacing.lg),
              
              Text(
                'AI Features',
                style: context.textStyles.titleLarge?.bold,
              ),
              
              const SizedBox(height: AppSpacing.lg),
              
              Card(
                child: Padding(
                  padding: AppSpacing.paddingMd,
                  child: Column(
                    children: [
                      // Auto-Translate
                      SwitchListTile(
                        secondary: Icon(Icons.translate, color: Theme.of(context).colorScheme.primary),
                        title: const Text('Auto-Translate'),
                        subtitle: const Text('Translate non-English text automatically'),
                        value: provider.preferences.autoTranslate,
                        onChanged: (value) {
                          provider.updatePreference('autoTranslate', value);
                        },
                      ),
                      
                      const Divider(),
                      
                      // Default Translation Language
                      ListTile(
                        leading: Icon(Icons.language, color: Theme.of(context).colorScheme.secondary),
                        title: const Text('Default Input Language'),
                        subtitle: Text(provider.preferences.defaultLanguage),
                        trailing: DropdownButton<String>(
                          value: provider.preferences.defaultLanguage,
                          items: const [
                            DropdownMenuItem(value: 'Tamil', child: Text('🇮🇳 Tamil')),
                            DropdownMenuItem(value: 'Hindi', child: Text('🇮🇳 Hindi')),
                            DropdownMenuItem(value: 'Telugu', child: Text('🇮🇳 Telugu')),
                            DropdownMenuItem(value: 'Kannada', child: Text('🇮🇳 Kannada')),
                            DropdownMenuItem(value: 'English', child: Text('🇬🇧 English')),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              provider.updatePreference('defaultLanguage', value);
                            }
                          },
                        ),
                      ),
                      
                      const Divider(),
                      
                      // Default Tone
                      ListTile(
                        leading: Icon(Icons.psychology, color: Theme.of(context).colorScheme.tertiary),
                        title: const Text('Default Tone'),
                        subtitle: Text(provider.preferences.defaultTone),
                        trailing: DropdownButton<String>(
                          value: provider.preferences.defaultTone,
                          items: const [
                            DropdownMenuItem(value: 'Auto', child: Text('Auto')),
                            DropdownMenuItem(value: 'Professional', child: Text('Professional')),
                            DropdownMenuItem(value: 'Casual', child: Text('Casual')),
                            DropdownMenuItem(value: 'Friendly', child: Text('Friendly')),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              provider.updatePreference('defaultTone', value);
                            }
                          },
                        ),
                      ),
                      
                      const Divider(),
                      
                      // Smart Replies Context
                      SwitchListTile(
                        secondary: Icon(Icons.smart_toy, color: Theme.of(context).colorScheme.primary),
                        title: const Text('Context-Aware Replies'),
                        subtitle: const Text('Adapt replies to app (WhatsApp, Gmail, etc.)'),
                        value: provider.preferences.contextAwareReplies,
                        onChanged: (value) {
                          provider.updatePreference('contextAwareReplies', value);
                        },
                      ),
                    ],
                  ),
                ),
              ),

              Card(
                child: Padding(
                  padding: AppSpacing.paddingMd,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(Icons.lock, color: Theme.of(context).colorScheme.secondary),
                        const SizedBox(width: AppSpacing.sm),
                        Text('Security & Encryption', style: context.textStyles.titleMedium?.bold),
                      ]),
                      const SizedBox(height: AppSpacing.md),
                      SwitchListTile(
                        secondary: Icon(Icons.shield, color: Theme.of(context).colorScheme.primary),
                        title: const Text('Enable End-to-End Encryption'),
                        subtitle: const Text('Encrypt high-privacy actions on-device'),
                        value: provider.preferences.e2eEnabled,
                        onChanged: (v) async {
                          if (v && !provider.encryptionService.isReady) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Set a passphrase first'), behavior: SnackBarBehavior.floating),
                            );
                            return;
                          }
                          await provider.updatePreference('e2eEnabled', v);
                        },
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _passphraseController,
                        decoration: InputDecoration(
                          hintText: provider.encryptionService.isReady ? 'Passphrase set' : 'Create/enter passphrase',
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.check),
                            onPressed: () async {
                              final pass = _passphraseController.text.trim();
                              if (pass.isEmpty) return;
                              try {
                                await provider.encryptionService.setPassphrase(pass);
                                await provider.updatePreference('e2eEnabled', true);
                                _passphraseController.clear();
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: const Text('Encryption enabled'), backgroundColor: LightModeColors.lightSuccess, behavior: SnackBarBehavior.floating),
                                );
                              } catch (e) {
                                debugPrint('Failed to set passphrase: $e');
                              }
                            },
                          ),
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () async {
                            provider.encryptionService.clearKey();
                            await provider.updatePreference('e2eEnabled', false);
                          },
                          icon: const Icon(Icons.no_encryption_gmailerrorred),
                          label: const Text('Clear Key'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: AppSpacing.xxl),
              
              Text(
                'About',
                style: context.textStyles.titleLarge?.bold,
              ),
              
              const SizedBox(height: AppSpacing.lg),
              
              Card(
                child: Padding(
                  padding: AppSpacing.paddingLg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NexType AI Keyboard',
                        style: context.textStyles.titleMedium?.bold,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Version 1.0.0',
                        style: context.textStyles.bodySmall?.withColor(
                          Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'A revolutionary AI-powered keyboard demonstration featuring voice recognition, grammar correction, smart replies, and blockchain privacy.',
                        style: context.textStyles.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: (kDebugMode || kProfileMode)
          ? FloatingActionButton.extended(
              heroTag: 'quick_paste_fab',
              onPressed: _quickPaste,
              icon: Icon(Icons.paste, color: Theme.of(context).colorScheme.onPrimary),
              label: const Text('Quick Paste'),
            )
          : null,
    );
  }

  Widget _buildAPIKeySection(String service) {
    final provider = context.read<AppProvider>();
    
    return Card(
      child: Padding(
        padding: AppSpacing.paddingLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  service == 'deepgram' ? Icons.mic : Icons.smart_toy,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    provider.apiKeyService.getAPIKeyName(service),
                    style: context.textStyles.titleMedium?.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final url = _signupUrl(service);
                    if (url == null) return;
                    try {
                      final uri = Uri.parse(url);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri, mode: LaunchMode.externalApplication);
                      } else {
                         // Fallback just in case
                         await Clipboard.setData(ClipboardData(text: url));
                         if (!mounted) return;
                         ScaffoldMessenger.of(context).showSnackBar(
                           SnackBar(content: Text('Could not open browser. URL copied.'), behavior: SnackBarBehavior.floating),
                         );
                      }
                    } catch (e) {
                      debugPrint('Error launching URL: $e');
                    }
                  },
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Get Key'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              provider.apiKeyService.getAPIKeyDescription(service),
              style: context.textStyles.bodySmall?.withColor(
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _apiKeyControllers[service],
              decoration: InputDecoration(
                hintText: 'Enter API key',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.save),
                  onPressed: () => _saveAPIKey(service),
                ),
              ),
              obscureText: true,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _quickPaste() async {
    try {
      final data = await Clipboard.getData('text/plain');
      final text = data?.text?.trim();
      if (text == null || text.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Clipboard is empty'), behavior: SnackBarBehavior.floating),
        );
        return;
      }

      // Heuristics to detect Groq and Deepgram keys from a single blob
      String? groqKey;
      String? deepgramKey;

      // Groq keys usually start with gsk_
      final groqMatch = RegExp(r'gsk_[A-Za-z0-9_\-]+[A-Za-z0-9]').firstMatch(text);
      if (groqMatch != null) {
        groqKey = groqMatch.group(0);
      }

      // Deepgram: sometimes dg_..., or long hex token (32-64 chars)
      final dgPrefix = RegExp(r'dg_[A-Za-z0-9_\-]+[A-Za-z0-9]').firstMatch(text);
      if (dgPrefix != null) {
        deepgramKey = dgPrefix.group(0);
      } else {
        final hexMatch = RegExp(r'\b[a-fA-F0-9]{32,64}\b').firstMatch(text);
        if (hexMatch != null) {
          deepgramKey = hexMatch.group(0);
        }
      }

      int saved = 0;

      if (groqKey != null && groqKey.isNotEmpty) {
        _apiKeyControllers['groq']!.text = groqKey;
        await _saveAPIKey('groq');
        saved++;
      }
      if (deepgramKey != null && deepgramKey.isNotEmpty) {
        _apiKeyControllers['deepgram']!.text = deepgramKey;
        await _saveAPIKey('deepgram');
        saved++;
      }

      if (saved == 0) {
        // Fallback: paste into the first empty field to speed manual save
        if (_apiKeyControllers['groq']!.text.isEmpty) {
          _apiKeyControllers['groq']!.text = text;
        } else if (_apiKeyControllers['deepgram']!.text.isEmpty) {
          _apiKeyControllers['deepgram']!.text = text;
        } else if (_apiKeyControllers['mistral']!.text.isEmpty) {
          _apiKeyControllers['mistral']!.text = text;
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pasted clipboard text. Tap save to store.'), behavior: SnackBarBehavior.floating),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Quick-pasted $saved key(s) from clipboard'),
            backgroundColor: LightModeColors.lightSuccess,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      debugPrint('[SettingsPage] QuickPaste failed: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quick Paste failed'), behavior: SnackBarBehavior.floating),
      );
    }
  }

  String? _signupUrl(String service) {
    switch (service) {
      case 'deepgram':
        return 'https://console.deepgram.com/signup';
      case 'groq':
        return 'https://console.groq.com/keys';
      case 'mistral':
        return 'https://console.mistral.ai/api-keys/';
    }
    return null;
  }
}
