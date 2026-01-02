class BlockchainAuditModel {
  final String id;
  final String action;
  final Map<String, dynamic> metadata;
  final String privacyLevel;
  final bool encrypted;
  final DateTime timestamp;
  final DateTime createdAt;
  final DateTime updatedAt;

  BlockchainAuditModel({
    required this.id,
    required this.action,
    required this.metadata,
    required this.privacyLevel,
    required this.encrypted,
    required this.timestamp,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'action': action,
        'metadata': metadata,
        'privacyLevel': privacyLevel,
        'encrypted': encrypted,
        'timestamp': timestamp.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory BlockchainAuditModel.fromJson(Map<String, dynamic> json) => BlockchainAuditModel(
        id: json['id'] as String,
        action: json['action'] as String,
        metadata: json['metadata'] as Map<String, dynamic>,
        privacyLevel: json['privacyLevel'] as String,
        encrypted: json['encrypted'] as bool,
        timestamp: DateTime.parse(json['timestamp'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  BlockchainAuditModel copyWith({
    String? id,
    String? action,
    Map<String, dynamic>? metadata,
    String? privacyLevel,
    bool? encrypted,
    DateTime? timestamp,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      BlockchainAuditModel(
        id: id ?? this.id,
        action: action ?? this.action,
        metadata: metadata ?? this.metadata,
        privacyLevel: privacyLevel ?? this.privacyLevel,
        encrypted: encrypted ?? this.encrypted,
        timestamp: timestamp ?? this.timestamp,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
