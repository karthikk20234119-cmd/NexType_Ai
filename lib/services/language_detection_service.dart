import 'package:flutter/foundation.dart';

class LanguageDetectionService {
  String detectLanguage(String text) {
    debugPrint('[LanguageDetectionService] Detecting language for: $text');
    
    // Check for Tamil characters
    final tamilPattern = RegExp(r'[\u0B80-\u0BFF]');
    final hasTamil = tamilPattern.hasMatch(text);

    // Check for common English words
    final englishWords = ['the', 'is', 'and', 'to', 'a', 'of', 'for', 'in', 'on', 'at'];
    final hasEnglish = englishWords.any((word) => text.toLowerCase().contains(word));

    if (hasTamil && hasEnglish) {
      return 'ta-en'; // Code-switching
    } else if (hasTamil) {
      return 'ta'; // Tamil
    } else if (hasEnglish) {
      return 'en'; // English
    }

    return 'unknown';
  }

  bool isCodeSwitching(String text) {
    return detectLanguage(text) == 'ta-en';
  }

  String getLanguageName(String code) {
    const languageNames = {
      'en': 'English',
      'ta': 'Tamil',
      'ta-en': 'Tamil-English',
      'hi': 'Hindi',
      'es': 'Spanish',
      'fr': 'French',
      'de': 'German',
      'ja': 'Japanese',
      'ko': 'Korean',
      'zh': 'Chinese',
      'ar': 'Arabic',
      'unknown': 'Unknown',
    };

    return languageNames[code] ?? 'Unknown';
  }

  String getLanguageIcon(String code) {
    const languageIcons = {
      'en': '🇬🇧',
      'ta': '🇮🇳',
      'ta-en': '🌐',
      'hi': '🇮🇳',
      'es': '🇪🇸',
      'fr': '🇫🇷',
      'de': '🇩🇪',
      'ja': '🇯🇵',
      'ko': '🇰🇷',
      'zh': '🇨🇳',
      'ar': '🇸🇦',
      'unknown': '🌍',
    };

    return languageIcons[code] ?? '🌍';
  }

  List<String> getSupportedLanguages() {
    return [
      'en',
      'ta',
      'ta-en',
      'hi',
      'es',
      'fr',
      'de',
      'ja',
      'ko',
      'zh',
      'ar',
    ];
  }

  Future<String> mockLanguageAPI(String text) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 100));
    return detectLanguage(text);
  }

  String extractTamilWords(String text) {
    final tamilPattern = RegExp(r'[\u0B80-\u0BFF]+');
    final matches = tamilPattern.allMatches(text);
    return matches.map((m) => m.group(0)).join(' ');
  }

  String extractEnglishWords(String text) {
    final englishPattern = RegExp(r'[a-zA-Z]+');
    final matches = englishPattern.allMatches(text);
    return matches.map((m) => m.group(0)).join(' ');
  }
}
