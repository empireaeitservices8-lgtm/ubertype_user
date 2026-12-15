import 'package:intl/intl.dart';
import 'package:zipo_user/providers/view_model.dart';

class ScheduleDayOption {
  final String weekdayLabel;
  final String dayNumber;
  final String summaryLabel;

  const ScheduleDayOption({
    required this.weekdayLabel,
    required this.dayNumber,
    required this.summaryLabel,
  });
}

class ScheduleRideViewModel extends ViewModel {
  late final List<ScheduleDayOption> days = _generateUpcomingDays();

  List<ScheduleDayOption> _generateUpcomingDays() {
    final now = DateTime.now();
    return List<ScheduleDayOption>.generate(5, (i) {
      final date = now.add(Duration(days: i));
      final weekday = i == 0 ? 'Today' : DateFormat('EEE').format(date);
      final dayNum = DateFormat('d').format(date);
      final month = DateFormat('MMM').format(date);
      return ScheduleDayOption(
        weekdayLabel: weekday,
        dayNumber: dayNum,
        summaryLabel: '$weekday, $dayNum $month',
      );
    });
  }

  final List<int> hours = List<int>.generate(12, (i) => i + 1);
  final List<String> minutes = const ['00', '15', '30', '45'];
  final List<String> periods = const ['AM', 'PM'];

  int _selectedDayIndex = 0;
  int get selectedDayIndex => _selectedDayIndex;

  int _selectedHourIndex = 7; // 8
  int get selectedHourIndex => _selectedHourIndex;

  int _selectedMinuteIndex = 2; // 30
  int get selectedMinuteIndex => _selectedMinuteIndex;

  int _selectedPeriodIndex = 0; // AM
  int get selectedPeriodIndex => _selectedPeriodIndex;

  String get formattedDate => days[_selectedDayIndex].summaryLabel;

  String get formattedTime =>
      '${hours[_selectedHourIndex]}:${minutes[_selectedMinuteIndex]} ${periods[_selectedPeriodIndex]}';

  void selectDay(int index) {
    if (_selectedDayIndex == index) return;
    _selectedDayIndex = index;
    notifyListeners();
  }

  void selectHour(int index) {
    if (_selectedHourIndex == index) return;
    _selectedHourIndex = index;
    notifyListeners();
  }

  void selectMinute(int index) {
    if (_selectedMinuteIndex == index) return;
    _selectedMinuteIndex = index;
    notifyListeners();
  }

  void selectPeriod(int index) {
    if (_selectedPeriodIndex == index) return;
    _selectedPeriodIndex = index;
    notifyListeners();
  }
}
