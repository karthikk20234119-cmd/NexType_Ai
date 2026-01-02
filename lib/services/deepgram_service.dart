import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:nextype/services/api_key_service.dart';

// Environment-provided configuration. Do NOT hardcode values.
const _dgEnvKey = String.fromEnvironment('DEEPGRAM_API_KEY');
const _dgEnvEndpoint = String.fromEnvironment('DEEPGRAM_API_ENDPOINT');

/// Minimal Deepgram client for prerecorded audio transcription.
/// For streaming/microphone usage, a websocket flow is recommended (not included here).
class DeepgramService {
  final http.Client _client;
  final APIKeyService _keyService = APIKeyService();

  DeepgramService({http.Client? client}) : _client = client ?? http.Client();

  static bool get hasEnvConfig => _dgEnvKey.isNotEmpty;

  Future<String?> _getApiKey() async {
    if (_dgEnvKey.isNotEmpty) return _dgEnvKey;
    final stored = await _keyService.getAPIKey('deepgram');
    return stored;
  }

  Uri _resolveEndpoint({String? language}) {
    // If custom endpoint provided, use as-is; otherwise default to Nova 2 general.
    final base = _dgEnvEndpoint.isNotEmpty
        ? _dgEnvEndpoint
        : 'https://api.deepgram.com/v1/listen?smart_format=true&model=nova-2&detect_language=true&punctuate=true';
    final uri = Uri.parse(base);
    if (language == null || language.isEmpty) return uri;
    final qp = Map<String, String>.from(uri.queryParameters);
    qp['language'] = language;
    return uri.replace(queryParameters: qp);
  }

  /// Transcribe WAV/WEBM/MP3 bytes using Deepgram's prerecorded REST API.
  /// Returns the transcript text or throws on failure.
  Future<String> transcribeBytes(Uint8List audioBytes, {String contentType = 'audio/wav', String? language}) async {
    final apiKey = await _getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw StateError('Deepgram not configured');
    }

    final uri = _resolveEndpoint(language: language);
    final res = await _client.post(
      uri,
      headers: {
        'Authorization': 'Token $apiKey',
        'Content-Type': contentType,
      },
      body: audioBytes,
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      debugPrint('[Deepgram] Error ${res.statusCode}');
      throw Exception('Deepgram error ${res.statusCode}');
    }

    final decoded = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    // Navigate common Deepgram response shapes
    final results = decoded['results'] as Map<String, dynamic>?;
    final channels = results?['channels'] as List<dynamic>?;
    final firstAlt = channels?.first?['alternatives']?.first;
    final transcript = (firstAlt is Map && firstAlt['transcript'] is String) ? firstAlt['transcript'] as String : '';
    return transcript;
  }

  /// Lightweight auth check against Deepgram API.
  /// On web, management endpoints are often blocked by CORS, so we POST a very
  /// small silent WAV to the /listen endpoint and treat 2xx as success.
  Future<bool> checkAuth() async {
    final apiKey = await _getApiKey();
    if (apiKey == null || apiKey.isEmpty) return false;

    try {
      final uri = _resolveEndpoint();
      final wav = _buildSilentWav(milliseconds: 150, sampleRate: 16000);
      final res = await _client.post(
        uri,
        headers: {
          'Authorization': 'Token $apiKey',
          'Content-Type': 'audio/wav',
        },
        body: wav,
      );
      if (res.statusCode >= 200 && res.statusCode < 300) return true;
      debugPrint('[Deepgram] auth check via /listen ${res.statusCode}: ${res.body}');
      return false;
    } catch (e) {
      debugPrint('[Deepgram] auth check failed (listen POST): $e');
      return false;
    }
  }

  /// Builds a minimal mono 16-bit PCM WAV with silence.
  Uint8List _buildSilentWav({int milliseconds = 150, int sampleRate = 16000}) {
    final samples = (milliseconds * sampleRate / 1000).round();
    final byteRate = sampleRate * 2; // mono 16-bit => 2 bytes/sample
    final blockAlign = 2; // channels(1) * bytesPerSample(2)
    final dataSize = samples * 2; // 2 bytes per sample
    final chunkSize = 36 + dataSize;

    final buffer = BytesBuilder();
    void writeString(String s) => buffer.add(utf8.encode(s));
    void writeUint32LE(int v) => buffer.add([v & 0xFF, (v >> 8) & 0xFF, (v >> 16) & 0xFF, (v >> 24) & 0xFF]);
    void writeUint16LE(int v) => buffer.add([v & 0xFF, (v >> 8) & 0xFF]);

    // RIFF header
    writeString('RIFF');
    writeUint32LE(chunkSize);
    writeString('WAVE');

    // fmt chunk
    writeString('fmt ');
    writeUint32LE(16); // PCM chunk size
    writeUint16LE(1); // audio format 1 = PCM
    writeUint16LE(1); // channels = 1 (mono)
    writeUint32LE(sampleRate);
    writeUint32LE(byteRate);
    writeUint16LE(blockAlign);
    writeUint16LE(16); // bits per sample

    // data chunk
    writeString('data');
    writeUint32LE(dataSize);
    buffer.add(Uint8List(dataSize)); // silence

    return buffer.toBytes();
  }
}
