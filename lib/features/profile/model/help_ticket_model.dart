import 'package:intl/intl.dart';

class HelpTicketModel {
  final int id;
  final int? ride;
  final String subject;
  final String message;
  final String status;
  final String createdAt;
  final String updatedAt;

  const HelpTicketModel({
    required this.id,
    this.ride,
    required this.subject,
    required this.message,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  String get formattedDate {
    if (createdAt.trim().isEmpty) return '';
    try {
      final parsed = DateTime.parse(createdAt).toLocal();
      return DateFormat('d MMM · h:mm a').format(parsed);
    } catch (_) {
      return createdAt;
    }
  }

  factory HelpTicketModel.fromJson(Map<dynamic, dynamic> json) {
    return HelpTicketModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      ride: (json['ride'] as num?)?.toInt(),
      subject: json['subject']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      status: json['status']?.toString() ?? 'open',
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }
}
