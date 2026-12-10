import 'package:zipo_user/features/activity_Screen/model/activity_trip_item.dart';

class TripDetailsDriver {
  final String name;
  final String vehicle;
  final int ratingGiven;

  const TripDetailsDriver({
    required this.name,
    required this.vehicle,
    required this.ratingGiven,
  });

  factory TripDetailsDriver.fromJson(Map<dynamic, dynamic> json) {
    return TripDetailsDriver(
      name: json['name']?.toString() ?? '',
      vehicle: json['vehicle']?.toString() ?? '',
      ratingGiven: (json['rating_given'] as num?)?.toInt() ?? 0,
    );
  }
}

class TripDetailsModel {
  final int id;
  final String date;
  final String status;
  final String pickupAddress;
  final String? pickupLat;
  final String? pickupLng;
  final String dropoffAddress;
  final String? dropoffLat;
  final String? dropoffLng;
  final TripDetailsDriver? driver;
  final String fare;
  final String paymentMethod;
  final String distanceKm;
  final int durationMin;

  const TripDetailsModel({
    required this.id,
    required this.date,
    required this.status,
    required this.pickupAddress,
    this.pickupLat,
    this.pickupLng,
    required this.dropoffAddress,
    this.dropoffLat,
    this.dropoffLng,
    this.driver,
    required this.fare,
    required this.paymentMethod,
    required this.distanceKm,
    required this.durationMin,
  });

  factory TripDetailsModel.fromJson(Map<dynamic, dynamic> json) {
    return TripDetailsModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      date: json['date']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      pickupAddress: json['pickup_address']?.toString() ?? '',
      pickupLat: json['pickup_lat']?.toString(),
      pickupLng: json['pickup_lng']?.toString(),
      dropoffAddress: json['dropoff_address']?.toString() ?? '',
      dropoffLat: json['dropoff_lat']?.toString(),
      dropoffLng: json['dropoff_lng']?.toString(),
      driver: json['driver'] is Map
          ? TripDetailsDriver.fromJson(json['driver'] as Map)
          : null,
      fare: json['fare']?.toString() ?? '0',
      paymentMethod: json['payment_method']?.toString() ?? '',
      distanceKm: json['distance_km']?.toString() ?? '',
      durationMin: (json['duration_min'] as num?)?.toInt() ?? 0,
    );
  }

  ActivityTripItem toActivityTripItem({ActivityTripItem? existing}) {
    final driverName = (driver?.name.trim().isNotEmpty ?? false)
        ? driver!.name.trim()
        : (existing?.driverName ?? 'Driver');
    final driverInitial =
        driverName.isNotEmpty ? driverName[0].toUpperCase() : 'D';
    final vehicleInfo = (driver?.vehicle.trim().isNotEmpty ?? false)
        ? driver!.vehicle.trim()
        : (existing?.vehicleInfo ?? '');

    final metaParts = <String>[];
    if (paymentMethod.trim().isNotEmpty) {
      metaParts.add(paymentMethod.trim());
    }
    if (distanceKm.trim().isNotEmpty) {
      final parsedDist = double.tryParse(distanceKm.trim());
      final distStr = parsedDist != null
          ? (parsedDist == parsedDist.truncateToDouble()
              ? parsedDist.toInt().toString()
              : parsedDist.toString().replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), ''))
          : distanceKm.trim();
      metaParts.add('$distStr km');
    }
    if (durationMin > 0) {
      metaParts.add('$durationMin min');
    }

    return ActivityTripItem(
      id: id,
      destination: dropoffAddress.isNotEmpty
          ? dropoffAddress
          : (existing?.destination ?? ''),
      pickup: pickupAddress.isNotEmpty
          ? pickupAddress
          : (existing?.pickup ?? ''),
      dateShort: date.isNotEmpty ? date : (existing?.dateShort ?? ''),
      dateTime: existing?.dateTime ?? date,
      rideType: existing?.rideType ?? '',
      fare: _formatFare(fare),
      status: status,
      driverName: driverName,
      driverInitial: driverInitial,
      vehicleInfo: vehicleInfo,
      paymentAndMeta: metaParts.isNotEmpty
          ? metaParts.join(' · ')
          : (existing?.paymentAndMeta ?? ''),
      userRating: driver?.ratingGiven ?? existing?.userRating ?? 0,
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
}
