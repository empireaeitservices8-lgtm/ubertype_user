import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/profile/model/trusted_contact_item.dart';
import 'package:zipo_user/features/profile/repository/safety_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

export 'package:zipo_user/features/profile/model/trusted_contact_item.dart';

class TrustedContactsViewModel extends ViewModel {
  final SafetyRepository _repository;

  TrustedContactsViewModel({SafetyRepository? repository})
      : _repository = repository ?? SafetyRepository();

  bool _autoShareTrips = false;
  bool get autoShareTrips => _autoShareTrips;

  bool _isMutating = false;
  bool get isMutating => _isMutating;

  List<TrustedContactItem> _contacts = [];
  List<TrustedContactItem> get contacts => List.unmodifiable(_contacts);

  Future<void> fetchContacts({ValueChanged<String>? onError}) async {
    isLoading = true;
    bool errorHandled = false;
    try {
      await _repository.getContacts(
        onSuccess: (data) {
          _contacts = data.contacts;
          if (data.autoShareTrips != null) {
            _autoShareTrips = data.autoShareTrips!;
          }
          notifyListeners();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load trusted contacts.';
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to load trusted contacts.');
      }
    } finally {
      isLoading = false;
    }
  }

  Future<void> toggleAutoShare(
    bool value, {
    ValueChanged<String>? onError,
    ValueChanged<String>? onSuccess,
  }) async {
    final prev = _autoShareTrips;
    _autoShareTrips = value;
    _isMutating = true;
    notifyListeners();
    bool errorHandled = false;

    try {
      await _repository.updateAutoShare(
        enabled: value,
        onSuccess: (updated) {
          _autoShareTrips = updated;
          notifyListeners();
          onSuccess?.call(
            updated
                ? 'Auto-share trips enabled'
                : 'Auto-share trips disabled',
          );
        },
        onError: (err) {
          errorHandled = true;
          _autoShareTrips = prev;
          notifyListeners();
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to update auto-share setting.';
          onError?.call(msg);
        },
      );
    } catch (_) {
      _autoShareTrips = prev;
      notifyListeners();
      if (!errorHandled) {
        onError?.call('Failed to update auto-share setting.');
      }
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  Future<bool> addContact({
    required String name,
    required String relation,
    required String phone,
    ValueChanged<String>? onError,
  }) async {
    if (_isMutating) return false;
    _isMutating = true;
    notifyListeners();
    bool errorHandled = false;

    final rawPhone = phone.replaceAll(RegExp(r'\D'), '');
    try {
      TrustedContactItem? created;
      await _repository.createContact(
        name: name.trim(),
        phoneNumber: rawPhone,
        relationship: relation.trim(),
        onSuccess: (item) {
          created = item;
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to add contact.';
          onError?.call(msg);
        },
      );
      if (created != null) {
        _contacts = [..._contacts, created!];
        notifyListeners();
        return true;
      }
      return false;
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to add contact.');
      }
      return false;
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  Future<void> removeContact(
    int index, {
    ValueChanged<String>? onError,
    ValueChanged<String>? onSuccess,
  }) async {
    if (index < 0 || index >= _contacts.length || _isMutating) return;
    final target = _contacts[index];
    _isMutating = true;
    notifyListeners();
    bool errorHandled = false;

    try {
      await _repository.deleteContact(
        id: target.id,
        onSuccess: () {
          _contacts = List<TrustedContactItem>.from(_contacts)..removeAt(index);
          notifyListeners();
          onSuccess?.call('Contact removed');
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to delete contact.';
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to delete contact.');
      }
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }
}
