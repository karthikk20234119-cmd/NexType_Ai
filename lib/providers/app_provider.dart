import 'package:flutter/foundation.dart';
import 'package:nextype/models/user_model.dart';
import 'package:nextype/services/voice_recognition_service.dart';
import 'package:nextype/services/grammar_correction_service.dart';
import 'package:nextype/services/smart_reply_service.dart';
import 'package:nextype/services/enhancement_service.dart';
import 'package:nextype/services/blockchain_service.dart';
import 'package:nextype/services/language_detection_service.dart';
import 'package:nextype/services/api_key_service.dart';
import 'package:nextype/services/settings_service.dart';
import 'package:nextype/services/encryption_service.dart';

class AppProvider extends ChangeNotifier {
  // Services
  final VoiceRecognitionService voiceService = VoiceRecognitionService();
  final GrammarCorrectionService grammarService = GrammarCorrectionService();
  final SmartReplyService replyService = SmartReplyService();
  final EnhancementService enhancementService = EnhancementService();
  final BlockchainService blockchainService = BlockchainService();
  final LanguageDetectionService languageService = LanguageDetectionService();
  final APIKeyService apiKeyService = APIKeyService();
  final SettingsService settingsService = SettingsService();
  final EncryptionService encryptionService = EncryptionService();

  // User state
  UserModel? _currentUser;
  UserPreferences _preferences = UserPreferences();
  bool _isLoading = true;

  // Getters
  UserModel? get currentUser => _currentUser;
  UserPreferences get preferences => _preferences;
  bool get isLoading => _isLoading;

  AppProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      debugPrint('[AppProvider] Initializing app...');
      
      // Load user data
      _currentUser = await settingsService.loadUser();
      
      // Load preferences
      _preferences = await settingsService.loadPreferences();

      // Configure encryption based on preferences
      encryptionService.setEnabled(_preferences.e2eEnabled);
      blockchainService.setEncryptionService(encryptionService);
      blockchainService.setEncryptionEnabled(_preferences.e2eEnabled);
      
      // Create DID if user exists
      if (_currentUser != null) {
        blockchainService.createDID();
        blockchainService.logAction('app_start', {
          'user_id': _currentUser!.id,
          'timestamp': DateTime.now().toIso8601String(),
        });
      }
      
      debugPrint('[AppProvider] Initialization complete');
    } catch (e) {
      debugPrint('[AppProvider] Initialization error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateUser(UserModel user) async {
    _currentUser = user;
    await settingsService.saveUser(user);
    notifyListeners();
  }

  Future<void> updatePreferences(UserPreferences preferences) async {
    _preferences = preferences;
    await settingsService.savePreferences(preferences);
    // Reflect encryption preference changes
    encryptionService.setEnabled(preferences.e2eEnabled);
    blockchainService.setEncryptionEnabled(preferences.e2eEnabled);
    notifyListeners();
  }

  Future<void> updatePreference(String key, dynamic value) async {
    await settingsService.updatePreference(key, value);
    _preferences = await settingsService.loadPreferences();
    if (key == 'e2eEnabled') {
      encryptionService.setEnabled(value as bool);
      blockchainService.setEncryptionEnabled(value as bool);
    }
    notifyListeners();
  }

  Future<void> logout() async {
    await settingsService.clearAllSettings();
    await apiKeyService.clearAllAPIKeys();
    _currentUser = null;
    _preferences = UserPreferences();
    notifyListeners();
  }

  @override
  void dispose() {
    voiceService.dispose();
    super.dispose();
  }
}
