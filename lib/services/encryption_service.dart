import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cryptography/cryptography.dart';

/// Provides end-to-end encryption (client-side) using AES-GCM with a key
/// derived from a user passphrase (PBKDF2-HMAC-SHA256).
///
/// Notes:
/// - The encryption key is kept only in memory; a random salt is persisted to
///   derive the key on subsequent app runs after the passphrase is re-entered.
/// - This is a local E2E demonstration. Without a connected backend, data never
///   leaves the device. When a backend is added later, encrypted payloads can
///   be sent as-is for true E2E.
class EncryptionService {
  static const String _saltKey = 'e2e_salt';
  final AesGcm _aes = AesGcm.with256bits();
  SecretKey? _key;
  List<int>? _salt;
  bool _enabled = false;

  bool get enabled => _enabled;
  bool get isReady => _enabled && _key != null;

  /// Enable or disable encryption globally (doesn't clear keys by itself).
  void setEnabled(bool value) {
    _enabled = value;
    debugPrint('[EncryptionService] Enabled: $_enabled');
  }

  /// Sets the passphrase and derives the key using PBKDF2. If no salt exists,
  /// generates and stores a new cryptographic salt.
  Future<void> setPassphrase(String passphrase) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _salt ??= prefs.getString(_saltKey) != null
          ? base64Decode(prefs.getString(_saltKey)!)
          : _generateSalt();

      // Persist salt if newly generated
      if (prefs.getString(_saltKey) == null) {
        await prefs.setString(_saltKey, base64Encode(_salt!));
      }

      final pbkdf2 = Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: 150000,
        bits: 256,
      );

      _key = await pbkdf2.deriveKey(
        secretKey: SecretKey(utf8.encode(passphrase)),
        nonce: _salt!,
      );

      debugPrint('[EncryptionService] Passphrase set and key derived');
    } catch (e) {
      debugPrint('[EncryptionService] Failed to set passphrase: $e');
      rethrow;
    }
  }

  /// Clears the in-memory key. Salt remains so the user can re-derive with the
  /// same passphrase.
  void clearKey() {
    _key = null;
    debugPrint('[EncryptionService] Key cleared from memory');
  }

  /// Encrypts a UTF-8 string and returns compact string: enc1:<b64 nonce>:<b64 data>
  Future<String> encrypt(String plaintext) async {
    if (!isReady) {
      throw StateError('Encryption not ready. Set passphrase and enable E2E.');
    }
    try {
      final secretBox = await _aes.encrypt(
        utf8.encode(plaintext),
        secretKey: _key!,
        nonce: _randomBytes(12),
      );
      final nonceB64 = base64Encode(secretBox.nonce);
      final dataB64 = base64Encode(secretBox.cipherText + secretBox.mac.bytes);
      return 'enc1:$nonceB64:$dataB64';
    } catch (e) {
      debugPrint('[EncryptionService] Encryption failed: $e');
      rethrow;
    }
  }

  /// Decrypts data produced by [encrypt].
  Future<String> decrypt(String data) async {
    if (!isReady) {
      throw StateError('Encryption not ready. Set passphrase and enable E2E.');
    }
    try {
      if (!data.startsWith('enc1:')) throw ArgumentError('Unsupported cipher format');
      final parts = data.split(':');
      if (parts.length != 3) throw ArgumentError('Malformed cipher payload');
      final nonce = base64Decode(parts[1]);
      final combined = base64Decode(parts[2]);
      final mac = Mac(combined.sublist(combined.length - 16));
      final cipherText = combined.sublist(0, combined.length - 16);
      final box = SecretBox(cipherText, nonce: nonce, mac: mac);
      final clear = await _aes.decrypt(box, secretKey: _key!);
      return utf8.decode(clear);
    } catch (e) {
      debugPrint('[EncryptionService] Decryption failed: $e');
      rethrow;
    }
  }

  List<int> _generateSalt() {
    final rnd = Random.secure();
    return List<int>.generate(16, (_) => rnd.nextInt(256));
  }

  List<int> _randomBytes(int length) {
    final rnd = Random.secure();
    return List<int>.generate(length, (_) => rnd.nextInt(256));
  }
}
