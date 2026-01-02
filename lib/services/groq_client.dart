import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:nextype/services/api_key_service.dart';

// Environment-provided configuration. Do NOT hardcode values.
const _groqEnvKey = String.fromEnvironment('GROQ_API_KEY');
const _groqEnvEndpoint = String.fromEnvironment('GROQ_API_ENDPOINT');

/// Lightweight Groq client (OpenAI-compatible) used across the app.
/// Default endpoint follows Groq's OpenAI-compatible route if none is provided.
class GroqClient {
  final http.Client _client;
  final APIKeyService _keyService = APIKeyService();

  GroqClient({http.Client? client}) : _client = client ?? http.Client();

  /// Returns true if an API key is available via env (fast check). Secure storage
  /// keys are resolved at call time; lack of env key doesn't mean unusable.
  static bool get hasEnvConfig => _groqEnvKey.isNotEmpty;

  Future<String?> _getApiKey() async {
    if (_groqEnvKey.isNotEmpty) return _groqEnvKey;
    final stored = await _keyService.getAPIKey('groq');
    return stored;
  }

  Uri _resolveEndpoint() {
    // If a custom endpoint is supplied, use it directly. Otherwise use Groq default.
    final base = _groqEnvEndpoint.isNotEmpty
        ? _groqEnvEndpoint
        : 'https://api.groq.com/openai/v1/chat/completions';
    return Uri.parse(base);
  }

  /// Generic chat completion request. Returns the first message content string.
  Future<String> chat({
    required List<Map<String, dynamic>> messages,
    String model = 'llama-3.3-70b-versatile',
    Map<String, dynamic>? extra,
  }) async {
    final apiKey = await _getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw StateError('Groq not configured');
    }

    final uri = _resolveEndpoint();
    final payload = {
      'model': model,
      'messages': messages,
      // Groq is OpenAI-compatible; it will ignore unknown extras safely
      ...?extra,
    };

    final res = await _client.post(
      uri,
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(payload),
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      debugPrint('[Groq] Error ${res.statusCode}');
      throw Exception('Groq error ${res.statusCode}');
    }

    final decoded = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final choices = decoded['choices'] as List<dynamic>?;
    final content = choices?.first?['message']?['content'] as String?;
    return content?.trim() ?? '';
  }

  /// JSON-mode helper. Groq may not enforce JSON with response_format, so we
  /// instruct the model and then parse defensively.
  Future<Map<String, dynamic>> chatJson({
    required List<Map<String, dynamic>> messages,
    String model = 'llama-3.3-70b-versatile',
  }) async {
    final content = await chat(
      messages: messages,
      model: model,
      extra: {
        'temperature': 0.2,
        'response_format': {'type': 'json_object'},
      },
    );

    try {
      return jsonDecode(content) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('[Groq] Malformed JSON response: $e');
      return {'error': 'malformed_json', 'raw': content};
    }
  }

  /// Lightweight health check: asks the model to respond with exactly "OK".
  /// Returns true on success, false otherwise.
  Future<bool> ping() async {
    try {
      final res = await chat(
        messages: [
          {
            'role': 'system',
            'content': 'Respond only with OK.'
          },
          {
            'role': 'user',
            'content': 'ping'
          }
        ],
        model: 'llama-3.3-70b-versatile',
        extra: {'temperature': 0},
      );
      return res.trim().toUpperCase() == 'OK';
    } catch (e) {
      debugPrint('[Groq] ping failed: $e');
      return false;
    }
  }
}
