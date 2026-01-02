import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:nextype/models/grammar_correction_model.dart';
import 'package:nextype/services/groq_client.dart';

class GrammarCorrectionService {
  Future<GrammarCorrectionModel> correctSentence(
    String text,
    String mode, {
    String platform = 'general',
  }) async {
    debugPrint('[GrammarCorrectionService] Correcting: $text (mode: $mode, platform: $platform)');
    String corrected;
    List<TextChange> changes = [];

    try {
      final client = GroqClient();
      final style = switch (mode) {
        'aggressive' => 'maximum polish and formal tone',
        'conservative' => 'fix only obvious grammar/spelling and keep style',
        _ => 'smart balance: fix grammar/punctuation; keep tone natural',
      };
      
      String contextInstruction = '';
      if (platform.toLowerCase() == 'whatsapp' || platform.toLowerCase() == 'instagram') {
        contextInstruction = 'Context: Social chat (WhatsApp/Instagram). Allow emojis, relax strict punctuation, keep it casual.';
      } else if (platform.toLowerCase() == 'email' || platform.toLowerCase() == 'linkedin') {
        contextInstruction = 'Context: Professional Email/LinkedIn. Ensure perfect capitalization, formal tone, and complete sentences.';
      } else if (platform.toLowerCase() == 'slack') {
        contextInstruction = 'Context: Slack. Professional but concise.';
      }

      final sys = 'You are a precise grammar corrector for a mobile keyboard. '
          'Return only JSON with keys "corrected" and optional "notes" (array of {type, from, to}). '
          'Preserve meaning. $contextInstruction';
      
      final user = 'Mode: $style. Input: "$text"';
      final obj = await client.chatJson(messages: [
        {'role': 'system', 'content': '$sys Output a JSON object.'},
        {'role': 'user', 'content': user},
      ], model: 'llama-3.3-70b-versatile');
      corrected = (obj['corrected'] ?? obj['text'] ?? '') as String;
      if (corrected.isEmpty) corrected = text; // safety
      final notes = (obj['notes'] is List) ? (obj['notes'] as List) : [];
      for (final n in notes) {
        if (n is Map && n['type'] != null) {
          changes.add(TextChange(type: '${n['type']}', original: '${n['from'] ?? ''}', corrected: '${n['to'] ?? ''}'));
        }
      }
    } catch (e) {
      debugPrint('[GrammarCorrectionService] Groq failed, fallback: $e');
      await Future.delayed(Duration(milliseconds: 150));
      corrected = _applyCorrectionRules(text, mode, platform);
      changes = _identifyChanges(text, corrected);
    }

    return GrammarCorrectionModel(
      id: const Uuid().v4(),
      originalText: text,
      correctedText: corrected,
      mode: mode,
      changes: changes,
      timestamp: DateTime.now(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  bool detectPeriod(String text) {
    return text.trim().endsWith('.');
  }

  String extractLastSentence(String text) {
    final sentences = text.split('.');
    if (sentences.length >= 2) {
      return sentences[sentences.length - 2].trim();
    }
    return text.trim();
  }

  String _applyCorrectionRules(String text, String mode, String platform) {
    String corrected = text.trim();
    final p = platform.toLowerCase();
    final isFormal = p == 'email' || p == 'linkedin';
    final isSocial = p == 'whatsapp' || p == 'instagram';

    // Capitalize first letter (Strict for formal, loose for social)
    if (corrected.isNotEmpty) {
      if (isFormal || (corrected[0] != corrected[0].toLowerCase())) {
         corrected = corrected[0].toUpperCase() + corrected.substring(1);
      }
    }

    // Common spelling/grammar corrections
    final corrections = {
      'teh': 'the',
      'recieve': 'receive',
      'occured': 'occurred',
      'seperate': 'separate',
      'definately': 'definitely',
      'ur': isFormal ? 'your' : 'ur', // Allow 'ur' in social? Maybe fix it anyway for "grammar" feature.
      'u': isFormal ? 'you' : 'u',
      'plz': isFormal ? 'please' : 'plz',
      'thx': 'thanks',
      'wat': 'what',
      'bcoz': 'because',
      'coz': 'because',
      'gud': 'good',
      'pls': 'please',
      'wud': 'would',
      'shud': 'should',
      'cud': 'could',
      'i': 'I', // Always capitalize I
      'im': "I'm",
      'dont': "don't",
    };

    for (final entry in corrections.entries) {
      // Logic same as before...
      final pattern = RegExp('\\b${entry.key}\\b', caseSensitive: false);
      corrected = corrected.replaceAllMapped(pattern, (match) {
        final matched = match.group(0)!;
        // If social and keeping slangs, maybe skip? But this is "Grammar Correction", so we should fix "teh".
        // But maybe leave "ur" in WhatsApp if "conservative"?
        // For now, let's fix strictly if mode is aggressive or platform is formal.
        if (entry.key == 'ur' || entry.key == 'u' || entry.key == 'plz') {
             if (isSocial && mode != 'aggressive') return matched;
        }

        if (matched == matched.toUpperCase()) {
          return entry.value.toUpperCase();
        } else if (matched[0] == matched[0].toUpperCase()) {
          return entry.value[0].toUpperCase() + entry.value.substring(1);
        }
        return entry.value;
      });
    }

    // Mode/Platform-specific corrections
    if (mode == 'aggressive' || isFormal) {
      // Add punctuation if missing
      if (!corrected.endsWith('.') && !corrected.endsWith('!') && !corrected.endsWith('?')) {
        corrected += '.';
      }
      
      // Expand contractions for formal
      if (isFormal) {
        corrected = corrected
            .replaceAll("won't", 'will not')
            .replaceAll("can't", 'cannot')
            .replaceAll("don't", 'do not')
            .replaceAll("didn't", 'did not')
            .replaceAll("I'm", 'I am')
            .replaceAll("you're", 'you are');
      }
    } else if (mode == 'balanced') {
      // Add punctuation if missing, unless social
      if (!isSocial && !corrected.endsWith('.') && !corrected.endsWith('!') && !corrected.endsWith('?')) {
        corrected += '.';
      }
    }

    return corrected;
  }

  List<TextChange> _identifyChanges(String original, String corrected) {
    final changes = <TextChange>[];

    if (original != corrected) {
      // Simple change detection - you could make this more sophisticated
      if (original.toLowerCase() != corrected.toLowerCase()) {
        changes.add(TextChange(
          type: 'spelling',
          original: original,
          corrected: corrected,
        ));
      }

      if (original[0] != corrected[0]) {
        changes.add(TextChange(
          type: 'capitalization',
          original: original[0],
          corrected: corrected[0],
        ));
      }

      if (original.length != corrected.length && corrected.endsWith('.')) {
        changes.add(TextChange(
          type: 'punctuation',
          original: 'missing',
          corrected: '.',
        ));
      }
    }

    return changes;
  }

  Future<GrammarCorrectionModel> mockGroqAPI(String sentence) async {
    return correctSentence(sentence, 'balanced');
  }
}
