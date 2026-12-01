import 'package:flutter/material.dart';
import 'package:zipo_user/providers/view_model.dart';

class ChatMessage {
  final String text;
  final bool isMe;
  final bool isSeen;

  const ChatMessage({
    required this.text,
    required this.isMe,
    this.isSeen = false,
  });
}

class ChatViewModel extends ViewModel {
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final List<String> quickReplies = const [
    "I'm here",
    'Wait 2 min',
    'On my way',
  ];

  final List<ChatMessage> _messages = [
    const ChatMessage(
      text: 'Hi, I am at Gate 2 near the ATM',
      isMe: false,
    ),
    const ChatMessage(
      text: 'Great, coming in 2 minutes',
      isMe: true,
    ),
    const ChatMessage(
      text: 'Ok, I see your car',
      isMe: false,
    ),
    const ChatMessage(
      text: 'Wearing a blue jacket',
      isMe: true,
      isSeen: true,
    ),
  ];

  List<ChatMessage> get messages => List.unmodifiable(_messages);

  void sendMessage([String? preset]) {
    final text = (preset ?? messageController.text).trim();
    if (text.isEmpty) return;

    _messages.add(ChatMessage(text: text, isMe: true, isSeen: true));
    if (preset == null) {
      messageController.clear();
    }
    notifyListeners();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }
}
