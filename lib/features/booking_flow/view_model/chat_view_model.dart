import 'package:flutter/material.dart';
import 'package:zipo_user/features/booking_flow/model/booking_models.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/booking_flow/repository/booking_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

export 'package:zipo_user/features/booking_flow/model/booking_models.dart'
    show ChatMessage;

class ChatViewModel extends ViewModel {
  final BookingRepository _repository;

  ChatViewModel({BookingRepository? repository})
      : _repository = repository ?? BookingRepository();

  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final List<String> quickReplies = const [
    "I'm here",
    'Wait 2 min',
    'On my way',
  ];

  List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => List.unmodifiable(_messages);

  bool _isSending = false;
  bool get isSending => _isSending;

  Future<void> fetchMessages({
    int? rideId,
    ValueChanged<String>? onError,
  }) async {
    final targetId = rideId ?? BookingSession.instance.activeRideId;
    if (targetId == null || targetId <= 0) return;

    isLoading = true;
    bool errorHandled = false;
    try {
      await _repository.getRideMessages(
        rideId: targetId,
        onSuccess: (items) {
          _messages = items;
          notifyListeners();
          _scrollToBottom();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load messages.';
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to load messages.');
      }
    } finally {
      isLoading = false;
    }
  }

  Future<void> sendMessage({
    String? preset,
    int? rideId,
    ValueChanged<String>? onError,
  }) async {
    if (_isSending) return;
    final text = (preset ?? messageController.text).trim();
    if (text.isEmpty) return;

    final targetId = rideId ?? BookingSession.instance.activeRideId;
    if (targetId == null || targetId <= 0) {
      onError?.call('No active ride found for chat.');
      return;
    }

    _isSending = true;
    notifyListeners();
    bool errorHandled = false;

    try {
      ChatMessage? sent;
      await _repository.sendRideMessage(
        rideId: targetId,
        message: text,
        onSuccess: (msg) {
          sent = msg;
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to send message.';
          onError?.call(msg);
        },
      );

      if (sent != null) {
        if (preset == null) {
          messageController.clear();
        }
        _messages = [..._messages, sent!];
        notifyListeners();
        _scrollToBottom();
      }
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to send message.');
      }
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  void _scrollToBottom() {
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
