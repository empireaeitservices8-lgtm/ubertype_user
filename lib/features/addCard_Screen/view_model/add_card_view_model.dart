import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zipo_user/features/booking_flow/repository/booking_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

class AddCardViewModel extends ViewModel {
  final BookingRepository _repository;

  AddCardViewModel({BookingRepository? repository})
      : _repository = repository ?? BookingRepository();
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
    if (digits.isEmpty) return '•••• •••• •••• ••••';
    if (digits.length <= 4) {
      return '•••• •••• •••• ${digits.padRight(4, '•')}';
    }
    final last4 = digits.substring(digits.length - 4);
    return '•••• •••• •••• $last4';
  }

  String get displayHolderName {
    final name = nameController.text.trim();
    return name.isEmpty ? 'CARDHOLDER NAME' : name.toUpperCase();
  }

  String get displayExpiry {
    final exp = expiryController.text.trim();
    return exp.isEmpty ? 'MM/YY' : exp;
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

  String _detectBrand(String digits) {
    if (digits.startsWith('4')) return 'Visa';
    if (digits.startsWith('5')) return 'Mastercard';
    if (digits.startsWith('3')) return 'Amex';
    if (digits.startsWith('6')) return 'RuPay';
    return 'Visa';
  }

  Future<bool> saveCard({ValueChanged<String>? onError}) async {
    if (isLoading) return false;
    final digits = cardNumberController.text.replaceAll(RegExp(r'\D'), '');
    final last4 = digits.length >= 4 ? digits.substring(digits.length - 4) : digits;
    final expParts = expiryController.text.trim().split('/');
    final expMonth = expParts.isNotEmpty ? (int.tryParse(expParts[0]) ?? 1) : 1;
    final rawYear = expParts.length > 1 ? (int.tryParse(expParts[1]) ?? 28) : 28;
    final expYear = rawYear < 100 ? 2000 + rawYear : rawYear;

    isLoading = true;
    bool errorHandled = false;
    try {
      bool ok = false;
      await _repository.addPaymentMethod(
        methodType: 'card',
        brand: _detectBrand(digits),
        last4: last4,
        expiryMonth: expMonth,
        expiryYear: expYear,
        cardHolderName: nameController.text.trim(),
        isDefault: _saveForFuture,
        onSuccess: (_) {
          ok = true;
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to save card.';
          onError?.call(msg);
        },
      );
      return ok;
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to save card.');
      }
      return false;
    } finally {
      isLoading = false;
    }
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
