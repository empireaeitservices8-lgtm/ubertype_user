import 'package:flutter/material.dart';
import 'package:zipo_user/providers/view_model.dart';

class LoginViewModel extends ViewModel {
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

  String get formattedPhoneNumber {
    final trimmed = phoneController.text.trim();
    return trimmed.isEmpty
        ? '$_countryCode 98765 43210'
        : '$_countryCode $trimmed';
  }

  @override
  void dispose() {
    phoneController.dispose();
    phoneFocusNode.dispose();
    super.dispose();
  }
}
