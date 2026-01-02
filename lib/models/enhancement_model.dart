class EnhancementModel {
  final String id;
  final String originalText;
  final String enhancedText;
  final String type;
  final DateTime timestamp;
  final DateTime createdAt;
  final DateTime updatedAt;

  EnhancementModel({
    required this.id,
    required this.originalText,
    required this.enhancedText,
    required this.type,
    required this.timestamp,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'originalText': originalText,
        'enhancedText': enhancedText,
        'type': type,
        'timestamp': timestamp.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory EnhancementModel.fromJson(Map<String, dynamic> json) => EnhancementModel(
        id: json['id'] as String,
        originalText: json['originalText'] as String,
        enhancedText: json['enhancedText'] as String,
        type: json['type'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  EnhancementModel copyWith({
    String? id,
    String? originalText,
    String? enhancedText,
    String? type,
    DateTime? timestamp,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      EnhancementModel(
        id: id ?? this.id,
        originalText: originalText ?? this.originalText,
        enhancedText: enhancedText ?? this.enhancedText,
        type: type ?? this.type,
        timestamp: timestamp ?? this.timestamp,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
