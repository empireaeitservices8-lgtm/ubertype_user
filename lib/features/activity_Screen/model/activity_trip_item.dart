class ActivityTripItem {
  final int id;
  final String destination;
  final String pickup;
  final String dateShort;
  final String dateTime;
  final String rideType;
  final String fare;
  final String status;
  final String driverName;
  final String driverInitial;
  final String vehicleInfo;
  final String paymentAndMeta;
  final int userRating;

  const ActivityTripItem({
    this.id = 0,
    required this.destination,
    required this.pickup,
    required this.dateShort,
    required this.dateTime,
    required this.rideType,
    required this.fare,
    this.status = '',
    required this.driverName,
    required this.driverInitial,
    required this.vehicleInfo,
    required this.paymentAndMeta,
    required this.userRating,
  });

  factory ActivityTripItem.fromJson(Map<dynamic, dynamic> json) {
    final dateTime = json['date_time']?.toString() ?? '';
    final dateShort = dateTime.contains('·')
        ? dateTime.split('·').first.trim()
        : dateTime;
    final rawFare = json['fare']?.toString() ?? '0';
    final formattedFare = _formatFare(rawFare);
    final status = json['status']?.toString() ?? '';

    return ActivityTripItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      destination: json['destination']?.toString() ?? '',
      pickup: json['pickup']?.toString() ?? 'Pickup location',
      dateShort: dateShort,
      dateTime: dateTime,
      rideType: json['category']?.toString() ?? '',
      fare: formattedFare,
      status: status,
      driverName: json['driver_name']?.toString() ??
          (status.toLowerCase() == 'searching' ? 'Finding driver...' : 'Driver'),
      driverInitial: _initialFromName(
        json['driver_name']?.toString() ?? 'X',
      ),
      vehicleInfo: json['vehicle_info']?.toString() ??
          (status.isNotEmpty
              ? '${status[0].toUpperCase()}${status.substring(1)}'
              : ''),
      paymentAndMeta: json['payment_and_meta']?.toString() ?? '',
      userRating: (json['user_rating'] as num?)?.toInt() ?? 5,
    );
  }

  static String _formatFare(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '₹0';
    if (trimmed.startsWith('₹')) return trimmed;
    final parsed = double.tryParse(trimmed);
    if (parsed != null) {
      if (parsed == parsed.truncateToDouble()) {
        return '₹${parsed.toInt()}';
      }
      return '₹${parsed.toStringAsFixed(2)}';
    }
    return '₹$trimmed';
  }

  static String _initialFromName(String name) {
    final trimmed = name.trim();
    return trimmed.isNotEmpty ? trimmed[0].toUpperCase() : 'X';
  }
}
