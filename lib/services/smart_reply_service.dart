import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:nextype/models/smart_reply_model.dart';
import 'package:nextype/models/message_model.dart';
import 'package:nextype/services/groq_client.dart';

class SmartReplyService {
  Future<SmartReplyModel> generateReplies(
    MessageModel message,
    String appContext,
  ) async {
    debugPrint('[SmartReplyService] Generating replies for: ${message.content}');
    List<String> replies = [];

    try {
      final client = GroqClient();
      final tone = appContext == 'gmail'
          ? 'professional and concise'
          : appContext == 'linkedin'
              ? 'friendly professional with networking focus'
              : 'casual and friendly';
      final sys = 'You generate short, safe quick replies for a mobile keyboard.'
          ' Always return a JSON object with an array "replies" of 3 items max.'
          ' Keep under 60 characters each. No quotes or emojis unless appropriate.';
      final user = 'App: $appContext, tone: $tone. Incoming: "${message.content}".';
      final obj = await client.chatJson(messages: [
        {'role': 'system', 'content': '$sys Output a JSON object.'},
        {'role': 'user', 'content': user},
      ], model: 'llama-3.3-70b-versatile');
      replies = (obj['replies'] is List)
          ? (obj['replies'] as List).map((e) => '$e').where((e) => e.trim().isNotEmpty).cast<String>().toList()
          : <String>[];
    } catch (e) {
      debugPrint('[SmartReplyService] Groq failed, fallback: $e');
      await Future.delayed(Duration(milliseconds: 400));
      replies = _generateContextualReplies(message.content, appContext);
    }

    return SmartReplyModel(
      id: const Uuid().v4(),
      messageId: message.id,
      replies: replies,
      appContext: appContext,
      timestamp: DateTime.now(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  List<String> _generateContextualReplies(String messageContent, String appContext) {
    final lowerContent = messageContent.toLowerCase();

    // Question detection
    if (lowerContent.contains('?') || lowerContent.contains('can you') || lowerContent.contains('could you')) {
      return _generateQuestionReplies(lowerContent, appContext);
    }

    // Invitation detection
    if (lowerContent.contains('coffee') || lowerContent.contains('lunch') || lowerContent.contains('meeting')) {
      return _generateInvitationReplies(appContext);
    }

    // Work request detection
    if (lowerContent.contains('report') || lowerContent.contains('document') || lowerContent.contains('send')) {
      return _generateWorkReplies(appContext);
    }

    // Emotional/Thanks detection
    if (lowerContent.contains('thank') || lowerContent.contains('appreciate')) {
      return _generateGratitudeReplies(appContext);
    }

    // Default replies
    return _generateDefaultReplies(appContext);
  }

  List<String> _generateQuestionReplies(String content, String appContext) {
    if (appContext == 'whatsapp') {
      return [
        'Yes, absolutely! Let me know when.',
        'Sure thing! What time works for you?',
        'I\'m not sure, let me check and get back to you.',
      ];
    } else if (appContext == 'gmail') {
      return [
        'Yes, I can help with that. Please provide more details.',
        'Certainly. I\'ll look into this and respond shortly.',
        'I\'ll need to review this first. Can I get back to you tomorrow?',
      ];
    }
    return [
      'Yes, I can do that.',
      'Let me check and get back to you.',
      'Sure, no problem!',
    ];
  }

  List<String> _generateInvitationReplies(String appContext) {
    if (appContext == 'whatsapp') {
      return [
        'Yeah, sounds great! What time?',
        'I\'d love to! When were you thinking?',
        'Sorry, I\'m busy then. How about later this week?',
      ];
    }
    return [
      'That sounds wonderful. What time works for you?',
      'I\'d be happy to join. Please send me the details.',
      'Unfortunately I\'m not available. Can we reschedule?',
    ];
  }

  List<String> _generateWorkReplies(String appContext) {
    if (appContext == 'gmail') {
      return [
        'Absolutely. I\'ll have it to you by 5 PM today.',
        'Yes, I\'m finishing it now and will send within the hour.',
        'May I have until tomorrow morning to ensure accuracy?',
      ];
    } else if (appContext == 'linkedin') {
      return [
        'I\'d be happy to help. Let me review and get back to you.',
        'Thank you for reaching out. I\'ll send that over shortly.',
        'Certainly. I\'ll prepare that and share it with you by EOD.',
      ];
    }
    return [
      'Sure, I\'ll send it over.',
      'Give me a moment, I\'ll get that to you.',
      'On it! You\'ll have it soon.',
    ];
  }

  List<String> _generateGratitudeReplies(String appContext) {
    if (appContext == 'whatsapp') {
      return [
        'No problem! Happy to help 😊',
        'Anytime! Let me know if you need anything else.',
        'You\'re welcome! 👍',
      ];
    }
    return [
      'You\'re very welcome!',
      'Happy to help anytime.',
      'My pleasure!',
    ];
  }

  List<String> _generateDefaultReplies(String appContext) {
    if (appContext == 'whatsapp') {
      return [
        'Thanks for letting me know!',
        'Got it, thanks!',
        'Sounds good! 👍',
      ];
    } else if (appContext == 'gmail') {
      return [
        'Thank you for the update.',
        'Acknowledged. I\'ll proceed accordingly.',
        'Thank you for bringing this to my attention.',
      ];
    }
    return [
      'Thank you for the message.',
      'Understood, thanks.',
      'I appreciate you letting me know.',
    ];
  }

  Future<SmartReplyModel> mockReplyGeneration(MessageModel message) async {
    return generateReplies(message, message.appContext);
  }
}
