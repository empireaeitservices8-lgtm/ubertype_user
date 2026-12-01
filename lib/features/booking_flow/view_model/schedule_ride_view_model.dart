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
  final List<ScheduleDayOption> days = const [
    ScheduleDayOption(
      weekdayLabel: 'Today',
      dayNumber: '30',
      summaryLabel: 'Today, 30 Nov',
    ),
    ScheduleDayOption(
      weekdayLabel: 'Tue',
      dayNumber: '1',
      summaryLabel: 'Tue, 1 Dec',
    ),
    ScheduleDayOption(
      weekdayLabel: 'Wed',
      dayNumber: '2',
      summaryLabel: 'Wed, 2 Dec',
    ),
    ScheduleDayOption(
      weekdayLabel: 'Thu',
      dayNumber: '3',
      summaryLabel: 'Thu, 3 Dec',
    ),
    ScheduleDayOption(
      weekdayLabel: 'Fri',
      dayNumber: '4',
      summaryLabel: 'Fri, 4 Dec',
    ),
  ];

  final List<int> hours = List<int>.generate(12, (i) => i + 1);
  final List<String> minutes = const ['00', '15', '30', '45'];
  final List<String> periods = const ['AM', 'PM'];

  int _selectedDayIndex = 1; // Tue 1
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
