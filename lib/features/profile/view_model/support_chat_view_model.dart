import 'package:flutter/material.dart';
import 'package:zipo_user/providers/view_model.dart';

class SupportMessage {
  final String text;
  final bool isUser;

  const SupportMessage({required this.text, required this.isUser});
}

class SupportChatViewModel extends ViewModel {
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final List<String> quickReplies = const [
    'Get a refund',
    'Talk to agent',
  ];

  final List<SupportMessage> _messages = [
    const SupportMessage(
      text: 'Hi Alex, how can we help today?',
      isUser: false,
    ),
    const SupportMessage(
      text: 'I was charged twice for a trip',
      isUser: true,
    ),
    const SupportMessage(
      text: 'Sorry about that! Which trip was it?',
      isUser: false,
    ),
    const SupportMessage(
      text: '30 Nov, Central Mall',
      isUser: true,
    ),
  ];

  List<SupportMessage> get messages => List.unmodifiable(_messages);

  void sendMessage([String? preset]) {
    final text = (preset ?? messageController.text).trim();
    if (text.isEmpty) return;

    _messages.add(SupportMessage(text: text, isUser: true));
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
