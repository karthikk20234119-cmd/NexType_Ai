class SmartReplyModel {
  final String id;
  final String messageId;
  final List<String> replies;
  final String appContext;
  final DateTime timestamp;
  final DateTime createdAt;
  final DateTime updatedAt;

  SmartReplyModel({
    required this.id,
    required this.messageId,
    required this.replies,
    required this.appContext,
    required this.timestamp,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'messageId': messageId,
        'replies': replies,
        'appContext': appContext,
        'timestamp': timestamp.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory SmartReplyModel.fromJson(Map<String, dynamic> json) => SmartReplyModel(
        id: json['id'] as String,
        messageId: json['messageId'] as String,
        replies: (json['replies'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
        appContext: json['appContext'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  SmartReplyModel copyWith({
    String? id,
    String? messageId,
    List<String>? replies,
    String? appContext,
    DateTime? timestamp,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      SmartReplyModel(
        id: id ?? this.id,
        messageId: messageId ?? this.messageId,
        replies: replies ?? this.replies,
        appContext: appContext ?? this.appContext,
        timestamp: timestamp ?? this.timestamp,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
