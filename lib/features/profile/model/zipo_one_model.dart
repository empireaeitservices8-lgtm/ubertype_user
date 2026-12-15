class ZipoOneMembershipModel {
  final bool isMember;
  final String? plan;
  final String? status;
  final String? expiresAt;
  final String? message;
  final List<String> benefits;
  final String monthlyPrice;
  final String yearlyPrice;

  const ZipoOneMembershipModel({
    required this.isMember,
    this.plan,
    this.status,
    this.expiresAt,
    this.message,
    this.benefits = const [],
    this.monthlyPrice = '₹149',
    this.yearlyPrice = '₹999',
  });

  factory ZipoOneMembershipModel.fromJson(Map<dynamic, dynamic> json) {
    final isActive = json['is_member'] == true ||
        json['is_zipo_one_member'] == true ||
        json['is_active'] == true ||
        json['status']?.toString().toLowerCase() == 'active';

    final benefitsRaw = json['benefits'];
    final parsedBenefits = benefitsRaw is List
        ? benefitsRaw
            .map((e) => e is Map ? (e['title'] ?? e['text'] ?? '').toString() : e.toString())
            .where((s) => s.trim().isNotEmpty)
            .toList()
        : <String>[];

    String formatPrice(dynamic raw, String fallback) {
      if (raw == null) return fallback;
      final str = raw.toString().trim();
      if (str.isEmpty) return fallback;
      if (str.startsWith('₹')) return str;
      final parsed = double.tryParse(str);
      if (parsed != null && parsed == parsed.truncateToDouble()) {
        return '₹${parsed.toInt()}';
      }
      return '₹$str';
    }

    return ZipoOneMembershipModel(
      isMember: isActive,
      plan: json['plan']?.toString(),
      status: json['status']?.toString(),
      expiresAt: (json['expires_at'] ?? json['end_date'])?.toString(),
      message: json['message']?.toString(),
      benefits: parsedBenefits,
      monthlyPrice: formatPrice(json['monthly_price'], ''),
      yearlyPrice: formatPrice(json['yearly_price'], ''),
    );
  }
}
