class GrammarCorrectionModel {
  final String id;
  final String originalText;
  final String correctedText;
  final String mode;
  final List<TextChange> changes;
  final DateTime timestamp;
  final DateTime createdAt;
  final DateTime updatedAt;

  GrammarCorrectionModel({
    required this.id,
    required this.originalText,
    required this.correctedText,
    required this.mode,
    required this.changes,
    required this.timestamp,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'originalText': originalText,
        'correctedText': correctedText,
        'mode': mode,
        'changes': changes.map((c) => c.toJson()).toList(),
        'timestamp': timestamp.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory GrammarCorrectionModel.fromJson(Map<String, dynamic> json) => GrammarCorrectionModel(
        id: json['id'] as String,
        originalText: json['originalText'] as String,
        correctedText: json['correctedText'] as String,
        mode: json['mode'] as String,
        changes: (json['changes'] as List<dynamic>?)
                ?.map((e) => TextChange.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        timestamp: DateTime.parse(json['timestamp'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  GrammarCorrectionModel copyWith({
    String? id,
    String? originalText,
    String? correctedText,
    String? mode,
    List<TextChange>? changes,
    DateTime? timestamp,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      GrammarCorrectionModel(
        id: id ?? this.id,
        originalText: originalText ?? this.originalText,
        correctedText: correctedText ?? this.correctedText,
        mode: mode ?? this.mode,
        changes: changes ?? this.changes,
        timestamp: timestamp ?? this.timestamp,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}

class TextChange {
  final String type;
  final String original;
  final String corrected;

  TextChange({
    required this.type,
    required this.original,
    required this.corrected,
  });

  Map<String, dynamic> toJson() => {
        'type': type,
        'original': original,
        'corrected': corrected,
      };

  factory TextChange.fromJson(Map<String, dynamic> json) => TextChange(
        type: json['type'] as String,
        original: json['original'] as String,
        corrected: json['corrected'] as String,
      );
}
