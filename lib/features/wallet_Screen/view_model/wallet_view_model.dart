import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/wallet_Screen/model/wallet_response.dart';
import 'package:zipo_user/features/wallet_Screen/repository/wallet_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

export 'package:zipo_user/features/wallet_Screen/model/wallet_response.dart';

class WalletViewModel extends ViewModel {
  final WalletRepository _repository;

  WalletViewModel({WalletRepository? repository})
      : _repository = repository ?? WalletRepository();

  double _balance = 0.00;
  double get balance => _balance;

  String _currency = 'INR';
  String get currency => _currency;

  final List<int> quickTopUpAmounts = const [100, 250, 500, 1000];

  List<WalletPaymentMethod> _paymentMethods = [];
  List<WalletPaymentMethod> get paymentMethods =>
      List.unmodifiable(_paymentMethods);

  List<WalletTransactionItem> _transactions = [];
  List<WalletTransactionItem> get transactions =>
      List.unmodifiable(_transactions);

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String get formattedBalance {
    final parts = _balance.toStringAsFixed(2).split('.');
    final whole = parts[0];
    final decimal = parts[1];
    final formattedWhole = whole.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '₹$formattedWhole.$decimal';
  }

  Future<void> fetchWallet({ValueChanged<String>? onError}) async {
    isLoading = true;
    _errorMessage = null;
    bool errorHandled = false;

    try {
      await _repository.getWallet(
        onSuccess: (response) {
          _balance = response.wallet.balance;
          _currency = response.wallet.currency;
          _paymentMethods = response.paymentMethods;
          _transactions = response.recentTransactions;
          _errorMessage = null;
          notifyListeners();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load wallet.';
          _errorMessage = msg;
          notifyListeners();
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        const fallback = 'Failed to load wallet.';
        _errorMessage = fallback;
        notifyListeners();
        onError?.call(fallback);
      }
    } finally {
      isLoading = false;
    }
  }

  void addMoney(int amount) {
    if (amount <= 0) return;
    _balance += amount;
    _transactions = [
      WalletTransactionItem(
        title: 'Wallet top-up',
        date: 'Today',
        amount: amount.toDouble(),
        isCredit: true,
      ),
      ..._transactions,
    ];
    notifyListeners();
  }
}
