import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme.dart';
import '../providers/chat_provider.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _focusNode = FocusNode();

  static const _suggestions = [
    '🌸 Period tips',
    '✨ Skincare routine',
    '😴 Better sleep',
    '🧠 Stress relief',
    '💧 Hydration goal',
    '🥗 Nutrition advice',
  ];

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send() {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty) return;
    _inputCtrl.clear();
    ref.read(chatNotifierProvider.notifier).sendMessage(text);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(messagesProvider);
    final isTyping = ref.watch(isTypingProvider);

    ref.listen(messagesProvider, (_, __) => _scrollToBottom());

    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              itemCount: messages.length + (isTyping ? 1 : 0),
              itemBuilder: (context, i) {
                if (i == messages.length) {
                  return _TypingBubble().animate().fadeIn().slideY(begin: 0.2);
                }
                return _MessageBubble(message: messages[i])
                    .animate()
                    .fadeIn(duration: 250.ms)
                    .scale(begin: const Offset(0.95, 0.95), curve: Curves.easeOut);
              },
            ),
          ),
          _buildSuggestions(),
          _buildInput(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() => AppBar(
    backgroundColor: AppColors.black2,
    surfaceTintColor: Colors.transparent,
    titleSpacing: 12,
    title: Row(
      children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            gradient: AppColors.gradient,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: AppColors.hotPink.withOpacity(0.5), blurRadius: 12)],
          ),
          child: const Center(child: Text('C', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18))),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('CAVA', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
            Row(
              children: [
                Container(
                  width: 6, height: 6,
                  decoration: const BoxDecoration(color: AppColors.hotPink, shape: BoxShape.circle),
                ),
                const SizedBox(width: 5),
                const Text('Online · AI Sakhi', style: TextStyle(color: AppColors.hotPink, fontSize: 11)),
              ],
            ),
          ],
        ),
      ],
    ),
    actions: [
      Padding(
        padding: const EdgeInsets.only(right: 12),
        child: GestureDetector(
          onTap: () => ref.read(chatNotifierProvider.notifier).newChat(),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.hotPink.withOpacity(0.5)),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('+ New', style: TextStyle(color: AppColors.hotPink, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    ],
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(height: 1, color: AppColors.hotPink.withOpacity(0.15)),
    ),
  );

  Widget _buildSuggestions() => SizedBox(
    height: 42,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _suggestions.length,
      separatorBuilder: (_, __) => const SizedBox(width: 8),
      itemBuilder: (_, i) => GestureDetector(
        onTap: () {
          _inputCtrl.text = _suggestions[i].substring(2).trim();
          _send();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.black,
            border: Border.all(color: AppColors.hotPink.withOpacity(0.4)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(_suggestions[i], style: const TextStyle(color: AppColors.lightPink, fontSize: 12, fontWeight: FontWeight.w500)),
        ),
      ),
    ),
  );

  Widget _buildInput() => Container(
    padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
    decoration: BoxDecoration(
      color: AppColors.black2,
      border: Border(top: BorderSide(color: AppColors.hotPink.withOpacity(0.2))),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: TextField(
            controller: _inputCtrl,
            focusNode: _focusNode,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            maxLines: 4,
            minLines: 1,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _send(),
            decoration: InputDecoration(
              hintText: 'Ask CAVA anything...',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14),
              filled: true,
              fillColor: AppColors.black,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide(color: AppColors.hotPink.withOpacity(0.4)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide(color: AppColors.hotPink.withOpacity(0.4)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: const BorderSide(color: AppColors.hotPink),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: _send,
          child: Container(
            width: 46, height: 46,
            decoration: const BoxDecoration(gradient: AppColors.gradient, shape: BoxShape.circle),
            child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
          ),
        ),
      ],
    ),
  );
}

class _MessageBubble extends StatelessWidget {
  final dynamic message;
  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 4),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: isUser ? AppColors.gradient : null,
              color: isUser ? null : AppColors.black2,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: Radius.circular(isUser ? 20 : 4),
                bottomRight: Radius.circular(isUser ? 4 : 20),
              ),
              border: isUser ? null : Border.all(color: AppColors.hotPink.withOpacity(0.3)),
            ),
            child: Text(
              message.content,
              style: TextStyle(
                color: isUser ? Colors.white : AppColors.gray,
                fontSize: 14,
                height: 1.6,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(left: isUser ? 0 : 4, right: isUser ? 4 : 0, bottom: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(message.createdAt),
                  style: const TextStyle(color: AppColors.muted, fontSize: 10),
                ),
                if (!isUser) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.hotPink.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.hotPink.withOpacity(0.3)),
                    ),
                    child: const Text('📚 Sources: Women\'s Health DB', style: TextStyle(color: AppColors.lightPink, fontSize: 9)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}

class _TypingBubble extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.black2,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20), topRight: Radius.circular(20),
            bottomRight: Radius.circular(20), bottomLeft: Radius.circular(4),
          ),
          border: Border.all(color: AppColors.hotPink.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) => Container(
            margin: EdgeInsets.only(left: i > 0 ? 4 : 0),
            width: 7, height: 7,
            decoration: const BoxDecoration(color: AppColors.hotPink, shape: BoxShape.circle),
          ).animate(onPlay: (c) => c.repeat())
              .moveY(begin: 0, end: -6, delay: (i * 200).ms, duration: 400.ms, curve: Curves.easeInOut)
              .then()
              .moveY(begin: -6, end: 0, duration: 400.ms, curve: Curves.easeInOut)),
        ),
      ),
    );
  }
}
