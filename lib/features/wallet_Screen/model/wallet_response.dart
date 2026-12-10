import 'package:intl/intl.dart';

class WalletInfo {
  final double balance;
  final String currency;
  final String? updatedAt;

  const WalletInfo({
    required this.balance,
    required this.currency,
    this.updatedAt,
  });

  factory WalletInfo.fromJson(Map<dynamic, dynamic> json) {
    return WalletInfo(
      balance: double.tryParse(json['balance']?.toString() ?? '0') ?? 0.0,
      currency: json['currency']?.toString() ?? 'INR',
      updatedAt: json['updated_at']?.toString(),
    );
  }
}

class WalletPaymentMethod {
  final int id;
  final String methodType;
  final String brand;
  final String? last4;
  final String? upiId;
  final String displayLabel;
  final bool isDefault;

  const WalletPaymentMethod({
    required this.id,
    required this.methodType,
    required this.brand,
    this.last4,
    this.upiId,
    required this.displayLabel,
    required this.isDefault,
  });

  bool get isCard => methodType.toLowerCase() == 'card';
  String get subtitle => isDefault ? 'Default' : 'Linked';

  factory WalletPaymentMethod.fromJson(Map<dynamic, dynamic> json) {
    return WalletPaymentMethod(
      id: (json['id'] as num?)?.toInt() ?? 0,
      methodType: json['method_type']?.toString() ?? '',
      brand: json['brand']?.toString() ?? '',
      last4: json['last4']?.toString(),
      upiId: json['upi_id']?.toString(),
      displayLabel: json['display_label']?.toString() ?? '',
      isDefault: json['is_default'] == true,
    );
  }
}

class WalletTransactionItem {
  final int id;
  final String title;
  final String date;
  final double amount;
  final bool isCredit;

  const WalletTransactionItem({
    this.id = 0,
    required this.title,
    required this.date,
    required this.amount,
    required this.isCredit,
  });

  String get formattedAmount {
    final amtStr = amount == amount.truncateToDouble()
        ? amount.toInt().toString()
        : amount.toStringAsFixed(2);
    return isCredit ? '+₹$amtStr' : '-₹$amtStr';
  }

  factory WalletTransactionItem.fromJson(Map<dynamic, dynamic> json) {
    final type = json['transaction_type']?.toString().toLowerCase() ?? '';
    final rawDate = json['created_at']?.toString() ?? '';
    return WalletTransactionItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      date: _formatDate(rawDate),
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      isCredit: type == 'credit',
    );
  }

  static String _formatDate(String raw) {
    if (raw.trim().isEmpty) return '';
    try {
      final parsed = DateTime.parse(raw).toLocal();
      return DateFormat('d MMM').format(parsed);
    } catch (_) {
      return raw;
    }
  }
}

class WalletResponse {
  final WalletInfo wallet;
  final List<WalletPaymentMethod> paymentMethods;
  final List<WalletTransactionItem> recentTransactions;

  const WalletResponse({
    required this.wallet,
    required this.paymentMethods,
    required this.recentTransactions,
  });

  factory WalletResponse.fromJson(Map<dynamic, dynamic> json) {
    final walletJson = json['wallet'] is Map ? json['wallet'] as Map : json;
    final methodsRaw = json['payment_methods'] is List
        ? json['payment_methods'] as List
        : const [];
    final txRaw = json['recent_transactions'] is List
        ? json['recent_transactions'] as List
        : const [];

    return WalletResponse(
      wallet: WalletInfo.fromJson(walletJson),
      paymentMethods: methodsRaw
          .whereType<Map>()
          .map((e) => WalletPaymentMethod.fromJson(e))
          .toList(),
      recentTransactions: txRaw
          .whereType<Map>()
          .map((e) => WalletTransactionItem.fromJson(e))
          .toList(),
    );
  }
}
