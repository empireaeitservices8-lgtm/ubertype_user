import 'package:flutter/material.dart';

enum OfferThemeStyle { purple, amber, mint }

class PromoOfferItem {
  final int id;
  final String title;
  final String subtitle;
  final String code;
  final String discountType;
  final String discountValue;
  final String? maxDiscount;
  final String? minRideFare;
  final int? maxUsesPerUser;
  final String? validFrom;
  final String? validUntil;
  final bool isActive;
  final bool isFeatured;
  final IconData icon;
  final OfferThemeStyle style;

  const PromoOfferItem({
    this.id = 0,
    required this.title,
    required this.subtitle,
    required this.code,
    this.discountType = '',
    this.discountValue = '0',
    this.maxDiscount,
    this.minRideFare,
    this.maxUsesPerUser,
    this.validFrom,
    this.validUntil,
    this.isActive = true,
    this.isFeatured = false,
    required this.icon,
    required this.style,
  });

  factory PromoOfferItem.fromJson(
    Map<dynamic, dynamic> json, {
    int index = 0,
  }) {
    final code = (json['code'] ?? '').toString().trim();
    final title = (json['title'] ?? '').toString().trim();
    final description = (json['description'] ?? '').toString().trim();
    final discountType =
        (json['discount_type'] ?? '').toString().trim().toLowerCase();

    final styles = OfferThemeStyle.values;
    final style = styles[index % styles.length];

    IconData icon;
    if (discountType == 'percentage') {
      icon = Icons.local_offer_outlined;
    } else if (title.toLowerCase().contains('premium')) {
      icon = Icons.workspace_premium_outlined;
    } else {
      icon = Icons.directions_car_outlined;
    }

    return PromoOfferItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: title,
      subtitle: description,
      code: code,
      discountType: discountType,
      discountValue: (json['discount_value'] ?? '0').toString(),
      maxDiscount: json['max_discount']?.toString(),
      minRideFare: json['min_ride_fare']?.toString(),
      maxUsesPerUser: (json['max_uses_per_user'] as num?)?.toInt(),
      validFrom: json['valid_from']?.toString(),
      validUntil: json['valid_until']?.toString(),
      isActive: json['is_active'] != false,
      isFeatured: json['is_featured'] == true,
      icon: icon,
      style: style,
    );
  }
}

class ValidateOfferResponse {
  final bool valid;
  final PromoOfferItem? offer;
  final String discountAmount;
  final String finalFare;
  final String? message;

  const ValidateOfferResponse({
    required this.valid,
    this.offer,
    required this.discountAmount,
    required this.finalFare,
    this.message,
  });

  factory ValidateOfferResponse.fromJson(Map<dynamic, dynamic> json) {
    return ValidateOfferResponse(
      valid: json['valid'] == true,
      offer: json['offer'] is Map
          ? PromoOfferItem.fromJson(json['offer'] as Map)
          : null,
      discountAmount: (json['discount_amount'] ?? '0.00').toString(),
      finalFare: (json['final_fare'] ?? '0.00').toString(),
      message: json['message']?.toString(),
    );
  }
}
