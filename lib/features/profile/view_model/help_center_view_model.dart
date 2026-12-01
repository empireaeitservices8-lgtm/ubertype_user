import 'package:flutter/material.dart';
import 'package:zipo_user/providers/view_model.dart';

class HelpTopicItem {
  final String title;
  final IconData icon;

  const HelpTopicItem({required this.title, required this.icon});
}

class HelpCenterViewModel extends ViewModel {
  final TextEditingController searchController = TextEditingController();

  final List<HelpTopicItem> _allTopics = const [
    HelpTopicItem(
      title: 'Trip issues & refunds',
      icon: Icons.directions_car_outlined,
    ),
    HelpTopicItem(
      title: 'Payments & promos',
      icon: Icons.credit_card_outlined,
    ),
    HelpTopicItem(
      title: 'Account & profile',
      icon: Icons.person_outline_rounded,
    ),
    HelpTopicItem(
      title: 'Safety & incidents',
      icon: Icons.verified_user_outlined,
    ),
    HelpTopicItem(
      title: 'Lost an item',
      icon: Icons.location_on_outlined,
    ),
  ];

  String _query = '';

  List<HelpTopicItem> get filteredTopics {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _allTopics;
    return _allTopics
        .where((item) => item.title.toLowerCase().contains(q))
        .toList();
  }

  void onSearchChanged(String value) {
    _query = value;
    notifyListeners();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
