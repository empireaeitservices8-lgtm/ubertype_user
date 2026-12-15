class ReferralModel {
  final String referralCode;
  final String title;
  final String subtitle;
  final List<String> steps;
  final int totalReferrals;
  final String totalEarned;

  const ReferralModel({
    required this.referralCode,
    required this.title,
    required this.subtitle,
    required this.steps,
    this.totalReferrals = 0,
    this.totalEarned = '0',
  });

  factory ReferralModel.fromJson(Map<dynamic, dynamic> json) {
    final code = (json['referral_code'] ?? json['code'] ?? '').toString().trim();
    final title = (json['title'] ?? json['headline'] ?? '').toString().trim();
    final subtitle =
        (json['subtitle'] ?? json['description'] ?? json['message'] ?? '')
            .toString()
            .trim();
    final stepsRaw = json['steps'] ?? json['how_it_works'];
    final parsedSteps = stepsRaw is List
        ? stepsRaw
            .map((e) => e is Map ? (e['title'] ?? e['text'] ?? '').toString() : e.toString())
            .where((s) => s.trim().isNotEmpty)
            .toList()
        : <String>[];

    return ReferralModel(
      referralCode: code,
      title: title,
      subtitle: subtitle,
      steps: parsedSteps,
      totalReferrals: (json['total_referrals'] as num?)?.toInt() ?? 0,
      totalEarned: (json['total_earned'] ?? json['reward_earned'] ?? '0')
          .toString(),
    );
  }
}
