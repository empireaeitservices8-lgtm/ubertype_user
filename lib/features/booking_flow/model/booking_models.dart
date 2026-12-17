import 'package:intl/intl.dart';

class DestinationPlace {
  final int id;
  final String name;
  final String address;
  final String distance;
  final String lat;
  final String lng;
  final bool isRecent;

  const DestinationPlace({
    this.id = 0,
    required this.name,
    required this.address,
    required this.distance,
    this.lat = '10.010400',
    this.lng = '76.361900',
    this.isRecent = false,
  });

  factory DestinationPlace.fromJson(Map<dynamic, dynamic> json) {
    final name = (json['name'] ?? json['title'] ?? json['label'] ?? '')
        .toString()
        .trim();
    final address =
        (json['address'] ?? json['formatted_address'] ?? json['subtitle'] ?? '')
            .toString()
            .trim();
    final distRaw = json['distance'] ?? json['distance_km'];
    String distance = '';
    if (distRaw != null && distRaw.toString().trim().isNotEmpty) {
      final s = distRaw.toString().trim();
      distance = s.contains('km') ? s : '$s km';
    }
    return DestinationPlace(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: name.isNotEmpty ? name : address,
      address: address,
      distance: distance,
      lat: (json['lat'] ?? json['latitude'] ?? '10.010400').toString(),
      lng: (json['lng'] ?? json['longitude'] ?? '76.361900').toString(),
      isRecent: json['is_recent'] == true,
    );
  }
}

class NearbyDriverModel {
  final int id;
  final String name;
  final String lat;
  final String lng;
  final int etaMinutes;
  final String vehicle;
  final String rating;
  final int? totalTrips;
  final String pinCode;
  final String phoneNumber;

  const NearbyDriverModel({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.etaMinutes,
    required this.vehicle,
    this.rating = '',
    this.totalTrips,
    this.pinCode = '',
    this.phoneNumber = '',
  });

  double? get latValue => double.tryParse(lat);
  double? get lngValue => double.tryParse(lng);

  String get ratingAndTrips {
    final parts = <String>[];
    if (rating.isNotEmpty) parts.add(rating);
    if (totalTrips != null) parts.add('$totalTrips trips');
    return parts.join(' · ');
  }

  factory NearbyDriverModel.fromJson(Map<dynamic, dynamic> json) {
    final first = (json['first_name'] ?? '').toString().trim();
    final last = (json['last_name'] ?? '').toString().trim();
    final combined = [first, last].where((s) => s.isNotEmpty).join(' ');
    final rawName = (json['name'] ??
            json['driver_name'] ??
            json['full_name'] ??
            combined)
        .toString()
        .trim();

    final vehicleModel =
        (json['vehicle'] ?? json['vehicle_model'] ?? json['vehicle_name'] ?? '')
            .toString()
            .trim();
    final vehicleNumber =
        (json['vehicle_number'] ?? json['plate_number'] ?? '').toString().trim();
    final vehicleDisplay = vehicleModel.isNotEmpty &&
            vehicleNumber.isNotEmpty &&
            !vehicleModel.contains(vehicleNumber)
        ? '$vehicleModel · $vehicleNumber'
        : (vehicleModel.isNotEmpty ? vehicleModel : vehicleNumber);

    final tripsRaw = json['total_trips'] ?? json['trips'];
    final trips = tripsRaw is num
        ? tripsRaw.toInt()
        : int.tryParse((tripsRaw ?? '').toString());

    final pinRaw = (json['otp_pin'] ?? json['pin'] ?? json['ride_pin'] ?? '')
        .toString()
        .trim();

    final idRaw = json['id'] ?? json['driver_id'];

    return NearbyDriverModel(
      id: idRaw is num ? idRaw.toInt() : int.tryParse('$idRaw') ?? 0,
      name: rawName.isNotEmpty ? rawName : 'Driver',
      lat: (json['lat'] ?? json['latitude'] ?? json['current_lat'] ?? '')
          .toString(),
      lng: (json['lng'] ?? json['longitude'] ?? json['current_lng'] ?? '')
          .toString(),
      etaMinutes:
          (json['eta_minutes'] ?? json['eta_min'] ?? json['eta'] ?? 3) is num
              ? ((json['eta_minutes'] ?? json['eta_min'] ?? json['eta'] ?? 3)
                      as num)
                  .toInt()
              : int.tryParse(
                      (json['eta_minutes'] ?? json['eta_min'] ?? '3')
                          .toString(),
                    ) ??
                  3,
      vehicle: vehicleDisplay,
      rating: (json['rating'] ?? json['driver_rating'] ?? '').toString().trim(),
      totalTrips: trips,
      pinCode: pinRaw.isNotEmpty ? 'PIN $pinRaw' : '',
      phoneNumber: (json['phone_number'] ?? json['phone'] ?? '')
          .toString()
          .trim(),
    );
  }
}

class NearbyDriversResponse {
  final int? requestId;
  final int? rideId;
  final String status;
  final int notifiedCount;
  final int? expiresInSeconds;
  final List<NearbyDriverModel> drivers;
  final NearbyDriverModel? acceptedDriver;

  const NearbyDriversResponse({
    this.requestId,
    this.rideId,
    this.status = '',
    this.notifiedCount = 0,
    this.expiresInSeconds,
    this.drivers = const [],
    this.acceptedDriver,
  });

  bool get isAccepted {
    final s = status.toLowerCase();
    return acceptedDriver != null ||
        s == 'accepted' ||
        s == 'assigned' ||
        s == 'matched' ||
        s == 'driver_assigned' ||
        s == 'driver_arriving' ||
        s == 'arriving' ||
        s == 'confirmed';
  }

  bool get isCancelled {
    final s = status.toLowerCase();
    return s == 'cancelled' || s == 'canceled';
  }

  factory NearbyDriversResponse.fromDynamic(dynamic raw) {
    if (raw is List) {
      return NearbyDriversResponse(
        drivers: raw
            .whereType<Map>()
            .map((e) => NearbyDriverModel.fromJson(e))
            .toList(),
      );
    }
    if (raw is Map) {
      final list = raw['drivers'] ?? raw['results'] ?? raw['data'];
      final drivers = list is List
          ? list
              .whereType<Map>()
              .map((e) => NearbyDriverModel.fromJson(e))
              .toList()
          : const <NearbyDriverModel>[];

      final rawAccepted = raw['driver'] is Map
          ? NearbyDriverModel.fromJson(raw['driver'] as Map)
          : null;

      int? parseIntNullable(dynamic v) {
        if (v == null) return null;
        if (v is num) return v.toInt();
        return int.tryParse(v.toString());
      }

      return NearbyDriversResponse(
        requestId: parseIntNullable(raw['request_id']),
        rideId: parseIntNullable(raw['ride_id'] ?? raw['ride']),
        status: (raw['status'] ?? '').toString().trim(),
        notifiedCount: parseIntNullable(raw['notified_count']) ?? 0,
        expiresInSeconds: parseIntNullable(raw['expires_in_seconds']),
        drivers: drivers,
        acceptedDriver: rawAccepted,
      );
    }
    return const NearbyDriversResponse();
  }
}

class RideOption {
  final int id;
  final String name;
  final String description;
  final String subtitle;
  final String baseFare;
  final String discountAmount;
  final String price;
  final String rawPrice;

  const RideOption({
    this.id = 1,
    required this.name,
    this.description = '',
    required this.subtitle,
    this.baseFare = '₹0',
    this.discountAmount = '0.00',
    required this.price,
    this.rawPrice = '0.00',
  });

  bool get hasDiscount {
    final disc = double.tryParse(discountAmount) ?? 0;
    return disc > 0 && baseFare != price;
  }

  factory RideOption.fromJson(Map<dynamic, dynamic> json) {
    final Map<dynamic, dynamic> cat =
        json['vehicle_category'] is Map ? json['vehicle_category'] as Map : json;

    final idRaw = cat['id'] ?? json['vehicle_category_id'] ?? json['category_id'];
    final id = idRaw is num ? idRaw.toInt() : int.tryParse('$idRaw') ?? 1;

    final name = (cat['name'] ?? json['category_name'] ?? json['name'] ?? '')
        .toString()
        .trim();
    final description =
        (cat['description'] ?? json['description'] ?? '').toString().trim();
    final eta = cat['eta_minutes'] ?? json['eta_minutes'];
    final seats = cat['capacity'] ?? json['capacity'] ?? json['seats'];

    final parts = <String>[];
    if (eta != null) parts.add('$eta min away');
    if (seats != null) parts.add('$seats seats');
    if (parts.isEmpty && description.isNotEmpty) {
      parts.add(description);
    }
    final subtitle = parts.join(' · ');

    final rawBaseFare = (json['base_fare'] ??
            json['total_fare'] ??
            json['final_fare'] ??
            json['estimated_fare'] ??
            json['fare'] ??
            '0')
        .toString()
        .trim();

    final rawDiscount = (json['discount_amount'] ?? '0.00').toString().trim();

    final rawTotalFare = (json['total_fare'] ??
            json['final_fare'] ??
            json['estimated_fare'] ??
            json['fare'] ??
            json['base_fare'] ??
            '0')
        .toString()
        .trim();

    return RideOption(
      id: id,
      name: name,
      description: description,
      subtitle: subtitle,
      baseFare: _formatRupees(rawBaseFare),
      discountAmount: rawDiscount,
      price: _formatRupees(rawTotalFare),
      rawPrice: rawTotalFare,
    );
  }
}

class BookedRideModel {
  final int id;
  final String status;
  final String statusLabel;
  final bool driverArrivedFlag;
  final bool hasDriver;
  final String etaText;
  final String pinCode;
  final String driverName;
  final String driverInitial;
  final String driverPhone;
  final String ratingAndTrips;
  final String vehicleInfo;
  final String pickupAddress;
  final String dropoffAddress;
  final String fare;
  final String paymentMethod;
  final String rideName;
  final String distanceKm;
  final int durationMin;

  const BookedRideModel({
    required this.id,
    required this.status,
    this.statusLabel = '',
    this.driverArrivedFlag = false,
    required this.hasDriver,
    required this.etaText,
    required this.pinCode,
    required this.driverName,
    required this.driverInitial,
    this.driverPhone = '',
    required this.ratingAndTrips,
    required this.vehicleInfo,
    required this.pickupAddress,
    required this.dropoffAddress,
    required this.fare,
    required this.paymentMethod,
    required this.rideName,
    this.distanceKm = '',
    this.durationMin = 0,
  });

  bool get isSearching {
    final s = status.toLowerCase();
    return !hasDriver &&
        (s.isEmpty ||
            s == 'searching' ||
            s == 'waiting' ||
            s == 'pending' ||
            s == 'requested');
  }

  bool get isDriverArrived {
    final s = status.toLowerCase();
    return driverArrivedFlag ||
        s == 'arrived' ||
        s == 'driver_arrived' ||
        s == 'at_pickup' ||
        s == 'waiting_for_rider';
  }

  bool get isInProgress {
    final s = status.toLowerCase();
    return s == 'in_progress' || s == 'started' || s == 'ongoing';
  }

  bool get isCompleted {
    final s = status.toLowerCase();
    return s == 'completed' || s == 'finished';
  }

  bool get isCancelled {
    final s = status.toLowerCase();
    return s == 'cancelled' || s == 'canceled';
  }

  factory BookedRideModel.fromJson(Map<dynamic, dynamic> json) {
    final driver = json['driver'] is Map ? json['driver'] as Map : null;
    final rawDriverName =
        (driver?['name'] ?? json['driver_name'] ?? '').toString().trim();
    final hasDriver = driver != null || rawDriverName.isNotEmpty;
    final driverName = rawDriverName.isNotEmpty ? rawDriverName : 'Driver';

    final ratingRaw = (driver?['rating'] ?? driver?['rating_given'] ?? '')
        .toString()
        .trim();
    final trips = driver?['total_trips'] ?? driver?['trips'];
    final ratingParts = <String>[];
    if (ratingRaw.isNotEmpty) ratingParts.add(ratingRaw);
    if (trips != null) ratingParts.add('$trips trips');
    final ratingAndTrips = ratingParts.join(' · ');

    final vehicle =
        (driver?['vehicle'] ?? json['vehicle'] ?? '').toString().trim();
    final pinRaw = (json['otp_pin'] ?? json['pin'] ?? json['ride_pin'] ?? '')
        .toString()
        .trim();
    final etaRaw = json['eta_minutes'] ?? json['duration_min'];
    final etaMin = etaRaw is num ? etaRaw.toInt() : int.tryParse('$etaRaw') ?? 0;
    final status = (json['status'] ?? 'searching').toString().trim();
    final statusLabel = (json['status_label'] ?? '').toString().trim();
    final rawArrived = json['is_driver_arrived'];
    final driverArrivedFlag = rawArrived == true ||
        rawArrived?.toString().toLowerCase() == 'true';
    final sLower = status.toLowerCase();
    final arrived = driverArrivedFlag ||
        sLower == 'arrived' ||
        sLower == 'driver_arrived' ||
        sLower == 'at_pickup' ||
        sLower == 'waiting_for_rider';

    final distRaw = (json['distance_km'] ?? '').toString().trim();

    final etaText = arrived
        ? (statusLabel.isNotEmpty ? statusLabel : 'Driver arrived')
        : etaMin > 0
            ? 'Arriving in $etaMin min'
            : (statusLabel.isNotEmpty
                ? statusLabel
                : (status.isNotEmpty
                    ? '${status[0].toUpperCase()}${status.substring(1).replaceAll('_', ' ')}'
                    : ''));

    final cat = json['vehicle_category'] is Map
        ? json['vehicle_category'] as Map
        : null;

    return BookedRideModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      status: status,
      statusLabel: statusLabel,
      driverArrivedFlag: driverArrivedFlag,
      hasDriver: hasDriver,
      etaText: etaText,
      pinCode: pinRaw.isNotEmpty ? 'PIN $pinRaw' : '',
      driverName: driverName,
      driverInitial: driverName.isNotEmpty ? driverName[0].toUpperCase() : 'D',
      driverPhone:
          (driver?['phone'] ?? driver?['phone_number'] ?? json['driver_phone'] ?? '')
              .toString()
              .trim(),
      ratingAndTrips: ratingAndTrips,
      vehicleInfo: vehicle,
      pickupAddress: (json['pickup_address'] ?? '').toString().trim(),
      dropoffAddress: (json['dropoff_address'] ?? '').toString().trim(),
      fare: _formatRupees((json['fare'] ?? json['final_fare'] ?? '0').toString()),
      paymentMethod:
          (json['payment_method'] ?? json['payment_method_type'] ?? '')
              .toString()
              .trim(),
      rideName: (cat?['name'] ??
              driver?['vehicle_category'] ??
              json['category'] ??
              json['vehicle_category_name'] ??
              '')
          .toString()
          .trim(),
      distanceKm: distRaw,
      durationMin: etaMin,
    );
  }
}

class ChatMessage {
  final int id;
  final String text;
  final bool isMe;
  final bool isSeen;
  final String createdAt;

  const ChatMessage({
    this.id = 0,
    required this.text,
    required this.isMe,
    this.isSeen = false,
    this.createdAt = '',
  });

  factory ChatMessage.fromJson(Map<dynamic, dynamic> json) {
    final senderType = (json['sender_type'] ?? json['sender'] ?? '')
        .toString()
        .toLowerCase();
    final isMe = json['is_me'] == true ||
        senderType == 'rider' ||
        senderType == 'user' ||
        senderType == 'customer';
    return ChatMessage(
      id: (json['id'] as num?)?.toInt() ?? 0,
      text: (json['message'] ?? json['text'] ?? '').toString().trim(),
      isMe: isMe,
      isSeen: json['is_read'] == true || isMe,
      createdAt: (json['created_at'] ?? '').toString(),
    );
  }
}

class FareLineItem {
  final String label;
  final String amount;

  const FareLineItem({required this.label, required this.amount});
}

class RideReceiptModel {
  final String totalFare;
  final String status;
  final String pickup;
  final String dropoff;
  final String paymentMethod;
  final String tripDateTime;
  final List<FareLineItem> breakdown;

  const RideReceiptModel({
    required this.totalFare,
    required this.status,
    required this.pickup,
    required this.dropoff,
    required this.paymentMethod,
    required this.tripDateTime,
    required this.breakdown,
  });

  factory RideReceiptModel.fromJson(Map<dynamic, dynamic> json) {
    final total = _formatRupees(
      (json['total_fare'] ?? json['final_fare'] ?? json['fare'] ?? '0.00')
          .toString(),
      keepDecimals: true,
    );
    final rawDate = (json['date_time'] ?? json['created_at'] ?? json['date'] ?? '')
        .toString()
        .trim();

    String formattedDate = rawDate;
    if (rawDate.contains('T')) {
      try {
        final dt = DateTime.parse(rawDate).toLocal();
        formattedDate = DateFormat('d MMM yyyy · h:mm a').format(dt);
      } catch (_) {}
    }

    final breakdown = <FareLineItem>[];
    if (json['breakdown'] is List) {
      for (final item in (json['breakdown'] as List)) {
        if (item is Map) {
          breakdown.add(
            FareLineItem(
              label: (item['label'] ?? item['name'] ?? '').toString(),
              amount: _formatRupees(
                (item['amount'] ?? '0.00').toString(),
                keepDecimals: true,
              ),
            ),
          );
        }
      }
    } else {
      if (json['base_fare'] != null || json['trip_fare'] != null) {
        breakdown.add(
          FareLineItem(
            label: 'Trip fare',
            amount: _formatRupees(
              (json['trip_fare'] ?? json['base_fare']).toString(),
              keepDecimals: true,
            ),
          ),
        );
      }
      if (json['booking_fee'] != null) {
        breakdown.add(
          FareLineItem(
            label: 'Booking fee',
            amount: _formatRupees(
              json['booking_fee'].toString(),
              keepDecimals: true,
            ),
          ),
        );
      }
      if (json['tax'] != null || json['taxes'] != null) {
        breakdown.add(
          FareLineItem(
            label: 'Taxes & GST',
            amount: _formatRupees(
              (json['taxes'] ?? json['tax']).toString(),
              keepDecimals: true,
            ),
          ),
        );
      }
      if (json['discount'] != null || json['discount_amount'] != null) {
        final disc = (json['discount_amount'] ?? json['discount']).toString();
        breakdown.add(
          FareLineItem(
            label: json['promo_code'] != null
                ? 'Promo ${json['promo_code']}'
                : 'Discount',
            amount: '-${_formatRupees(disc, keepDecimals: true)}',
          ),
        );
      }
      if (json['tip_amount'] != null) {
        breakdown.add(
          FareLineItem(
            label: 'Driver tip',
            amount: _formatRupees(
              json['tip_amount'].toString(),
              keepDecimals: true,
            ),
          ),
        );
      }
    }

    return RideReceiptModel(
      totalFare: total,
      status: (json['payment_status'] ?? json['status'] ?? 'Paid').toString(),
      pickup: (json['pickup_address'] ?? json['pickup'] ?? '').toString(),
      dropoff: (json['dropoff_address'] ?? json['dropoff'] ?? '').toString(),
      paymentMethod:
          (json['payment_method'] ?? json['payment_method_type'] ?? '')
              .toString(),
      tripDateTime: formattedDate,
      breakdown: breakdown,
    );
  }
}

String _formatRupees(String raw, {bool keepDecimals = false}) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return keepDecimals ? '₹0.00' : '₹0';
  if (trimmed.startsWith('₹') || trimmed.startsWith('-₹')) return trimmed;
  final parsed = double.tryParse(trimmed);
  if (parsed != null) {
    final negative = parsed < 0;
    final absVal = parsed.abs();
    final formatted = (!keepDecimals && absVal == absVal.truncateToDouble())
        ? absVal.toInt().toString()
        : absVal.toStringAsFixed(2);
    return negative ? '-₹$formatted' : '₹$formatted';
  }
  return '₹$trimmed';
}
