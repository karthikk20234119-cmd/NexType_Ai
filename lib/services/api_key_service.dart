import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class APIKeyService {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  Future<void> storeAPIKey(String service, String key) async {
    try {
      await _secureStorage.write(key: 'api_key_$service', value: key);
      debugPrint('[APIKeyService] Stored API key for: $service');
    } catch (e) {
      debugPrint('[APIKeyService] Error storing API key: $e');
      rethrow;
    }
  }

  Future<String?> getAPIKey(String service) async {
    try {
      final key = await _secureStorage.read(key: 'api_key_$service');
      return key;
    } catch (e) {
      debugPrint('[APIKeyService] Error retrieving API key: $e');
      return null;
    }
  }

  Future<bool> validateAPIKey(String service, String key) async {
    // Mock validation - in reality would call actual API
    await Future.delayed(const Duration(milliseconds: 500));

    if (key.isEmpty || key.length < 10) {
      return false;
    }

    // Mock validation rules
    if (service == 'deepgram' && key.startsWith('dg_')) {
      return true;
    } else if (service == 'groq' && key.startsWith('gsk_')) {
      return true;
    } else if (service == 'mistral' && key.length > 20) {
      return true;
    }

    // For demo purposes, accept any key with length > 10
    return key.length > 10;
  }

  Future<void> deleteAPIKey(String service) async {
    try {
      await _secureStorage.delete(key: 'api_key_$service');
      debugPrint('[APIKeyService] Deleted API key for: $service');
    } catch (e) {
      debugPrint('[APIKeyService] Error deleting API key: $e');
      rethrow;
    }
  }

  Future<Map<String, bool>> getAllAPIKeyStatus() async {
    final services = ['deepgram', 'groq', 'mistral'];
    final status = <String, bool>{};

    for (final service in services) {
      final key = await getAPIKey(service);
      status[service] = key != null && key.isNotEmpty;
    }

    return status;
  }

  Future<void> clearAllAPIKeys() async {
    try {
      await _secureStorage.deleteAll();
      debugPrint('[APIKeyService] Cleared all API keys');
    } catch (e) {
      debugPrint('[APIKeyService] Error clearing API keys: $e');
      rethrow;
    }
  }

  String getMaskedKey(String key) {
    if (key.length <= 8) return '••••••••';
    return '${key.substring(0, 4)}••••${key.substring(key.length - 4)}';
  }

  String getAPIKeyName(String service) {
    const names = {
      'deepgram': 'Deepgram Nova-3',
      'groq': 'Groq (Llama 3.3)',
      'mistral': 'Mistral AI',
    };
    return names[service] ?? service;
  }

  String getAPIKeyDescription(String service) {
    const descriptions = {
      'deepgram': 'Voice-to-text transcription (200 free credits = 45,000 minutes)',
      'groq': 'AI text enhancement (14,400 free requests/day)',
      'mistral': 'Backup AI service (1B tokens/month free)',
    };
    return descriptions[service] ?? '';
  }
}
