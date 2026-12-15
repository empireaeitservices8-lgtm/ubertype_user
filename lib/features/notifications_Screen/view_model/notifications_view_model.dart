import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/notifications_Screen/model/app_notification_item.dart';
import 'package:zipo_user/features/notifications_Screen/repository/notifications_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

export 'package:zipo_user/features/notifications_Screen/model/app_notification_item.dart';

class NotificationsViewModel extends ViewModel {
  final NotificationsRepository _repository;

  NotificationsViewModel({NotificationsRepository? repository})
      : _repository = repository ?? NotificationsRepository();

  List<AppNotificationItem> _items = [];
  List<AppNotificationItem> get items => List.unmodifiable(_items);

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> fetchNotifications({ValueChanged<String>? onError}) async {
    isLoading = true;
    _errorMessage = null;
    bool errorHandled = false;
    try {
      await _repository.getNotifications(
        onSuccess: (list) {
          _items = list;
          _errorMessage = null;
          notifyListeners();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load notifications.';
          _errorMessage = msg;
          notifyListeners();
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        const fallback = 'Failed to load notifications.';
        _errorMessage = fallback;
        notifyListeners();
        onError?.call(fallback);
      }
    } finally {
      isLoading = false;
    }
  }

  void markRead(int index) {
    if (index < 0 || index >= _items.length) return;
    if (!_items[index].isUnread) return;
    _items[index].isUnread = false;
    notifyListeners();
  }
}
