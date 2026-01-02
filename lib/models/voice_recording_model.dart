class VoiceRecordingModel {
  final String id;
  final int duration;
  final String? filePath;
  final String transcription;
  final String language;
  final double confidence;
  final DateTime timestamp;
  final DateTime createdAt;
  final DateTime updatedAt;

  VoiceRecordingModel({
    required this.id,
    required this.duration,
    this.filePath,
    required this.transcription,
    required this.language,
    required this.confidence,
    required this.timestamp,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'duration': duration,
        'filePath': filePath,
        'transcription': transcription,
        'language': language,
        'confidence': confidence,
        'timestamp': timestamp.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory VoiceRecordingModel.fromJson(Map<String, dynamic> json) => VoiceRecordingModel(
        id: json['id'] as String,
        duration: json['duration'] as int,
        filePath: json['filePath'] as String?,
        transcription: json['transcription'] as String,
        language: json['language'] as String,
        confidence: (json['confidence'] as num).toDouble(),
        timestamp: DateTime.parse(json['timestamp'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  VoiceRecordingModel copyWith({
    String? id,
    int? duration,
    String? filePath,
    String? transcription,
    String? language,
    double? confidence,
    DateTime? timestamp,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      VoiceRecordingModel(
        id: id ?? this.id,
        duration: duration ?? this.duration,
        filePath: filePath ?? this.filePath,
        transcription: transcription ?? this.transcription,
        language: language ?? this.language,
        confidence: confidence ?? this.confidence,
        timestamp: timestamp ?? this.timestamp,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
