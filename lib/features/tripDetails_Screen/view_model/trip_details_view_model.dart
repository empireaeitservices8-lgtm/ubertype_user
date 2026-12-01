import 'package:zipo_user/features/activity_Screen/view_model/activity_view_model.dart';
import 'package:zipo_user/providers/view_model.dart';

class TripDetailsViewModel extends ViewModel {
  final ActivityTripItem trip;

  TripDetailsViewModel({ActivityTripItem? trip})
      : trip = trip ??
            const ActivityTripItem(
              destination: 'Tech Park, Block B',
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
            );
}
