import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nextype/models/user_model.dart';

class SettingsService {
  static const String _userKey = 'nextype_user';
  static const String _preferencesKey = 'nextype_preferences';

  Future<void> saveUser(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = json.encode(user.toJson());
      await prefs.setString(_userKey, userJson);
      debugPrint('[SettingsService] User saved successfully');
    } catch (e) {
      debugPrint('[SettingsService] Error saving user: $e');
      rethrow;
    }
  }

  Future<UserModel?> loadUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userKey);
      
      if (userJson != null) {
        final userData = json.decode(userJson) as Map<String, dynamic>;
        return UserModel.fromJson(userData);
      }
      return null;
    } catch (e) {
      debugPrint('[SettingsService] Error loading user: $e');
      return null;
    }
  }

  Future<void> savePreferences(UserPreferences preferences) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final prefsJson = json.encode(preferences.toJson());
      await prefs.setString(_preferencesKey, prefsJson);
      debugPrint('[SettingsService] Preferences saved successfully');
    } catch (e) {
      debugPrint('[SettingsService] Error saving preferences: $e');
      rethrow;
    }
  }

  Future<UserPreferences> loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final prefsJson = prefs.getString(_preferencesKey);
      
      if (prefsJson != null) {
        final prefsData = json.decode(prefsJson) as Map<String, dynamic>;
        return UserPreferences.fromJson(prefsData);
      }
      return UserPreferences();
    } catch (e) {
      debugPrint('[SettingsService] Error loading preferences: $e');
      return UserPreferences();
    }
  }

  Future<void> updatePreference(String key, dynamic value) async {
    try {
      final preferences = await loadPreferences();
      UserPreferences updated;

      switch (key) {
        case 'theme':
          updated = preferences.copyWith(theme: value as String);
          break;
        case 'language':
          updated = preferences.copyWith(language: value as String);
          break;
        case 'correctionMode':
          updated = preferences.copyWith(correctionMode: value as String);
          break;
        case 'autoStopDuration':
          updated = preferences.copyWith(autoStopDuration: value as int);
          break;
        case 'privacyMode':
          updated = preferences.copyWith(privacyMode: value as bool);
          break;
        case 'onboardingCompleted':
          updated = preferences.copyWith(onboardingCompleted: value as bool);
          break;
        case 'e2eEnabled':
          updated = preferences.copyWith(e2eEnabled: value as bool);
          break;
        default:
          debugPrint('[SettingsService] Unknown preference key: $key');
          return;
      }

      await savePreferences(updated);
      debugPrint('[SettingsService] Updated preference: $key = $value');
    } catch (e) {
      debugPrint('[SettingsService] Error updating preference: $e');
      rethrow;
    }
  }

  Future<void> clearAllSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userKey);
      await prefs.remove(_preferencesKey);
      // Also clear encryption-related local artifacts if present
      await prefs.remove('e2e_salt');
      debugPrint('[SettingsService] Cleared all settings');
    } catch (e) {
      debugPrint('[SettingsService] Error clearing settings: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> exportSettings() async {
    try {
      final user = await loadUser();
      final preferences = await loadPreferences();

      return {
        'user': user?.toJson(),
        'preferences': preferences.toJson(),
        'exported_at': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      debugPrint('[SettingsService] Error exporting settings: $e');
      rethrow;
    }
  }

  Future<void> importSettings(Map<String, dynamic> data) async {
    try {
      if (data['user'] != null) {
        final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
        await saveUser(user);
      }

      if (data['preferences'] != null) {
        final preferences = UserPreferences.fromJson(data['preferences'] as Map<String, dynamic>);
        await savePreferences(preferences);
      }

      debugPrint('[SettingsService] Settings imported successfully');
    } catch (e) {
      debugPrint('[SettingsService] Error importing settings: $e');
      rethrow;
    }
  }
}
