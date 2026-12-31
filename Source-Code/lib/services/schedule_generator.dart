import '../data/seed_activities.dart';
import '../models/activity.dart';
import '../providers/profile_controller.dart';

class SchedulePreferences {
  const SchedulePreferences({
    required this.interests,
    required this.availableMinutesPerDay,
    required this.defaultPriority,
    required this.maxEnergyLevel,
  });

  final Set<String> interests;
  final int availableMinutesPerDay;
  final PlanPriority defaultPriority;
  final int maxEnergyLevel;

  factory SchedulePreferences.fromProfile(
    ProfileController profile, {
    int availableMinutesPerDay = 300,
    PlanPriority defaultPriority = PlanPriority.medium,
  }) {
    final energy = switch (profile.pace) {
      WeekendPace.slow => 1,
      WeekendPace.balanced => 2,
      WeekendPace.active => 3,
    };
    return SchedulePreferences(
      interests: profile.interests,
      availableMinutesPerDay: availableMinutesPerDay,
      defaultPriority: defaultPriority,
      maxEnergyLevel: energy,
    );
  }
}

abstract final class ScheduleGenerator {
  static bool _matchesInterest(ActivityModel activity, Set<String> interests) {
    if (interests.isEmpty) return true;
    final joined = interests.join(' ').toLowerCase();
    switch (activity.category) {
      case ActivityCategory.cozy:
        return joined.contains('coffee') ||
            joined.contains('book') ||
            joined.contains('cozy');
      case ActivityCategory.outdoor:
        return joined.contains('nature') ||
            joined.contains('park') ||
            joined.contains('cycling') ||
            joined.contains('photo');
      case ActivityCategory.foodie:
        return joined.contains('baking') || joined.contains('food');
      case ActivityCategory.creative:
        return joined.contains('art') ||
            joined.contains('journal') ||
            joined.contains('photo');
      case ActivityCategory.social:
        return joined.contains('board') ||
            joined.contains('music') ||
            joined.contains('social');
      case ActivityCategory.wellness:
        return joined.contains('yoga') || joined.contains('mindfulness');
    }
  }

  static List<PlannedItem> generate(SchedulePreferences prefs) {
    final candidates = SeedActivities.all
        .where((a) => a.energyLevel <= prefs.maxEnergyLevel)
        .toList()
      ..sort((a, b) {
        final aMatch = _matchesInterest(a, prefs.interests) ? 0 : 1;
        final bMatch = _matchesInterest(b, prefs.interests) ? 0 : 1;
        if (aMatch != bMatch) return aMatch.compareTo(bMatch);
        return a.durationMinutes.compareTo(b.durationMinutes);
      });

    final result = <PlannedItem>[];
    final usedIds = <String>{};
    final ts = DateTime.now().microsecondsSinceEpoch;
    var counter = 0;

    for (final day in WeekendDay.values) {
      var remainingMinutes = prefs.availableMinutesPerDay;
      for (final slot in TimeSlot.values) {
        ActivityModel? pick;
        for (final candidate in candidates) {
          if (usedIds.contains(candidate.id)) continue;
          if (candidate.durationMinutes <= remainingMinutes) {
            pick = candidate;
            break;
          }
        }
        if (pick == null) continue;
        usedIds.add(pick.id);
        remainingMinutes -= pick.durationMinutes;

        final timing = switch (slot) {
          TimeSlot.morning => '9:00 AM',
          TimeSlot.afternoon => '1:30 PM',
          TimeSlot.evening => '6:00 PM',
        };

        result.add(
          PlannedItem(
            id: 'gen-$ts-${counter++}',
            activityId: pick.id,
            title: pick.title,
            category: pick.category,
            day: day,
            slot: slot,
            durationMinutes: pick.durationMinutes,
            estimatedCost: pick.estimatedCost,
            description: pick.subtitle,
            timing: timing,
            priority: prefs.defaultPriority,
          ),
        );
      }
    }

    return result;
  }
}
