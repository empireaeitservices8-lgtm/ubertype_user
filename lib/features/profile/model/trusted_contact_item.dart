class TrustedContactItem {
  final int id;
  final String name;
  final String phoneNumber;
  final String relationship;

  const TrustedContactItem({
    this.id = 0,
    required this.name,
    required this.phoneNumber,
    required this.relationship,
  });

  String get relationAndPhone {
    final parts = [relationship.trim(), phoneNumber.trim()]
        .where((s) => s.isNotEmpty)
        .toList();
    return parts.join(' · ');
  }

  String get initial =>
      name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

  factory TrustedContactItem.fromJson(Map<dynamic, dynamic> json) {
    return TrustedContactItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString().trim(),
      phoneNumber: (json['phone_number'] ?? json['phone'] ?? '').toString().trim(),
      relationship:
          (json['relationship'] ?? json['relation'] ?? '').toString().trim(),
    );
  }
}

class TrustedContactsData {
  final List<TrustedContactItem> contacts;
  final bool? autoShareTrips;

  const TrustedContactsData({
    required this.contacts,
    this.autoShareTrips,
  });
}
