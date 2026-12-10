import 'package:zipo_user/providers/view_model.dart';

class FareLineItem {
  final String label;
  final String amount;

  const FareLineItem({required this.label, required this.amount});
}

class ReceiptViewModel extends ViewModel {
  final String totalFare = '₹240.00';
  final String status = 'Paid';
  final String pickup = 'Central Mall, Gate 2';
  final String dropoff = 'Tech Park, Block B';
  final String paymentMethod = 'Visa •••• 4821';
  final String tripDateTime = '30 Nov 2026 · 8:58 AM';

  final List<FareLineItem> breakdown = const [
    FareLineItem(label: 'Trip fare', amount: '₹210.00'),
    FareLineItem(label: 'Booking fee', amount: '₹10.00'),
    FareLineItem(label: 'Taxes & GST', amount: '₹20.00'),
    FareLineItem(label: 'Promo XLIVGO30', amount: '-₹0.00'),
  ];
}
