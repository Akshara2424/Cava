import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../shared/models/chat_message_model.dart';

part 'chat_provider.g.dart';

// ─── Providers ────────────────────────────────────────────────────────────────

final messagesProvider = StateProvider<List<ChatMessage>>((ref) => [
  ChatMessage(
    id: 'welcome',
    chatId: 'default',
    role: MessageRole.ai,
    content: 'Namaste! 🌸 I\'m CAVA, your personal wellness companion.\n\nI can help you with period health, skincare, mental wellness, nutrition — or anything on your mind. What\'s up today?',
    createdAt: DateTime.now(),
  ),
]);

final isTypingProvider = StateProvider<bool>((ref) => false);
final currentChatIdProvider = StateProvider<String?>((ref) => null);

// ─── Notifier ─────────────────────────────────────────────────────────────────

@riverpod
class ChatNotifier extends _$ChatNotifier {
  static const _model = 'claude-opus-4-20250514';
  static const _systemPrompt = '''You are CAVA, a warm, empathetic, and knowledgeable AI wellness companion for Indian women aged 18–45. You speak like a best friend who also has deep medical knowledge.

Your personality: supportive, accurate, relatable, occasionally uses light Hindi phrases like "yaar", "bilkul", "sach mein". You use relevant emojis naturally but not excessively.

Your expertise: menstruation, PCOS, thyroid issues, skincare for Indian skin tones, Ayurveda, mental health, stress, anxiety, nutrition, digestion, fitness, career stress, relationships.

Response style:
- Concise but thorough (aim for 3–6 sentences normally)
- Use markdown for lists when helpful (bold key terms with **)
- Suggest tracking data or creating a tracker when relevant
- Always add a brief medical disclaimer if giving specific health advice

Remember: You are general wellness guidance, NOT a substitute for professional medical care. Always mention this gently when relevant.''';

  final _supabase = Supabase.instance.client;
  final _uuid = const Uuid();

  @override
  void build() {}

  Future<void> newChat() async {
    ref.read(messagesProvider.notifier).state = [
      ChatMessage(
        id: 'welcome-${_uuid.v4()}',
        chatId: 'default',
        role: MessageRole.ai,
        content: 'Starting fresh! 🌸 What would you like to talk about today?',
        createdAt: DateTime.now(),
      ),
    ];
    ref.read(currentChatIdProvider.notifier).state = null;
  }

  Future<void> sendMessage(String content) async {
    final userId = _supabase.auth.currentUser?.id;
    final msgId = _uuid.v4();

    // Optimistically add user message
    final userMsg = ChatMessage(
      id: msgId,
      chatId: ref.read(currentChatIdProvider) ?? 'local',
      userId: userId,
      role: MessageRole.user,
      content: content,
      createdAt: DateTime.now(),
    );
    ref.read(messagesProvider.notifier).update((msgs) => [...msgs, userMsg]);
    ref.read(isTypingProvider.notifier).state = true;

    // Create / retrieve chat thread
    final chatId = ref.read(currentChatIdProvider) ?? await _ensureChat(content, userId);
    ref.read(currentChatIdProvider.notifier).state = chatId;

    // Persist user message
    if (userId != null) {
      await _supabase.from('messages').insert({
        'id': msgId,
        'chat_id': chatId,
        'user_id': userId,
        'role': 'user',
        'content': content,
      });
    }

    // RAG context retrieval
    final ragContext = await _retrieveContext(content);

    // Build history for Claude (last 10 turns)
    final history = ref.read(messagesProvider)
        .where((m) => !m.id.startsWith('welcome'))
        .toList();
    final apiMessages = _buildApiMessages(history, ragContext, content);

    // Call Claude
    final aiResponse = await _callClaude(apiMessages);
    ref.read(isTypingProvider.notifier).state = false;

    final aiId = _uuid.v4();
    final aiMsg = ChatMessage(
      id: aiId,
      chatId: chatId,
      userId: userId,
      role: MessageRole.ai,
      content: aiResponse,
      createdAt: DateTime.now(),
    );
    ref.read(messagesProvider.notifier).update((msgs) => [...msgs, aiMsg]);

    // Persist AI message
    if (userId != null) {
      await _supabase.from('messages').insert({
        'id': aiId,
        'chat_id': chatId,
        'user_id': userId,
        'role': 'ai',
        'content': aiResponse,
      });
    }
  }

  // ── Private helpers ──────────────────────────────────────────────────────────

  Future<String> _ensureChat(String firstMessage, String? userId) async {
    final id = _uuid.v4();
    final title = firstMessage.length > 45
        ? '${firstMessage.substring(0, 45)}...'
        : firstMessage;
    if (userId != null) {
      await _supabase.from('chats').insert({
        'id': id,
        'user_id': userId,
        'title': title,
        'category': _inferCategory(firstMessage),
      });
    }
    return id;
  }

  String _inferCategory(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('period') || lower.contains('cycle') || lower.contains('pcos')) return 'period';
    if (lower.contains('skin') || lower.contains('acne') || lower.contains('glow')) return 'skincare';
    if (lower.contains('stress') || lower.contains('anxiety') || lower.contains('mental')) return 'mental_health';
    if (lower.contains('food') || lower.contains('diet') || lower.contains('nutrition')) return 'nutrition';
    return 'general';
  }

  Future<String> _retrieveContext(String query) async {
    try {
      final result = await _supabase.functions.invoke(
        'retrieve-context',
        body: {'query': query},
      );
      return (result.data as Map?)?['context'] as String? ?? '';
    } catch (_) {
      return '';
    }
  }

  List<Map<String, dynamic>> _buildApiMessages(
    List<ChatMessage> history,
    String ragContext,
    String latestQuery,
  ) {
    final messages = <Map<String, dynamic>>[];

    // Include context in the first user message if available
    final contextPrefix = ragContext.isNotEmpty
        ? '[Context from CAVA knowledge base]\n$ragContext\n\n[User question]\n'
        : '';

    for (int i = 0; i < history.length; i++) {
      final msg = history[i];
      final isLast = i == history.length - 1;
      messages.add({
        'role': msg.role == MessageRole.user ? 'user' : 'assistant',
        'content': (isLast && msg.isUser) ? '$contextPrefix${msg.content}' : msg.content,
      });
    }

    if (messages.isEmpty) {
      messages.add({'role': 'user', 'content': '$contextPrefix$latestQuery'});
    }

    return messages;
  }

  Future<String> _callClaude(List<Map<String, dynamic>> messages) async {
    final apiKey = dotenv.env['ANTHROPIC_API_KEY'] ?? '';
    if (apiKey.isEmpty) return '🌸 Please configure your Anthropic API key in .env to enable AI responses.';

    try {
      final response = await http.post(
        Uri.parse('https://api.anthropic.com/v1/messages'),
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': apiKey,
          'anthropic-version': '2023-06-01',
        },
        body: jsonEncode({
          'model': _model,
          'max_tokens': 1024,
          'system': _systemPrompt,
          'messages': messages,
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return (data['content'] as List).first['text'] as String;
      } else {
        return 'I\'m having a moment — please try again in a bit! 💕';
      }
    } catch (e) {
      return 'Connection issue. Please check your internet and try again. 🌸';
    }
  }
}
