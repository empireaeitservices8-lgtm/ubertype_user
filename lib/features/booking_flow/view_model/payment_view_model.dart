import 'package:flutter/material.dart';
import 'package:zipo_user/providers/view_model.dart';

class PaymentOptionItem {
  final String title;
  final String subtitle;
  final IconData icon;

  const PaymentOptionItem({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

class PaymentViewModel extends ViewModel {
  int _selectedIndex = 1; // Visa •••• 4821 selected by default
  int get selectedIndex => _selectedIndex;

  String? _appliedPromoCode;
  String? get appliedPromoCode => _appliedPromoCode;

  final int baseFare = 180;

  final List<PaymentOptionItem> options = const [
    PaymentOptionItem(
      title: 'Cash',
      subtitle: 'Pay your driver directly',
      icon: Icons.account_balance_wallet_outlined,
    ),
    PaymentOptionItem(
      title: 'Visa •••• 4821',
      subtitle: 'Expires 08/28',
      icon: Icons.credit_card_outlined,
    ),
    PaymentOptionItem(
      title: 'UPI',
      subtitle: 'alex@upi',
      icon: Icons.phone_android_rounded,
    ),
    PaymentOptionItem(
      title: 'XLIV GO Cash',
      subtitle: 'Balance ₹1,250',
      icon: Icons.card_giftcard_outlined,
    ),
  ];

  PaymentOptionItem get selectedOption => options[_selectedIndex];

  int get discountAmount {
    switch (_appliedPromoCode) {
      case 'XLIVGO30':
        return 54;
      case 'PREMFREE':
        return baseFare;
      case 'AIR50':
        return 50;
      case null:
        return 0;
      default:
        return 30;
    }
  }

  int get totalFare => (baseFare - discountAmount).clamp(0, baseFare);

  void selectPayment(int index) {
    _selectedIndex = index;
    notifyListeners();
  }

  void setAppliedPromo(String? code) {
    _appliedPromoCode = code;
    notifyListeners();
  }

  void removePromo() {
    _appliedPromoCode = null;
    notifyListeners();
  }
}
