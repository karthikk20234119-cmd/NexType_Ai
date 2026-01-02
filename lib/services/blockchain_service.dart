import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:nextype/models/blockchain_audit_model.dart';

class BlockchainService {
  final List<BlockchainAuditModel> _auditTrail = [];
  String? _userDID;
  bool _encryptionEnabled = false;
  dynamic _encryptionService; // Lazy type to avoid import cycles

  String createDID() {
    if (_userDID != null) return _userDID!;
    
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomId = const Uuid().v4();
    final didString = 'did:nextype:$randomId:$timestamp';
    
    // Create hash for DID
    final bytes = utf8.encode(didString);
    final digest = sha256.convert(bytes);
    
    _userDID = 'did:nextype:${digest.toString().substring(0, 32)}';
    debugPrint('[BlockchainService] Created DID: $_userDID');
    
    logAction('create_did', {'did': _userDID});
    return _userDID!;
  }

  String? getUserDID() => _userDID;

  void setEncryptionEnabled(bool enabled) {
    _encryptionEnabled = enabled;
    debugPrint('[BlockchainService] E2E enabled: $enabled');
  }

  void setEncryptionService(dynamic service) {
    _encryptionService = service;
    debugPrint('[BlockchainService] Encryption service attached');
  }

  BlockchainAuditModel logAction(String action, Map<String, dynamic> metadata) {
    debugPrint('[BlockchainService] Logging action: $action');
    
    final audit = BlockchainAuditModel(
      id: const Uuid().v4(),
      action: action,
      metadata: metadata,
      privacyLevel: _determinePrivacyLevel(action),
      encrypted: _shouldEncrypt(action),
      timestamp: DateTime.now(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    _auditTrail.add(audit);
    return audit;
  }

  List<BlockchainAuditModel> getAuditTrail({int? limit}) {
    if (limit != null && limit < _auditTrail.length) {
      return _auditTrail.reversed.take(limit).toList();
    }
    return _auditTrail.reversed.toList();
  }

  bool verifyPrivacy(String actionId) {
    final action = _auditTrail.firstWhere(
      (a) => a.id == actionId,
      orElse: () => throw Exception('Action not found'),
    );
    
    return action.encrypted && action.privacyLevel == 'high';
  }

  String _determinePrivacyLevel(String action) {
    const highPrivacyActions = [
      'voice_recording',
      'text_correction',
      'grammar_correction',
      'api_key_storage',
      'personal_data',
    ];

    const mediumPrivacyActions = [
      'smart_reply',
      'text_enhancement',
      'message_analysis',
    ];

    for (final highAction in highPrivacyActions) {
      if (action.contains(highAction)) return 'high';
    }

    for (final mediumAction in mediumPrivacyActions) {
      if (action.contains(mediumAction)) return 'medium';
    }

    return 'low';
  }

  bool _shouldEncrypt(String action) {
    return _encryptionEnabled && _determinePrivacyLevel(action) == 'high';
  }

  Future<String> encryptData(String data) async {
    try {
      if (_encryptionEnabled && _encryptionService != null && _encryptionService.isReady) {
        return await _encryptionService.encrypt(data);
      }
      // Fallback lightweight obfuscation when E2E disabled/not ready
      await Future.delayed(const Duration(milliseconds: 50));
      final bytes = utf8.encode(data);
      final digest = sha256.convert(bytes);
      return 'hash:${digest.toString()}';
    } catch (e) {
      debugPrint('[BlockchainService] encryptData failed: $e');
      rethrow;
    }
  }

  Future<String> decryptData(String encryptedData) async {
    try {
      if (encryptedData.startsWith('enc1:')) {
        if (_encryptionEnabled && _encryptionService != null && _encryptionService.isReady) {
          return await _encryptionService.decrypt(encryptedData);
        } else {
          throw StateError('E2E data present but encryption not ready');
        }
      }
      // Fallback: hashed content isn't reversible
      return encryptedData;
    } catch (e) {
      debugPrint('[BlockchainService] decryptData failed: $e');
      rethrow;
    }
  }

  Map<String, dynamic> getPrivacyStats() {
    final highPrivacy = _auditTrail.where((a) => a.privacyLevel == 'high').length;
    final mediumPrivacy = _auditTrail.where((a) => a.privacyLevel == 'medium').length;
    final lowPrivacy = _auditTrail.where((a) => a.privacyLevel == 'low').length;
    final encrypted = _auditTrail.where((a) => a.encrypted).length;

    return {
      'total_actions': _auditTrail.length,
      'high_privacy': highPrivacy,
      'medium_privacy': mediumPrivacy,
      'low_privacy': lowPrivacy,
      'encrypted_actions': encrypted,
      'user_did': _userDID,
    };
  }

  void clearAuditTrail() {
    _auditTrail.clear();
    debugPrint('[BlockchainService] Audit trail cleared');
  }
}
