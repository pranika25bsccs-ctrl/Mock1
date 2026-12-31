abstract final class WeekendUtils {
  static String greetingForHour(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  static String formatDuration(int minutes) {
    if (minutes < 60) return '${minutes}m';
    final hours = minutes ~/ 60;
    final rem = minutes % 60;
    if (rem == 0) return '${hours}h';
    return '${hours}h ${rem}m';
  }

  static String formatCost(int cost) {
    if (cost <= 0) return 'Free';
    return '₹$cost';
  }

  /// Friendly status string counting down to Saturday morning.
  static String weekendCountdownLabel(DateTime now) {
    final weekday = now.weekday; // 1 = Mon .. 7 = Sun
    if (weekday == DateTime.saturday || weekday == DateTime.sunday) {
      return weekday == DateTime.saturday
          ? 'It’s Saturday — enjoy today'
          : 'Slow Sunday in progress';
    }
    final daysUntilSat = DateTime.saturday - weekday;
    if (daysUntilSat == 1) return 'Weekend starts tomorrow';
    return '$daysUntilSat days until the weekend';
  }

  static int daysUntilWeekend(DateTime now) {
    if (now.weekday == DateTime.saturday || now.weekday == DateTime.sunday) {
      return 0;
    }
    return DateTime.saturday - now.weekday;
  }

  static String shortDayLabel(DateTime now) {
    const days = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${days[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }
}
