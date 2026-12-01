import 'package:zipo_user/providers/view_model.dart';

class MainViewModel extends ViewModel {
  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  void setTab(int index) {
    if (_currentIndex == index) return;
    _currentIndex = index;
    notifyListeners();
  }
}
