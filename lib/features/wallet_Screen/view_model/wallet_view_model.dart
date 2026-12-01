import 'package:zipo_user/providers/view_model.dart';

class WalletTransactionItem {
  final String title;
  final String date;
  final int amount;
  final bool isCredit;

  const WalletTransactionItem({
    required this.title,
    required this.date,
    required this.amount,
    required this.isCredit,
  });

  String get formattedAmount => isCredit ? '+₹$amount' : '-₹$amount';
}

class WalletViewModel extends ViewModel {
  double _balance = 1250.00;
  double get balance => _balance;

  final List<int> quickTopUpAmounts = const [100, 250, 500, 1000];

  final List<WalletTransactionItem> _transactions = [
    const WalletTransactionItem(
      title: 'Ride to Tech Park',
      date: '30 Nov',
      amount: 240,
      isCredit: false,
    ),
    const WalletTransactionItem(
      title: 'Wallet top-up',
      date: '28 Nov',
      amount: 500,
      isCredit: true,
    ),
    const WalletTransactionItem(
      title: 'Ride to City Hospital',
      date: '28 Nov',
      amount: 110,
      isCredit: false,
    ),
  ];

  List<WalletTransactionItem> get transactions =>
      List.unmodifiable(_transactions);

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

  void addMoney(int amount) {
    if (amount <= 0) return;
    _balance += amount;
    _transactions.insert(
      0,
      WalletTransactionItem(
        title: 'Wallet top-up',
        date: 'Today',
        amount: amount,
        isCredit: true,
      ),
    );
    notifyListeners();
  }
}
