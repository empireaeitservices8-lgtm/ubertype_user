import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/profile/model/account_profile_model.dart';
import 'package:zipo_user/features/profile/repository/profile_repository.dart';
import 'package:zipo_user/helpers/sp_helper.dart';
import 'package:zipo_user/providers/view_model.dart';
import 'package:zipo_user/utils/sp_keys.dart' as sp_keys;

class AccountViewModel extends ViewModel {
  final ProfileRepository _repository;

  AccountViewModel({ProfileRepository? repository})
      : _repository = repository ?? ProfileRepository();

  AccountProfileModel? _profile;
  AccountProfileModel? get profile => _profile;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String get userName =>
      (_profile?.fullName.trim().isNotEmpty ?? false)
          ? _profile!.fullName.trim()
          : 'User';

  String get userInitial =>
      userName.isNotEmpty ? userName[0].toUpperCase() : 'U';

  String get ratingText =>
      '${(_profile?.rating.trim().isNotEmpty ?? false) ? _profile!.rating.trim() : '5.00'} rating';

  String? get profilePhoto => _profile?.profilePhoto;

  bool get isZipoOneMember => _profile?.isZipoOneMember ?? false;

  Future<void> fetchProfile({ValueChanged<String>? onError}) async {
    isLoading = true;
    _errorMessage = null;
    bool errorHandled = false;

    try {
      await _repository.getProfile(
        onSuccess: (model) {
          _profile = model;
          _errorMessage = null;
          notifyListeners();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load profile.';
          _errorMessage = msg;
          notifyListeners();
          onError?.call(msg);
        },
      );

      if (_profile != null) {
        if (_profile!.fullName.isNotEmpty) {
          await SpHelper.saveString(sp_keys.keyUserName, _profile!.fullName);
        }
        if (_profile!.email.isNotEmpty) {
          await SpHelper.saveString(sp_keys.keyEmail, _profile!.email);
        }
        if (_profile!.phoneNumber.isNotEmpty) {
          await SpHelper.saveString(
            sp_keys.keyUseMobile,
            _profile!.phoneNumber,
          );
        }
      }
    } catch (_) {
      if (!errorHandled) {
        const fallback = 'Failed to load profile.';
        _errorMessage = fallback;
        notifyListeners();
        onError?.call(fallback);
      }
    } finally {
      isLoading = false;
    }
  }
}
