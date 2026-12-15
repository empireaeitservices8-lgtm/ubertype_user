import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/login_Screen/model/send_otp_response.dart';
import 'package:zipo_user/features/otpVerify_Screen/model/verify_otp_response.dart';
import 'package:zipo_user/features/otpVerify_Screen/repository/otp_verify_repository.dart';
import 'package:zipo_user/helpers/sp_helper.dart';
import 'package:zipo_user/providers/view_model.dart';
import 'package:zipo_user/services/fcm_service.dart';
import 'package:zipo_user/utils/sp_keys.dart' as sp_keys;

class OtpVerifyViewModel extends ViewModel {
  static const int otpLength = 4;
  final OtpVerifyRepository _repository;
  int _initialCountdownSeconds;
  final String phoneNumber;

  final List<String> _digits = List<String>.filled(otpLength, '');
  List<String> get digits => List.unmodifiable(_digits);

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  int _secondsRemaining;
  int get secondsRemaining => _secondsRemaining;

  bool get canResend => _secondsRemaining == 0 && !isLoading;

  String? _errorText;
  String? get errorText => _errorText;

  Timer? _timer;

  OtpVerifyViewModel({
    required this.phoneNumber,
    int initialCountdownSeconds = 30,
    OtpVerifyRepository? repository,
  })  : _repository = repository ?? OtpVerifyRepository(),
        _initialCountdownSeconds = initialCountdownSeconds,
        _secondsRemaining = initialCountdownSeconds {
    startTimer();
  }

  String get otpCode => _digits.join();

  bool get isComplete => otpCode.length == otpLength;

  String get formattedTimer {
    final mins = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void startTimer([int? seconds]) {
    _timer?.cancel();
    if (seconds != null) {
      _initialCountdownSeconds = seconds;
    }
    _secondsRemaining = _initialCountdownSeconds;
    notifyListeners();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        _secondsRemaining--;
        notifyListeners();
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> resendCode({
    ValueChanged<String>? onSuccess,
    ValueChanged<String>? onError,
  }) async {
    if (!canResend || phoneNumber.isEmpty) return;
    isLoading = true;
    bool errorHandled = false;
    try {
      SendOtpResponse? result;
      await _repository.resendOtp(
        phoneNumber: phoneNumber,
        onSuccess: (value) {
          result = value;
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim();
          onError?.call(
            msg.isNotEmpty ? msg : 'Failed to resend OTP. Please try again.',
          );
        },
      );

      if (result != null) {
        for (int i = 0; i < otpLength; i++) {
          _digits[i] = '';
        }
        _currentIndex = 0;
        _errorText = null;
        startTimer(result!.resendInSeconds);
        if (result!.message.isNotEmpty) {
          onSuccess?.call(result!.message);
        }
      }
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to resend OTP. Please try again.');
      }
    } finally {
      isLoading = false;
    }
  }

  Future<VerifyOtpResponse?> verifyOtp({
    String fcmToken = '',
    ValueChanged<String>? onError,
  }) async {
    if (isLoading) return null;
    isLoading = true;
    bool errorHandled = false;
    try {
      final resolvedFcmToken = fcmToken.trim().isNotEmpty
          ? fcmToken.trim()
          : await FcmService.instance.getToken();
      VerifyOtpResponse? result;
      await _repository.verifyOtp(
        phoneNumber: phoneNumber,
        otpCode: otpCode,
        fcmToken: resolvedFcmToken,
        onSuccess: (value) {
          result = value;
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim();
          final displayMsg =
              msg.isNotEmpty ? msg : 'OTP verification failed. Please try again.';
          _errorText = displayMsg;
          notifyListeners();
          onError?.call(displayMsg);
        },
      );

      if (result != null) {
        await _persistAuthSession(result!);
      }
      return result;
    } catch (_) {
      if (!errorHandled) {
        const fallback = 'OTP verification failed. Please try again.';
        _errorText = fallback;
        notifyListeners();
        onError?.call(fallback);
      }
      return null;
    } finally {
      isLoading = false;
    }
  }

  Future<void> _persistAuthSession(VerifyOtpResponse response) async {
    final token = response.token;
    if (token != null && token.isNotEmpty) {
      await SpHelper.saveString(sp_keys.keyToken, token);
    }
    final user = response.user;
    if (user != null) {
      if (user.id > 0) {
        await SpHelper.saveString(sp_keys.keyUserId, user.id.toString());
      }
      if (user.phoneNumber.isNotEmpty) {
        await SpHelper.saveString(sp_keys.keyUseMobile, user.phoneNumber);
      }
      if (user.fullName != null && user.fullName!.isNotEmpty) {
        await SpHelper.saveString(sp_keys.keyUserName, user.fullName!);
      }
      if (user.email != null && user.email!.isNotEmpty) {
        await SpHelper.saveString(sp_keys.keyEmail, user.email!);
      }
    }
  }

  void addDigit(String digit) {
    if (_currentIndex >= otpLength) return;
    _digits[_currentIndex] = digit;
    if (_currentIndex < otpLength) {
      _currentIndex++;
    }
    _errorText = null;
    notifyListeners();
  }

  void removeDigit() {
    if (_currentIndex == 0 && _digits[0].isEmpty) return;
    if (_currentIndex == otpLength ||
        (_currentIndex > 0 && _digits[_currentIndex].isEmpty)) {
      _currentIndex--;
    }
    _digits[_currentIndex] = '';
    _errorText = null;
    notifyListeners();
  }

  void selectBox(int index) {
    if (index < 0 || index >= otpLength) return;
    _currentIndex = index;
    notifyListeners();
  }

  bool validateOtp() {
    if (!isComplete) {
      _errorText = 'Please enter the 4-digit verification code';
      notifyListeners();
      return false;
    }
    _errorText = null;
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
