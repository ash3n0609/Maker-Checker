enum MessageRole { user, maker, checker }

class ChatMessage {
  final String content;
  final MessageRole role;
  final DateTime timestamp;
  final String? modelName;

  ChatMessage({
    required this.content,
    required this.role,
    this.modelName,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'content': content,
    'role': role.index,
    'timestamp': timestamp.toIso8601String(),
    'modelName': modelName,
  };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    content: json['content'] as String,
    role: MessageRole.values[json['role'] as int],
    timestamp: DateTime.parse(json['timestamp'] as String),
    modelName: json['modelName'] as String?,
  );
}
