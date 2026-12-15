import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/profile/model/referral_model.dart';
import 'package:zipo_user/features/profile/repository/referral_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

class InviteFriendsViewModel extends ViewModel {
  final ReferralRepository _repository;

  InviteFriendsViewModel({ReferralRepository? repository})
      : _repository = repository ?? ReferralRepository();

  ReferralModel? _referral;
  ReferralModel? get referral => _referral;

  String get referralCode => _referral?.referralCode ?? '';

  String get heroTitle => _referral?.title ?? '';

  String get heroSubtitle => _referral?.subtitle ?? '';

  List<String> get steps => List.unmodifiable(_referral?.steps ?? const []);

  Future<void> fetchReferral({ValueChanged<String>? onError}) async {
    isLoading = true;
    bool errorHandled = false;
    try {
      await _repository.getReferral(
        onSuccess: (model) {
          _referral = model;
          notifyListeners();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load referral info.';
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to load referral info.');
      }
    } finally {
      isLoading = false;
    }
  }
}
