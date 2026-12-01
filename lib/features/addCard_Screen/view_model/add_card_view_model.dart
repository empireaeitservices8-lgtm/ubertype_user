import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zipo_user/providers/view_model.dart';

class AddCardViewModel extends ViewModel {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController cardNumberController = TextEditingController();
  final TextEditingController expiryController = TextEditingController();
  final TextEditingController cvvController = TextEditingController();
  final TextEditingController nameController = TextEditingController();

  bool _saveForFuture = true;
  bool get saveForFuture => _saveForFuture;

  void toggleSaveForFuture(bool value) {
    _saveForFuture = value;
    notifyListeners();
  }

  void onFieldChanged(String _) {
    notifyListeners();
  }

  String get displayCardNumber {
    final digits = cardNumberController.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '•••• •••• •••• 4821';
    if (digits.length <= 4) {
      return '•••• •••• •••• ${digits.padRight(4, '•')}';
    }
    final last4 = digits.substring(digits.length - 4);
    return '•••• •••• •••• $last4';
  }

  String get displayHolderName {
    final name = nameController.text.trim();
    return name.isEmpty ? 'ALEX MORGAN' : name.toUpperCase();
  }

  String get displayExpiry {
    final exp = expiryController.text.trim();
    return exp.isEmpty ? '08/28' : exp;
  }

  String? validateCardNumber(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Please enter your card number';
    if (digits.length != 16) return 'Enter a valid 16-digit card number';
    return null;
  }

  String? validateExpiry(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Required';
    final match = RegExp(r'^(0[1-9]|1[0-2])\/\d{2}$').hasMatch(text);
    if (!match) return 'Use MM/YY';
    return null;
  }

  String? validateCvv(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Required';
    if (digits.length < 3 || digits.length > 4) return 'Invalid CVV';
    return null;
  }

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter name on card';
    }
    return null;
  }

  bool validateForm() {
    return formKey.currentState?.validate() ?? false;
  }

  @override
  void dispose() {
    cardNumberController.dispose();
    expiryController.dispose();
    cvvController.dispose();
    nameController.dispose();
    super.dispose();
  }
}

class CardNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final clipped = digits.length > 16 ? digits.substring(0, 16) : digits;
    final buffer = StringBuffer();
    for (int i = 0; i < clipped.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(clipped[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class ExpiryDateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final clipped = digits.length > 4 ? digits.substring(0, 4) : digits;
    final formatted = clipped.length > 2
        ? '${clipped.substring(0, 2)}/${clipped.substring(2)}'
        : clipped;
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
