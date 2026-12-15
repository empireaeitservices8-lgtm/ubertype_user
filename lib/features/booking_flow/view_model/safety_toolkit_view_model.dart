import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/profile/repository/safety_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

class SafetyToolkitViewModel extends ViewModel {
  final SafetyRepository _repository;

  SafetyToolkitViewModel({SafetyRepository? repository})
      : _repository = repository ?? SafetyRepository();

  bool _isRecordingAudio = false;
  bool get isRecordingAudio => _isRecordingAudio;

  bool _isSharingLive = false;
  bool get isSharingLive => _isSharingLive;

  bool _isSendingSos = false;
  bool get isSendingSos => _isSendingSos;

  int _trustedContactsCount = 0;
  int get trustedContactsCount => _trustedContactsCount;

  Future<void> fetchTrustedContactsSummary({
    ValueChanged<String>? onError,
  }) async {
    try {
      await _repository.getContacts(
        onSuccess: (data) {
          _trustedContactsCount = data.contacts.length;
          if (data.autoShareTrips != null) {
            _isSharingLive = data.autoShareTrips!;
          }
          notifyListeners();
        },
        onError: (err) {
          if (err.message.trim().isNotEmpty) {
            onError?.call(err.message.trim());
          }
        },
      );
    } catch (_) {}
  }

  Future<String?> triggerSos({ValueChanged<String>? onError}) async {
    if (_isSendingSos) return null;
    _isSendingSos = true;
    notifyListeners();
    bool errorHandled = false;
    try {
      String? msg;
      await _repository.triggerSos(
        onSuccess: (m) {
          msg = m;
        },
        onError: (err) {
          errorHandled = true;
          final errorMsg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to trigger SOS alert.';
          onError?.call(errorMsg);
        },
      );
      return msg;
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to trigger SOS alert.');
      }
      return null;
    } finally {
      _isSendingSos = false;
      notifyListeners();
    }
  }

  void toggleAudioRecording() {
    _isRecordingAudio = !_isRecordingAudio;
    notifyListeners();
  }

  Future<void> toggleLiveShare({
    ValueChanged<String>? onError,
    ValueChanged<bool>? onSuccess,
  }) async {
    final next = !_isSharingLive;
    final prev = _isSharingLive;
    _isSharingLive = next;
    notifyListeners();
    bool errorHandled = false;
    try {
      await _repository.updateAutoShare(
        enabled: next,
        onSuccess: (updated) {
          _isSharingLive = updated;
          notifyListeners();
          onSuccess?.call(updated);
        },
        onError: (err) {
          errorHandled = true;
          _isSharingLive = prev;
          notifyListeners();
          onError?.call(
            err.message.trim().isNotEmpty
                ? err.message.trim()
                : 'Failed to update live trip sharing.',
          );
        },
      );
    } catch (_) {
      _isSharingLive = prev;
      notifyListeners();
      if (!errorHandled) {
        onError?.call('Failed to update live trip sharing.');
      }
    }
  }
}
