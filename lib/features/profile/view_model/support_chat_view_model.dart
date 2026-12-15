import 'package:flutter/material.dart';
import 'package:zipo_user/features/profile/model/help_ticket_model.dart';
import 'package:zipo_user/features/profile/repository/help_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

class SupportMessage {
  final String text;
  final bool isUser;

  const SupportMessage({required this.text, required this.isUser});
}

class SupportChatViewModel extends ViewModel {
  final HelpRepository _repository;
  String subject;

  SupportChatViewModel({
    HelpRepository? repository,
    this.subject = 'Need assistance',
  }) : _repository = repository ?? HelpRepository();

  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final List<String> quickReplies = const [
    'Get a refund',
    'Talk to agent',
  ];

  final List<SupportMessage> _messages = [];

  List<SupportMessage> get messages => List.unmodifiable(_messages);

  bool _isSending = false;
  bool get isSending => _isSending;

  Future<void> fetchTickets({ValueChanged<String>? onError}) async {
    isLoading = true;
    bool errorHandled = false;
    try {
      await _repository.getTickets(
        onSuccess: (tickets) {
          _messages.clear();
          for (final ticket in tickets.reversed) {
            _messages.add(
              SupportMessage(
                text: '${ticket.subject}\n${ticket.message}',
                isUser: true,
              ),
            );
            _messages.add(
              SupportMessage(
                text: 'Ticket #${ticket.id} · Status: ${ticket.status}',
                isUser: false,
              ),
            );
          }
          notifyListeners();
          _scrollToBottom();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load tickets.';
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to load tickets.');
      }
    } finally {
      isLoading = false;
    }
  }

  Future<void> sendMessage({
    String? preset,
    ValueChanged<String>? onError,
  }) async {
    if (_isSending) return;
    final text = (preset ?? messageController.text).trim();
    if (text.isEmpty) return;

    _isSending = true;
    notifyListeners();
    bool errorHandled = false;

    try {
      HelpTicketModel? created;
      await _repository.createTicket(
        subject: subject,
        message: text,
        onSuccess: (ticket) {
          created = ticket;
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to submit ticket.';
          onError?.call(msg);
        },
      );

      if (created != null) {
        if (preset == null) {
          messageController.clear();
        }
        _messages.add(SupportMessage(text: created!.message, isUser: true));
        _messages.add(
          SupportMessage(
            text:
                'Ticket #${created!.id} submitted (${created!.status}). Our support team will reply shortly.',
            isUser: false,
          ),
        );
        notifyListeners();
        _scrollToBottom();
      }
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to submit ticket.');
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
