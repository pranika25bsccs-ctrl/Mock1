import '../data/seed_activities.dart';
import '../models/activity.dart';

enum UserMood {
  happy('Happy', '😊'),
  tired('Tired', '😴'),
  stressed('Stressed', '😮‍💨'),
  bored('Bored', '🤔'),
  relaxed('Relaxed', '🌿');

  const UserMood(this.label, this.emoji);
  final String label;
  final String emoji;
}

abstract final class MoodRecommender {
  static List<ActivityModel> recommendFor(UserMood mood) {
    final matches = SeedActivities.all.where((a) {
      switch (mood) {
        case UserMood.happy:
          return a.category == ActivityCategory.social ||
              a.category == ActivityCategory.outdoor ||
              a.category == ActivityCategory.foodie;
        case UserMood.tired:
          return a.energyLevel == 1 && a.isIndoor;
        case UserMood.stressed:
          return a.category == ActivityCategory.wellness ||
              (a.category == ActivityCategory.cozy && a.energyLevel == 1);
        case UserMood.bored:
          return a.category == ActivityCategory.creative ||
              a.energyLevel >= 2;
        case UserMood.relaxed:
          return a.category == ActivityCategory.cozy ||
              a.category == ActivityCategory.outdoor;
      }
    }).toList();

    return matches.take(3).toList();
  }
}
