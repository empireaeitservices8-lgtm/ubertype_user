import 'package:flutter/material.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/wallet_Screen/repository/wallet_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

class PaymentOptionItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final String methodType;

  const PaymentOptionItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.methodType = 'cash',
  });
}

class PaymentViewModel extends ViewModel {
  final WalletRepository _walletRepository;

  PaymentViewModel({WalletRepository? walletRepository})
      : _walletRepository = walletRepository ?? WalletRepository();

  int _selectedIndex = 0;
  int get selectedIndex => _selectedIndex;

  String? _appliedPromoCode = BookingSession.instance.promoCode;
  String? get appliedPromoCode => _appliedPromoCode;

  int baseFare = 0;
  int _discountAmount = 0;

  List<PaymentOptionItem> _options = [];

  List<PaymentOptionItem> get options => List.unmodifiable(_options);

  PaymentOptionItem? get selectedOption => _options.isNotEmpty
      ? _options[_selectedIndex.clamp(0, _options.length - 1)]
      : null;

  int get discountAmount => _discountAmount;

  int get totalFare => (baseFare - _discountAmount).clamp(0, baseFare);

  Future<void> fetchPaymentOptions({ValueChanged<String>? onError}) async {
    isLoading = true;
    final parsedFare = double.tryParse(
          BookingSession.instance.estimatedFare.replaceAll(RegExp(r'[^0-9.]'), ''),
        ) ??
        0;
    baseFare = parsedFare.round();

    bool errorHandled = false;
    try {
      await _walletRepository.getWallet(
        onSuccess: (walletRes) {
          final loaded = <PaymentOptionItem>[
            const PaymentOptionItem(
              title: 'Cash',
              subtitle: 'Pay your driver directly',
              icon: Icons.account_balance_wallet_outlined,
              methodType: 'cash',
            ),
            PaymentOptionItem(
              title: 'XLIV GO Cash',
              subtitle:
                  'Balance ₹${walletRes.wallet.balance.toStringAsFixed(2)}',
              icon: Icons.card_giftcard_outlined,
              methodType: 'wallet',
            ),
            ...walletRes.paymentMethods.map(
              (m) => PaymentOptionItem(
                title: m.displayLabel,
                subtitle: m.subtitle,
                icon: m.isCard
                    ? Icons.credit_card_outlined
                    : Icons.phone_android_rounded,
                methodType: m.methodType.toLowerCase(),
              ),
            ),
          ];
          _options = loaded;
          if (_selectedIndex >= _options.length) _selectedIndex = 0;
          notifyListeners();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load payment methods.';
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to load payment methods.');
      }
    } finally {
      isLoading = false;
    }
  }

  void selectPayment(int index) {
    if (index < 0 || index >= _options.length) return;
    _selectedIndex = index;
    BookingSession.instance
      ..paymentMethodType = _options[index].methodType
      ..paymentMethodLabel = _options[index].title;
    notifyListeners();
  }

  void setAppliedPromo(String? code, {int discount = 0}) {
    _appliedPromoCode = code;
    _discountAmount = discount;
    BookingSession.instance.promoCode = code;
    notifyListeners();
  }

  void removePromo() {
    _appliedPromoCode = null;
    _discountAmount = 0;
    BookingSession.instance.promoCode = null;
    notifyListeners();
  }
}
