import 'package:flutter/material.dart';
import 'package:zipo_user/features/login_Screen/model/send_otp_response.dart';
import 'package:zipo_user/features/login_Screen/repository/login_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

class LoginViewModel extends ViewModel {
  final LoginRepository _repository;

  LoginViewModel({LoginRepository? repository})
      : _repository = repository ?? LoginRepository();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController phoneController = TextEditingController();
  final FocusNode phoneFocusNode = FocusNode();

  String _countryCode = '+91';
  String get countryCode => _countryCode;

  final List<String> countryCodes = const ['+91', '+1', '+44', '+971', '+81'];

  void setCountryCode(String code) {
    _countryCode = code;
    notifyListeners();
  }

  String? validatePhoneField(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return 'Please enter your mobile number';
    }
    if (digits.length != 10) {
      return 'Please enter a valid 10-digit mobile number';
    }
    return null;
  }

  bool validatePhone() {
    return formKey.currentState?.validate() ?? false;
  }

  String get rawPhoneNumber =>
      phoneController.text.replaceAll(RegExp(r'\D'), '');

  String get formattedPhoneNumber {
    final trimmed = phoneController.text.trim();
    return trimmed.isEmpty
        ? '$_countryCode 98765 43210'
        : '$_countryCode $trimmed';
  }

  Future<SendOtpResponse?> sendOtp({
    ValueChanged<String>? onError,
  }) async {
    if (isLoading) return null;
    isLoading = true;
    bool errorHandled = false;
    try {
      SendOtpResponse? result;
      await _repository.sendOtp(
        phoneNumber: rawPhoneNumber,
        onSuccess: (value) {
          result = value;
        },
        onError: (err) {
          errorHandled = true;
          final message = err.message.trim();
          onError?.call(
            message.isNotEmpty
                ? message
                : 'Failed to send OTP. Please try again.',
          );
        },
      );
      return result;
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to send OTP. Please try again.');
      }
      return null;
    } finally {
      isLoading = false;
    }
  }

  @override
  void dispose() {
    phoneController.dispose();
    phoneFocusNode.dispose();
    super.dispose();
  }
}
