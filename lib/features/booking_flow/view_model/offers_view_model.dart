import 'package:flutter/material.dart';
import 'package:zipo_user/providers/view_model.dart';

enum OfferThemeStyle { purple, amber, mint }

class PromoOfferItem {
  final String title;
  final String subtitle;
  final String code;
  final IconData icon;
  final OfferThemeStyle style;

  const PromoOfferItem({
    required this.title,
    required this.subtitle,
    required this.code,
    required this.icon,
    required this.style,
  });
}

class OffersViewModel extends ViewModel {
  final TextEditingController promoController = TextEditingController();

  String? _appliedCode;
  String? get appliedCode => _appliedCode;

  final List<PromoOfferItem> offers = const [
    PromoOfferItem(
      title: '30% off next 3 rides',
      subtitle: 'Up to ₹60 per ride · Ends 7 Dec',
      code: 'XLIVGO30',
      icon: Icons.local_offer_outlined,
      style: OfferThemeStyle.purple,
    ),
    PromoOfferItem(
      title: 'Free first Premium ride',
      subtitle: 'Up to ₹200 · New this week',
      code: 'PREMFREE',
      icon: Icons.workspace_premium_outlined,
      style: OfferThemeStyle.amber,
    ),
    PromoOfferItem(
      title: '₹50 off airport trips',
      subtitle: 'Valid on Comfort and XL',
      code: 'AIR50',
      icon: Icons.directions_car_outlined,
      style: OfferThemeStyle.mint,
    ),
  ];

  bool applyCode(String code) {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return false;
    _appliedCode = normalized;
    promoController.text = normalized;
    promoController.selection = TextSelection.fromPosition(
      TextPosition(offset: normalized.length),
    );
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    promoController.dispose();
    super.dispose();
  }
}
