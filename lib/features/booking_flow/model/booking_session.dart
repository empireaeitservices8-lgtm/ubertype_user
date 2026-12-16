class BookingSession {
  BookingSession._();
  static final BookingSession instance = BookingSession._();

  String pickupAddress = '';
  String pickupLat = '';
  String pickupLng = '';

  String dropoffAddress = '';
  String dropoffLat = '';
  String dropoffLng = '';

  int vehicleCategoryId = 1;
  String rideName = '';
  String estimatedFare = '₹0';
  String? promoCode;
  String paymentMethodType = 'wallet';
  String paymentMethodLabel = '';

  String driverName = '';
  String driverVehicle = '';
  String driverRating = '';
  String driverEtaText = '';
  String driverPin = '';
  String driverPhone = '';
  bool driverArrived = false;
  bool tripStarted = false;
  bool tripCompleted = false;

  int? activeRideId;

  void resetRide() {
    activeRideId = null;
    promoCode = null;
    driverName = '';
    driverVehicle = '';
    driverRating = '';
    driverEtaText = '';
    driverPin = '';
    driverPhone = '';
    driverArrived = false;
    tripStarted = false;
    tripCompleted = false;
  }
}
