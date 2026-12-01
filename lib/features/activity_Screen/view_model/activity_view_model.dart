import 'package:zipo_user/providers/view_model.dart';

class ActivityTripItem {
  final String destination;
  final String pickup;
  final String dateShort;
  final String dateTime;
  final String rideType;
  final String fare;
  final String driverName;
  final String driverInitial;
  final String vehicleInfo;
  final String paymentAndMeta;
  final int userRating;

  const ActivityTripItem({
    required this.destination,
    required this.pickup,
    required this.dateShort,
    required this.dateTime,
    required this.rideType,
    required this.fare,
    required this.driverName,
    required this.driverInitial,
    required this.vehicleInfo,
    required this.paymentAndMeta,
    required this.userRating,
  });
}

class ActivityViewModel extends ViewModel {
  int _selectedTab = 0; // 0 = Past, 1 = Upcoming
  int get selectedTab => _selectedTab;

  final List<ActivityTripItem> pastTrips = const [
    ActivityTripItem(
      destination: 'Central Mall',
      pickup: 'Central Mall, Gate 2',
      dateShort: '30 Nov',
      dateTime: '30 Nov · 8:58 AM',
      rideType: 'Comfort',
      fare: '₹240',
      driverName: 'Daniel K.',
      driverInitial: 'D',
      vehicleInfo: 'White Camry · ABC 1234',
      paymentAndMeta: 'Visa •••• 4821 · 5.8 km · 22 min',
      userRating: 4,
    ),
    ActivityTripItem(
      destination: 'City Hospital',
      pickup: 'Green Park Ave',
      dateShort: '28 Nov',
      dateTime: '28 Nov · 6:10 PM',
      rideType: 'Go',
      fare: '₹110',
      driverName: 'Arjun M.',
      driverInitial: 'A',
      vehicleInfo: 'Silver Swift · KA 05 8821',
      paymentAndMeta: 'UPI · 3.1 km · 11 min',
      userRating: 5,
    ),
    ActivityTripItem(
      destination: 'Railway Station',
      pickup: 'Tech Park, Block B',
      dateShort: '25 Nov',
      dateTime: '25 Nov · 5:42 AM',
      rideType: 'Auto',
      fare: '₹95',
      driverName: 'Ramesh S.',
      driverInitial: 'R',
      vehicleInfo: 'Bajaj RE · KA 01 4410',
      paymentAndMeta: 'Cash · 4.9 km · 16 min',
      userRating: 4,
    ),
  ];

  final List<ActivityTripItem> upcomingTrips = const [
    ActivityTripItem(
      destination: 'Airport Terminal 1',
      pickup: 'Central Mall, Gate 2',
      dateShort: '2 Dec',
      dateTime: '2 Dec · 8:30 AM',
      rideType: 'Comfort',
      fare: '₹420',
      driverName: 'Assigned soon',
      driverInitial: 'Z',
      vehicleInfo: 'Scheduled pickup',
      paymentAndMeta: 'Visa •••• 4821 · 18.4 km · 38 min',
      userRating: 5,
    ),
  ];

  List<ActivityTripItem> get currentTrips =>
      _selectedTab == 0 ? pastTrips : upcomingTrips;

  void selectTab(int index) {
    if (_selectedTab == index) return;
    _selectedTab = index;
    notifyListeners();
  }
}
