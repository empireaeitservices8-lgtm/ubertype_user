import 'package:zipo_user/providers/view_model.dart';

class TrustedContactItem {
  final String name;
  final String relationAndPhone;

  const TrustedContactItem({
    required this.name,
    required this.relationAndPhone,
  });

  String get initial => name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
}

class TrustedContactsViewModel extends ViewModel {
  bool _autoShareTrips = true;
  bool get autoShareTrips => _autoShareTrips;

  final List<TrustedContactItem> _contacts = [
    const TrustedContactItem(
      name: 'Maya Morgan',
      relationAndPhone: 'Sister · +91 98xxx xx210',
    ),
    const TrustedContactItem(
      name: 'Rohan Nair',
      relationAndPhone: 'Friend · +91 97xxx xx845',
    ),
  ];

  List<TrustedContactItem> get contacts => List.unmodifiable(_contacts);

  void toggleAutoShare(bool value) {
    _autoShareTrips = value;
    notifyListeners();
  }

  void addContact({
    required String name,
    required String relation,
    required String phone,
  }) {
    _contacts.add(
      TrustedContactItem(
        name: name.trim(),
        relationAndPhone: '${relation.trim()} · ${phone.trim()}',
      ),
    );
    notifyListeners();
  }

  void removeContact(int index) {
    if (index < 0 || index >= _contacts.length) return;
    _contacts.removeAt(index);
    notifyListeners();
  }
}
