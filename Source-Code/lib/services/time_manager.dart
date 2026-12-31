import '../models/activity.dart';

class TimeRange {
  const TimeRange({required this.startMinute, required this.endMinute});

  final int startMinute;
  final int endMinute;

  bool overlaps(TimeRange other) =>
      startMinute < other.endMinute && other.startMinute < endMinute;
}

class DayTimeSummary {
  const DayTimeSummary({
    required this.plannedMinutes,
    required this.freeMinutes,
    required this.breakMinutes,
    required this.overlapCount,
  });

  final int plannedMinutes;
  final int freeMinutes;
  final int breakMinutes;
  final int overlapCount;
}

abstract final class TimeManager {
  /// Standard waking weekend window: 8:00 AM (480) to 10:00 PM (1320) = 840 mins.
  static const int dayStartMinute = 8 * 60;
  static const int dayEndMinute = 22 * 60;
  static const int totalDayWindowMinutes = dayEndMinute - dayStartMinute;
  static const int recommendedBreakMinutes = 15;

  static int defaultSlotStart(TimeSlot slot) {
    switch (slot) {
      case TimeSlot.morning:
        return 9 * 60; // 9:00 AM
      case TimeSlot.afternoon:
        return 13 * 60; // 1:00 PM
      case TimeSlot.evening:
        return 18 * 60; // 6:00 PM
    }
  }

  static TimeRange rangeForItem(PlannedItem item) {
    final start = _parseStartMinute(item.timing) ?? defaultSlotStart(item.slot);
    return TimeRange(
      startMinute: start,
      endMinute: start + item.durationMinutes,
    );
  }

  static int? _parseStartMinute(String timing) {
    final match = RegExp(r'(\d{1,2}):(\d{2})\s*(AM|PM)?', caseSensitive: false)
        .firstMatch(timing);
    if (match == null) return null;
    var hour = int.tryParse(match.group(1) ?? '') ?? 0;
    final minute = int.tryParse(match.group(2) ?? '') ?? 0;
    final meridiem = match.group(3)?.toUpperCase();
    if (meridiem == 'PM' && hour < 12) hour += 12;
    if (meridiem == 'AM' && hour == 12) hour = 0;
    return (hour * 60) + minute;
  }

  static bool hasOverlap(
    List<PlannedItem> existingDayItems,
    PlannedItem candidate,
  ) {
    final candidateRange = rangeForItem(candidate);
    for (final item in existingDayItems) {
      if (rangeForItem(item).overlaps(candidateRange)) {
        return true;
      }
    }
    return false;
  }

  static DayTimeSummary summarizeDay(List<PlannedItem> dayItems) {
    final sorted = List<PlannedItem>.from(dayItems)
      ..sort(
        (a, b) => rangeForItem(a).startMinute.compareTo(
              rangeForItem(b).startMinute,
            ),
      );
    var overlaps = 0;
    for (var i = 0; i < sorted.length - 1; i++) {
      if (rangeForItem(sorted[i]).overlaps(rangeForItem(sorted[i + 1]))) {
        overlaps++;
      }
    }
    final planned =
        sorted.fold<int>(0, (sum, item) => sum + item.durationMinutes);
    final breaks =
        sorted.length > 1 ? (sorted.length - 1) * recommendedBreakMinutes : 0;
    final free = (totalDayWindowMinutes - planned - breaks)
        .clamp(0, totalDayWindowMinutes);

    return DayTimeSummary(
      plannedMinutes: planned,
      freeMinutes: free,
      breakMinutes: breaks,
      overlapCount: overlaps,
    );
  }
}
