import 'package:flutter/material.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/booking_flow/repository/booking_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

class TipFeedbackViewModel extends ViewModel {
  final BookingRepository _repository;

  TipFeedbackViewModel({BookingRepository? repository})
      : _repository = repository ?? BookingRepository();

  final TextEditingController commentController = TextEditingController();
  final TextEditingController customTipController = TextEditingController();

  final List<String> tipOptions = const ['₹10', '₹20', '₹30', 'Other'];

  int _selectedTipIndex = 1; // ₹20 selected by default
  int get selectedTipIndex => _selectedTipIndex;

  bool get isOtherSelected => _selectedTipIndex == tipOptions.length - 1;

  String get resolvedTipAmount {
    if (isOtherSelected) {
      final parsed = double.tryParse(customTipController.text.trim()) ?? 0;
      return parsed.toStringAsFixed(2);
    }
    final digits = tipOptions[_selectedTipIndex].replaceAll(RegExp(r'\D'), '');
    final parsed = double.tryParse(digits) ?? 0;
    return parsed.toStringAsFixed(2);
  }

  String get ctaLabel {
    if (isOtherSelected) {
      final custom = customTipController.text.trim();
      return custom.isEmpty ? 'Add tip' : 'Add ₹$custom tip';
    }
    return 'Add ${tipOptions[_selectedTipIndex]} tip';
  }

  void selectTip(int index) {
    if (_selectedTipIndex == index) return;
    _selectedTipIndex = index;
    notifyListeners();
  }

  void onCustomTipChanged(String _) {
    notifyListeners();
  }

  Future<String?> submitTip({
    int? rideId,
    ValueChanged<String>? onError,
  }) async {
    if (isLoading) return null;
    final targetId = rideId ?? BookingSession.instance.activeRideId;
    if (targetId == null || targetId <= 0) {
      onError?.call('No active ride found for tip.');
      return null;
    }

    isLoading = true;
    bool errorHandled = false;
    try {
      String? msg;
      await _repository.submitTip(
        rideId: targetId,
        tipAmount: resolvedTipAmount,
        comment: commentController.text.trim(),
        onSuccess: (m) {
          msg = m;
        },
        onError: (err) {
          errorHandled = true;
          final errorMsg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to submit tip.';
          onError?.call(errorMsg);
        },
      );
      return msg;
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to submit tip.');
      }
      return null;
    } finally {
      isLoading = false;
    }
  }

  @override
  void dispose() {
    commentController.dispose();
    customTipController.dispose();
    super.dispose();
  }
}
