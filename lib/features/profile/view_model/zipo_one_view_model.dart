import 'package:zipo_user/providers/view_model.dart';

class ZipoOneViewModel extends ViewModel {
  int _selectedPlanIndex = 1; // 0 = Monthly, 1 = Yearly (Best value)
  int get selectedPlanIndex => _selectedPlanIndex;

  final List<String> benefits = const [
    '10% off all rides',
    'Priority pickup & fewer cancellations',
    'Free delivery on partner orders',
  ];

  void selectPlan(int index) {
    if (_selectedPlanIndex == index) return;
    _selectedPlanIndex = index;
    notifyListeners();
  }

  String get selectedPlanSummary =>
      _selectedPlanIndex == 0 ? 'Monthly (₹149/mo)' : 'Yearly (₹999/yr)';
}
