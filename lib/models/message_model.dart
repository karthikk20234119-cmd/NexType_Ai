class MessageModel {
  final String id;
  final String content;
  final String sender;
  final String appContext;
  final List<String> conversationHistory;
  final DateTime timestamp;
  final DateTime createdAt;
  final DateTime updatedAt;

  MessageModel({
    required this.id,
    required this.content,
    required this.sender,
    required this.appContext,
    required this.conversationHistory,
    required this.timestamp,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'sender': sender,
        'appContext': appContext,
        'conversationHistory': conversationHistory,
        'timestamp': timestamp.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
        id: json['id'] as String,
        content: json['content'] as String,
        sender: json['sender'] as String,
        appContext: json['appContext'] as String,
        conversationHistory: (json['conversationHistory'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
        timestamp: DateTime.parse(json['timestamp'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  MessageModel copyWith({
    String? id,
    String? content,
    String? sender,
    String? appContext,
    List<String>? conversationHistory,
    DateTime? timestamp,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      MessageModel(
        id: id ?? this.id,
        content: content ?? this.content,
        sender: sender ?? this.sender,
        appContext: appContext ?? this.appContext,
        conversationHistory: conversationHistory ?? this.conversationHistory,
        timestamp: timestamp ?? this.timestamp,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
