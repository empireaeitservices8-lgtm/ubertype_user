import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/profile/model/zipo_one_model.dart';
import 'package:zipo_user/features/profile/repository/zipo_one_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

class ZipoOneViewModel extends ViewModel {
  final ZipoOneRepository _repository;

  ZipoOneViewModel({ZipoOneRepository? repository})
      : _repository = repository ?? ZipoOneRepository();

  int _selectedPlanIndex = 1; // 0 = Monthly, 1 = Yearly (Best value)
  int get selectedPlanIndex => _selectedPlanIndex;

  ZipoOneMembershipModel? _membership;
  ZipoOneMembershipModel? get membership => _membership;

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  bool get isMember => _membership?.isMember ?? false;
  String? get activePlan => _membership?.plan;
  String get monthlyPrice => _membership?.monthlyPrice ?? '';
  String get yearlyPrice => _membership?.yearlyPrice ?? '';

  List<String> get benefits =>
      List.unmodifiable(_membership?.benefits ?? const []);

  String get selectedPlanKey => _selectedPlanIndex == 0 ? 'monthly' : 'yearly';

  String get selectedPlanSummary => _selectedPlanIndex == 0
      ? 'Monthly ($monthlyPrice/mo)'
      : 'Yearly ($yearlyPrice/yr)';

  void selectPlan(int index) {
    if (_selectedPlanIndex == index) return;
    _selectedPlanIndex = index;
    notifyListeners();
  }

  Future<void> fetchMembership({ValueChanged<String>? onError}) async {
    isLoading = true;
    bool errorHandled = false;
    try {
      await _repository.getMembership(
        onSuccess: (model) {
          _membership = model;
          if (model.plan?.toLowerCase() == 'monthly') {
            _selectedPlanIndex = 0;
          } else if (model.plan?.toLowerCase() == 'yearly') {
            _selectedPlanIndex = 1;
          }
          notifyListeners();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load membership details.';
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to load membership details.');
      }
    } finally {
      isLoading = false;
    }
  }

  Future<String?> joinPlan({ValueChanged<String>? onError}) async {
    if (_isSubmitting) return null;
    _isSubmitting = true;
    notifyListeners();
    bool errorHandled = false;
    try {
      ZipoOneMembershipModel? result;
      await _repository.joinMembership(
        plan: selectedPlanKey,
        onSuccess: (model) {
          result = model;
          _membership = model;
          notifyListeners();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to activate membership.';
          onError?.call(msg);
        },
      );
      if (result != null) {
        return (result!.message?.trim().isNotEmpty ?? false)
            ? result!.message!.trim()
            : 'XLIV GO One $selectedPlanSummary activated!';
      }
      return null;
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to activate membership.');
      }
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<String?> cancelPlan({ValueChanged<String>? onError}) async {
    if (_isSubmitting) return null;
    _isSubmitting = true;
    notifyListeners();
    bool errorHandled = false;
    try {
      ZipoOneMembershipModel? result;
      await _repository.cancelMembership(
        onSuccess: (model) {
          result = model;
          _membership = ZipoOneMembershipModel(
            isMember: false,
            plan: model.plan,
            status: model.status ?? 'cancelled',
            message: model.message,
            benefits: _membership?.benefits ?? model.benefits,
            monthlyPrice: monthlyPrice,
            yearlyPrice: yearlyPrice,
          );
          notifyListeners();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to cancel membership.';
          onError?.call(msg);
        },
      );
      if (result != null) {
        return (result!.message?.trim().isNotEmpty ?? false)
            ? result!.message!.trim()
            : 'Membership cancelled.';
      }
      return null;
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to cancel membership.');
      }
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
