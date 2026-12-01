import 'package:zipo_user/providers/view_model.dart';

class TripCompleteViewModel extends ViewModel {
  int _rating = 4;
  int get rating => _rating;

  final List<String> compliments = const [
    'Great driving',
    'Clean car',
    'Friendly',
    'Safe',
  ];

  final Set<String> _selectedCompliments = {'Clean car'};
  Set<String> get selectedCompliments => Set.unmodifiable(_selectedCompliments);

  void setRating(int value) {
    _rating = value;
    notifyListeners();
  }

  void toggleCompliment(String tag) {
    if (_selectedCompliments.contains(tag)) {
      _selectedCompliments.remove(tag);
    } else {
      _selectedCompliments.add(tag);
    }
    notifyListeners();
  }
}
