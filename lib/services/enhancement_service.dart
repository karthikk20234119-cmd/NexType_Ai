import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:nextype/models/enhancement_model.dart';
import 'package:nextype/services/groq_client.dart';

class EnhancementService {
  Future<EnhancementModel> enhanceText(String text, String type) async {
    debugPrint('[EnhancementService] Enhancing text with type: $type');
    String enhanced;

    try {
      final client = GroqClient();
      final system = 'You are a writing assistant for a mobile keyboard. '
          'Perform the requested transformation precisely. '
          'If asked to translate, translate Tamil to natural English unless specified otherwise. '
          'Respond with the final text only.';
      final user = _promptForType(type, text);
      final result = await client.chat(messages: [
        {'role': 'system', 'content': system},
        {'role': 'user', 'content': user},
      ], model: 'llama-3.3-70b-versatile', extra: {'temperature': 0.2});
      enhanced = result.trim().isEmpty ? text : result.trim();
    } catch (e) {
      debugPrint('[EnhancementService] Groq failed, fallback: $e');
      // graceful fallback
      await Future.delayed(Duration(milliseconds: 400 + DateTime.now().millisecond % 300));
      enhanced = _applyEnhancement(text, type);
    }

    return EnhancementModel(
      id: const Uuid().v4(),
      originalText: text,
      enhancedText: enhanced,
      type: type,
      timestamp: DateTime.now(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  String _promptForType(String type, String text) {
    final t = type.toLowerCase();
    if (t == 'translate' || t == 'translate_ta_en' || t == 'translate_any_en') {
      return '''You are an expert translator specializing in Indian languages (Tamil, Hindi, Telugu, Kannada, Malayalam).

Translate the following text to natural, fluent English.

The input may contain:
- Pure Tamil script (தமிழ்)
- Pure Hindi script (हिंदी)
- Romanized/transliterated text (like "naan pogiren" = "I am going", "kal" = "tomorrow")
- Code-switched mix of Indian language + English words
- Numbers mixed with text

Translation Rules:
1. Preserve the original meaning and intent exactly
2. Use natural English phrasing, NOT literal word-by-word translation
3. Keep proper nouns, names, and place names unchanged
4. Keep numbers as digits (e.g., "3 மணி" → "3 o'clock")
5. If the input is already in English, just clean up any grammar issues
6. Output ONLY the English translation, nothing else - no quotes, no explanations

Text: $text''';
    }
    switch (t) {
      case 'professional':
        return 'Rewrite professionally and politely: ```$text```';
      case 'casual':
        return 'Rewrite casually and friendly: ```$text```';
      case 'concise':
        return 'Rewrite concisely in one sentence: ```$text```';
      case 'elaborate':
        return 'Expand with a bit more detail but stay clear: ```$text```';
      case 'empathetic':
        return 'Make it empathetic and supportive: ```$text```';
      case 'assertive':
        return 'Make it confident and assertive without being rude: ```$text```';
      case 'simplify':
        return 'Rewrite in simpler, plain English: ```$text```';
      case 'formalize':
        return 'Rewrite in formal English: ```$text```';
      case 'rephrase':
        return 'Paraphrase to avoid repetition but keep meaning: ```$text```';
      case 'summarize':
        return 'Summarize briefly in one sentence: ```$text```';
      case 'expand':
        return 'Add one clarifying sentence: ```$text```';
      default:
        return 'Improve clarity and tone: ```$text```';
    }
  }

  String _applyEnhancement(String text, String type) {
    switch (type.toLowerCase()) {
      case 'professional':
        return _makeProfessional(text);
      case 'casual':
        return _makeCasual(text);
      case 'concise':
        return _makeConcise(text);
      case 'elaborate':
        return _makeElaborate(text);
      case 'empathetic':
        return _makeEmpathetic(text);
      case 'assertive':
        return _makeAssertive(text);
      case 'translate':
      case 'translate_ta_en':
      case 'translate_any_en':
        return _translateText(text);
      case 'simplify':
        return _simplifyText(text);
      case 'formalize':
        return _formalizeText(text);
      case 'rephrase':
        return _rephraseText(text);
      case 'summarize':
        return _summarizeText(text);
      case 'expand':
        return _expandText(text);
      default:
        return text;
    }
  }

  String _makeProfessional(String text) {
    return text
        .replaceAll('yeah', 'yes')
        .replaceAll('Yeah', 'Yes')
        .replaceAll('nope', 'no')
        .replaceAll('Nope', 'No')
        .replaceAll('gonna', 'going to')
        .replaceAll('wanna', 'want to')
        .replaceAll('!', '.')
        .replaceAll(RegExp(r'😊|👍|😄'), '')
        .trim() +
        ' Thank you for your consideration.';
  }

  String _makeCasual(String text) {
    if (!text.contains('!') && !text.contains('😊')) {
      return text.trim() + ' 😊';
    }
    return text;
  }

  String _makeConcise(String text) {
    final words = text.split(' ');
    if (words.length > 10) {
      return words.take(10).join(' ') + '...';
    }
    return text.trim();
  }

  String _makeElaborate(String text) {
    return text.trim() + ' I wanted to provide additional context on this matter to ensure clarity and mutual understanding.';
  }

  String _makeEmpathetic(String text) {
    return 'I understand your perspective, and ' + text.toLowerCase().trim() + ' I appreciate you sharing this with me.';
  }

  String _makeAssertive(String text) {
    return 'I need to be clear: ' + text.trim() + ' This is important to me.';
  }

  String _translateText(String text) {
    // Mock translation - in reality would call translation API
    if (text.contains('hello') || text.contains('Hello')) {
      return 'வணக்கம்';
    } else if (text.contains('thanks') || text.contains('Thanks')) {
      return 'நன்றி';
    } else if (text.contains('goodbye') || text.contains('Goodbye')) {
      return 'பிரியாவிடை';
    }
    return '[Translated]: ' + text;
  }

  String _simplifyText(String text) {
    return text
        .replaceAll('utilize', 'use')
        .replaceAll('facilitate', 'help')
        .replaceAll('endeavor', 'try')
        .replaceAll('aforementioned', 'mentioned')
        .replaceAll('consequently', 'so');
  }

  String _formalizeText(String text) {
    return text
        .replaceAll('use', 'utilize')
        .replaceAll('help', 'facilitate')
        .replaceAll('try', 'endeavor')
        .replaceAll('so', 'consequently');
  }

  String _rephraseText(String text) {
    // Simple rephrasing mock
    if (text.startsWith('I')) {
      return text.replaceFirst('I', 'We');
    }
    return 'In other words, ' + text.toLowerCase();
  }

  String _summarizeText(String text) {
    final sentences = text.split('.');
    if (sentences.isNotEmpty) {
      return sentences.first.trim() + '.';
    }
    return text;
  }

  String _expandText(String text) {
    return text.trim() + ' This is particularly relevant given the current context and circumstances we are facing.';
  }

  Future<EnhancementModel> mockAIEnhancement(String text, String type) async {
    return enhanceText(text, type);
  }
}
