import 'package:flutter/material.dart';
import 'package:zipo_user/features/profile/model/help_ticket_model.dart';
import 'package:zipo_user/features/profile/repository/help_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

class HelpTopicItem {
  final String title;
  final IconData icon;

  const HelpTopicItem({required this.title, required this.icon});

  factory HelpTopicItem.fromDynamic(dynamic item) {
    final title = item is Map
        ? (item['title'] ?? item['name'] ?? item['topic'] ?? '').toString().trim()
        : item.toString().trim();
    return HelpTopicItem(
      title: title,
      icon: _iconForTitle(title.toLowerCase()),
    );
  }

  static IconData _iconForTitle(String t) {
    if (t.contains('trip') || t.contains('ride') || t.contains('refund')) {
      return Icons.directions_car_outlined;
    }
    if (t.contains('pay') || t.contains('promo') || t.contains('wallet')) {
      return Icons.credit_card_outlined;
    }
    if (t.contains('account') || t.contains('profile')) {
      return Icons.person_outline_rounded;
    }
    if (t.contains('safe') || t.contains('incident')) {
      return Icons.verified_user_outlined;
    }
    if (t.contains('lost') || t.contains('item')) {
      return Icons.location_on_outlined;
    }
    return Icons.help_outline_rounded;
  }
}

class HelpCenterViewModel extends ViewModel {
  final HelpRepository _repository;

  HelpCenterViewModel({HelpRepository? repository})
      : _repository = repository ?? HelpRepository();

  final TextEditingController searchController = TextEditingController();

  List<HelpTopicItem> _allTopics = [];

  List<HelpTicketModel> _tickets = [];
  List<HelpTicketModel> get tickets => List.unmodifiable(_tickets);

  String? _lastTripSummary;
  String? get lastTripSummary => _lastTripSummary;

  String _query = '';

  List<HelpTopicItem> get filteredTopics {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return List.unmodifiable(_allTopics);
    return _allTopics
        .where((item) => item.title.toLowerCase().contains(q))
        .toList();
  }

  void onSearchChanged(String value) {
    _query = value;
    notifyListeners();
  }

  Future<void> loadHelpCenter({ValueChanged<String>? onError}) async {
    isLoading = true;
    try {
      await Future.wait([
        _fetchHelpOverview(onError: onError),
        _fetchTicketsInternal(onError: onError),
      ]);
    } finally {
      isLoading = false;
    }
  }

  Future<void> _fetchHelpOverview({ValueChanged<String>? onError}) async {
    bool errorHandled = false;
    try {
      await _repository.getHelpCenter(
        onSuccess: (data) {
          final topicsRaw = data['topics'] ?? data['popular_topics'] ?? data['categories'];
          if (topicsRaw is List) {
            _allTopics = topicsRaw
                .map((e) => HelpTopicItem.fromDynamic(e))
                .where((t) => t.title.isNotEmpty)
                .toList();
          }
          final lastTrip = data['last_trip'];
          if (lastTrip is Map) {
            final pickup = (lastTrip['pickup'] ?? lastTrip['pickup_address'] ?? '').toString().trim();
            final dest = (lastTrip['destination'] ?? lastTrip['dropoff_address'] ?? '').toString().trim();
            final fare = (lastTrip['fare'] ?? '').toString().trim();
            final routePart = [pickup, dest].where((s) => s.isNotEmpty).join(' to ');
            final farePart = fare.isNotEmpty ? (fare.startsWith('₹') ? fare : '₹$fare') : '';
            final combined = [routePart, farePart].where((s) => s.isNotEmpty).join(' · ');
            _lastTripSummary = combined.isNotEmpty ? combined : null;
          } else if (data['last_trip_summary'] != null) {
            _lastTripSummary = data['last_trip_summary'].toString().trim();
          }
          notifyListeners();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load help topics.';
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to load help topics.');
      }
    }
  }

  Future<void> _fetchTicketsInternal({ValueChanged<String>? onError}) async {
    bool errorHandled = false;
    try {
      await _repository.getTickets(
        onSuccess: (items) {
          _tickets = items;
          notifyListeners();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load support tickets.';
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to load support tickets.');
      }
    }
  }

  Future<void> fetchTickets({ValueChanged<String>? onError}) =>
      loadHelpCenter(onError: onError);

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
