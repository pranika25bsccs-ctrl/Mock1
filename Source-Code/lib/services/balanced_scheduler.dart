import '../models/activity.dart';

enum SchedulePillar {
  productivity('Productivity'),
  exercise('Exercise'),
  entertainment('Entertainment'),
  responsibilities('Responsibilities'),
  relaxation('Relaxation');

  const SchedulePillar(this.label);
  final String label;
}

class DayBalanceStatus {
  const DayBalanceStatus({
    required this.day,
    required this.totalMinutes,
    required this.itemCount,
    required this.isOvercrowded,
    required this.coveredPillars,
    required this.missingPillars,
  });

  final WeekendDay day;
  final int totalMinutes;
  final int itemCount;
  final bool isOvercrowded;
  final Set<SchedulePillar> coveredPillars;
  final List<SchedulePillar> missingPillars;
}

abstract final class BalancedScheduler {
  static const int maxItemsPerDay = 4;
  static const int maxMinutesPerDay = 360; // 6 hours max so the day stays airy

  static SchedulePillar pillarForCategory(ActivityCategory category) {
    switch (category) {
      case ActivityCategory.creative:
        return SchedulePillar.productivity;
      case ActivityCategory.outdoor:
        return SchedulePillar.exercise;
      case ActivityCategory.social:
      case ActivityCategory.foodie:
        return SchedulePillar.entertainment;
      case ActivityCategory.wellness:
        return SchedulePillar.relaxation;
      case ActivityCategory.cozy:
        return SchedulePillar.relaxation;
    }
  }

  static DayBalanceStatus evaluateDay(
    WeekendDay day,
    List<PlannedItem> dayItems,
  ) {
    final totalMinutes =
        dayItems.fold<int>(0, (sum, item) => sum + item.durationMinutes);
    final covered = <SchedulePillar>{};
    for (final item in dayItems) {
      final lower = item.title.toLowerCase();
      if (lower.contains('tidy') ||
          lower.contains('reset') ||
          lower.contains('market') ||
          lower.contains('errand') ||
          lower.contains('laundry')) {
        covered.add(SchedulePillar.responsibilities);
      } else {
        covered.add(pillarForCategory(item.category));
      }
    }
    final missing =
        SchedulePillar.values.where((p) => !covered.contains(p)).toList();
    final overcrowded =
        dayItems.length > maxItemsPerDay || totalMinutes > maxMinutesPerDay;

    return DayBalanceStatus(
      day: day,
      totalMinutes: totalMinutes,
      itemCount: dayItems.length,
      isOvercrowded: overcrowded,
      coveredPillars: covered,
      missingPillars: missing,
    );
  }

  /// Generates a balanced, uncrowded Saturday & Sunday schedule covering all 5 pillars.
  static List<PlannedItem> generateBalancedWeekend() {
    final ts = DateTime.now().microsecondsSinceEpoch;
    return <PlannedItem>[
      PlannedItem(
        id: 'bal-$ts-1',
        activityId: 'sunrise-stretch',
        title: 'Morning Mobility & Walk',
        category: ActivityCategory.outdoor,
        day: WeekendDay.saturday,
        slot: TimeSlot.morning,
        durationMinutes: 60,
        estimatedCost: 0,
        timing: '8:30 AM – 9:30 AM',
        priority: PlanPriority.high,
        description: 'Energizing exercise in fresh morning air.',
      ),
      PlannedItem(
        id: 'bal-$ts-2',
        activityId: 'vision-collage',
        title: 'Deep Focus Creative Hour',
        category: ActivityCategory.creative,
        day: WeekendDay.saturday,
        slot: TimeSlot.afternoon,
        durationMinutes: 75,
        estimatedCost: 0,
        timing: '2:00 PM – 3:15 PM',
        priority: PlanPriority.medium,
        description: 'Productive personal project or journaling.',
      ),
      PlannedItem(
        id: 'bal-$ts-3',
        activityId: 'board-game-night',
        title: 'Cozy Movie or Game Night',
        category: ActivityCategory.social,
        day: WeekendDay.saturday,
        slot: TimeSlot.evening,
        durationMinutes: 120,
        estimatedCost: 350,
        timing: '7:00 PM – 9:00 PM',
        priority: PlanPriority.low,
        description: 'Unplugged entertainment with friends or family.',
      ),
      PlannedItem(
        id: 'bal-$ts-4',
        activityId: 'farmers-market',
        title: 'Weekly Groceries & Tidy',
        category: ActivityCategory.cozy,
        day: WeekendDay.sunday,
        slot: TimeSlot.morning,
        durationMinutes: 90,
        estimatedCost: 500,
        timing: '9:30 AM – 11:00 AM',
        priority: PlanPriority.high,
        description: 'Light responsibilities so Monday starts smoothly.',
      ),
      PlannedItem(
        id: 'bal-$ts-5',
        activityId: 'diy-spa-reset',
        title: 'Herbal Tea & Quiet Reading',
        category: ActivityCategory.wellness,
        day: WeekendDay.sunday,
        slot: TimeSlot.evening,
        durationMinutes: 75,
        estimatedCost: 150,
        timing: '6:00 PM – 7:15 PM',
        priority: PlanPriority.medium,
        description: 'Calm relaxation before the new week.',
      ),
    ];
  }
}
