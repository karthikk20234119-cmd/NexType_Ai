import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:nextype/theme.dart';
import 'package:nextype/providers/app_provider.dart';
import 'package:nextype/nav.dart';
import 'package:nextype/models/message_model.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SmartReplyPage extends StatefulWidget {
  const SmartReplyPage({super.key});

  @override
  State<SmartReplyPage> createState() => _SmartReplyPageState();
}

class _SmartReplyPageState extends State<SmartReplyPage> {
  List<String> _replies = [];
  bool _isLoading = false;
  String _selectedApp = 'whatsapp';
  String _incomingMessage = 'Want to grab coffee later?';

  final Map<String, List<String>> _sampleMessages = {
    'whatsapp': [
      'Want to grab coffee later?',
      'Did you see the game last night?',
      'Thanks for your help!',
      'What time should we meet?',
    ],
    'gmail': [
      'Can you send me the Q4 report by EOD?',
      'I need your feedback on the proposal.',
      'Meeting rescheduled to tomorrow at 2 PM.',
      'Please review the attached document.',
    ],
    'linkedin': [
      'Would you like to connect?',
      'I saw your post about AI. Very insightful!',
      'Are you open to collaboration opportunities?',
      'Thank you for endorsing my skills.',
    ],
  };

  @override
  void initState() {
    super.initState();
    _generateReplies();
  }

  Future<void> _generateReplies() async {
    setState(() {
      _isLoading = true;
      _replies = [];
    });

    final provider = context.read<AppProvider>();
    
    final message = MessageModel(
      id: const Uuid().v4(),
      content: _incomingMessage,
      sender: 'Friend',
      appContext: _selectedApp,
      conversationHistory: [],
      timestamp: DateTime.now(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    try {
      final result = await provider.replyService.generateReplies(message, _selectedApp);
      
      setState(() {
        _replies = result.replies;
        _isLoading = false;
      });
      
      provider.blockchainService.logAction('smart_reply', {
        'app': _selectedApp,
        'reply_count': result.replies.length,
      });
    } catch (e) {
      debugPrint('Error generating replies: $e');
      setState(() => _isLoading = false);
    }
  }

  void _selectReply(String reply) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text('Reply inserted: "$reply"')),
          ],
        ),
        backgroundColor: LightModeColors.lightSuccess,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Reply'),
        actions: const [AppScreenMenuAction()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.paddingLg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select App Context',
                style: context.textStyles.titleMedium?.bold,
              ),
              
              const SizedBox(height: AppSpacing.md),
              
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _buildAppChip('whatsapp', '💬 WhatsApp', LightModeColors.lightSuccess),
                  _buildAppChip('gmail', '📧 Gmail', Theme.of(context).colorScheme.error),
                  _buildAppChip('linkedin', '💼 LinkedIn', Theme.of(context).colorScheme.primary),
                ],
              ),
              
              const SizedBox(height: AppSpacing.xl),
              
              Text(
                'Incoming Message',
                style: context.textStyles.titleMedium?.bold,
              ),
              
              const SizedBox(height: AppSpacing.md),
              
              _buildMessageBubble(_incomingMessage, false),
              
              const SizedBox(height: AppSpacing.sm),
              
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _sampleMessages[_selectedApp]!
                    .map((msg) => ActionChip(
                          label: Text(
                            msg,
                            style: const TextStyle(fontSize: 11),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onPressed: () {
                            setState(() => _incomingMessage = msg);
                            _generateReplies();
                          },
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ))
                    .toList(),
              ),
              
              const SizedBox(height: AppSpacing.xl),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'AI-Generated Replies',
                    style: context.textStyles.titleMedium?.bold,
                  ),
                  if (!_isLoading)
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: _generateReplies,
                    ),
                ],
              ),
              
              const SizedBox(height: AppSpacing.md),
              
              if (_isLoading)
                Center(
                  child: Column(
                    children: [
                      const SizedBox(height: AppSpacing.xl),
                      CircularProgressIndicator(
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Analyzing message...',
                        style: context.textStyles.bodyMedium?.withColor(
                          Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                )
                    .animate(onPlay: (controller) => controller.repeat())
                    .shimmer(duration: 1500.ms),
              
              if (!_isLoading && _replies.isNotEmpty)
                ..._replies.asMap().entries.map((entry) {
                  final index = entry.key;
                  final reply = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildReplyOption(reply, index + 1),
                  )
                      .animate(delay: (index * 100).ms)
                      .fadeIn(duration: 400.ms)
                      .slideX(begin: 0.2, end: 0);
                }),
              
              const SizedBox(height: AppSpacing.xl),
              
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
                        Icon(Icons.lightbulb_outline, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'How it works',
                          style: context.textStyles.titleMedium?.bold,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'NexType analyzes the incoming message and conversation context to generate 2-3 contextually appropriate replies. The AI adjusts the tone based on the app (casual for WhatsApp, professional for Gmail, networking-focused for LinkedIn).',
                      style: context.textStyles.bodyMedium?.withColor(
                        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                      ),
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

  Widget _buildAppChip(String appId, String label, Color color) {
    final isSelected = _selectedApp == appId;
    
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedApp = appId;
            _incomingMessage = _sampleMessages[appId]!.first;
          });
          _generateReplies();
        }
      },
      selectedColor: color,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }

  Widget _buildMessageBubble(String message, bool isOwn) {
    return Align(
      alignment: isOwn ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: AppSpacing.paddingMd,
        decoration: BoxDecoration(
          color: isOwn
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Text(
          message,
          style: context.textStyles.bodyMedium?.withColor(
            isOwn
                ? Theme.of(context).colorScheme.onPrimary
                : Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }

  Widget _buildReplyOption(String reply, int number) {
    return InkWell(
      onTap: () => _selectReply(reply),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: AppSpacing.paddingMd,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: Theme.of(context).colorScheme.secondary,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondary,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$number',
                  style: context.textStyles.bodyMedium?.bold.withColor(
                    Theme.of(context).colorScheme.onSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                reply,
                style: context.textStyles.bodyMedium,
              ),
            ),
            Icon(
              Icons.touch_app,
              color: Theme.of(context).colorScheme.secondary,
            ),
          ],
        ),
      ),
    );
  }
}
