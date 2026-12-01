import 'package:flutter/material.dart';
import 'package:zipo_user/providers/view_model.dart';

class TipFeedbackViewModel extends ViewModel {
  final TextEditingController commentController = TextEditingController();
  final TextEditingController customTipController = TextEditingController();

  final List<String> tipOptions = const ['₹10', '₹20', '₹30', 'Other'];

  int _selectedTipIndex = 1; // ₹20 selected by default
  int get selectedTipIndex => _selectedTipIndex;

  bool get isOtherSelected => _selectedTipIndex == tipOptions.length - 1;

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

  @override
  void dispose() {
    commentController.dispose();
    customTipController.dispose();
    super.dispose();
  }
}
