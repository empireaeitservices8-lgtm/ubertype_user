import 'dart:async';

import 'package:zipo_user/providers/view_model.dart';

class OtpVerifyViewModel extends ViewModel {
  static const int otpLength = 4;
  static const int _initialCountdownSeconds = 30;

  final List<String> _digits = List<String>.filled(otpLength, '');
  List<String> get digits => List.unmodifiable(_digits);

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  int _secondsRemaining = _initialCountdownSeconds;
  int get secondsRemaining => _secondsRemaining;

  bool get canResend => _secondsRemaining == 0;

  String? _errorText;
  String? get errorText => _errorText;

  Timer? _timer;

  OtpVerifyViewModel() {
    startTimer();
  }

  String get otpCode => _digits.join();

  bool get isComplete => otpCode.length == otpLength;

  String get formattedTimer {
    final mins = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void startTimer() {
    _timer?.cancel();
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

  void resendCode() {
    if (!canResend) return;
    for (int i = 0; i < otpLength; i++) {
      _digits[i] = '';
    }
    _currentIndex = 0;
    _errorText = null;
    startTimer();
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
