enum MessageRole { user, ai }

class ChatMessage {
  final String id;
  final String chatId;
  final String? userId;
  final MessageRole role;
  final String content;
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.chatId,
    this.userId,
    required this.role,
    required this.content,
    required this.createdAt,
  });

  bool get isUser => role == MessageRole.user;
  bool get isAi => role == MessageRole.ai;

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    id: json['id'] as String,
    chatId: json['chat_id'] as String,
    userId: json['user_id'] as String?,
    role: json['role'] == 'user' ? MessageRole.user : MessageRole.ai,
    content: json['content'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'chat_id': chatId,
    'user_id': userId,
    'role': role == MessageRole.user ? 'user' : 'ai',
    'content': content,
    'created_at': createdAt.toIso8601String(),
  };
}

class ChatThread {
  final String id;
  final String userId;
  final String title;
  final String category;
  final DateTime createdAt;

  const ChatThread({
    required this.id,
    required this.userId,
    required this.title,
    this.category = 'general',
    required this.createdAt,
  });

  factory ChatThread.fromJson(Map<String, dynamic> json) => ChatThread(
    id: json['id'] as String,
    userId: json['user_id'] as String,
    title: json['title'] as String,
    category: json['category'] as String? ?? 'general',
    createdAt: DateTime.parse(json['created_at'] as String),
  );
}
