import 'package:zipo_user/providers/view_model.dart';

class RideOption {
  final String name;
  final String subtitle;
  final String price;

  const RideOption({
    required this.name,
    required this.subtitle,
    required this.price,
  });
}

class ChooseRideViewModel extends ViewModel {
  int _selectedIndex = 0;
  int get selectedIndex => _selectedIndex;

  int _paymentIndex = 0;
  final List<String> paymentMethods = const ['Cash', 'UPI', 'Card'];
  String get selectedPayment => paymentMethods[_paymentIndex];

  final List<RideOption> rides = const [
    RideOption(
      name: 'XLIV GO',
      subtitle: '3 min away · 4 seats',
      price: '₹180',
    ),
    RideOption(
      name: 'XLIV GO Comfort',
      subtitle: '4 min away · Newer cars',
      price: '₹240',
    ),
    RideOption(
      name: 'XLIV GO XL',
      subtitle: '6 min away · 6 seats',
      price: '₹320',
    ),
    RideOption(
      name: 'XLIV GO Auto',
      subtitle: '2 min away · 3 seats',
      price: '₹95',
    ),
  ];

  RideOption get selectedRide => rides[_selectedIndex];

  void selectRide(int index) {
    if (_selectedIndex == index) return;
    _selectedIndex = index;
    notifyListeners();
  }

  void cyclePaymentMethod() {
    _paymentIndex = (_paymentIndex + 1) % paymentMethods.length;
    notifyListeners();
  }
}
