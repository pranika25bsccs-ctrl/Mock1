import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum ActivityCategory {
  cozy(
    label: 'Cozy',
    icon: Icons.local_cafe_rounded,
    emoji: '☕',
  ),
  outdoor(
    label: 'Outdoor',
    icon: Icons.park_rounded,
    emoji: '🌿',
  ),
  foodie(
    label: 'Foodie',
    icon: Icons.bakery_dining_rounded,
    emoji: '🥐',
  ),
  creative(
    label: 'Creative',
    icon: Icons.palette_rounded,
    emoji: '🎨',
  ),
  social(
    label: 'Social',
    icon: Icons.groups_rounded,
    emoji: '🎉',
  ),
  wellness(
    label: 'Wellness',
    icon: Icons.self_improvement_rounded,
    emoji: '🧘',
  );

  const ActivityCategory({
    required this.label,
    required this.icon,
    required this.emoji,
  });

  final String label;
  final IconData icon;
  final String emoji;

  Color accent(PastelPalette p) {
    switch (this) {
      case ActivityCategory.cozy:
        return p.lavender;
      case ActivityCategory.outdoor:
        return p.mint;
      case ActivityCategory.foodie:
        return p.peach;
      case ActivityCategory.creative:
        return p.butter;
      case ActivityCategory.social:
        return p.rose;
      case ActivityCategory.wellness:
        return p.sky;
    }
  }

  Color softBg(PastelPalette p) {
    switch (this) {
      case ActivityCategory.cozy:
        return p.lavenderSoft;
      case ActivityCategory.outdoor:
        return p.mintSoft;
      case ActivityCategory.foodie:
        return p.peachSoft;
      case ActivityCategory.creative:
        return p.butterSoft;
      case ActivityCategory.social:
        return p.roseSoft;
      case ActivityCategory.wellness:
        return p.skySoft;
    }
  }

  static ActivityCategory fromName(String name) {
    return ActivityCategory.values.firstWhere(
      (c) => c.name == name,
      orElse: () => ActivityCategory.cozy,
    );
  }
}

enum WeekendDay {
  saturday(label: 'Saturday', shortLabel: 'SAT'),
  sunday(label: 'Sunday', shortLabel: 'SUN');

  const WeekendDay({required this.label, required this.shortLabel});

  final String label;
  final String shortLabel;

  static WeekendDay fromName(String name) {
    return WeekendDay.values.firstWhere(
      (d) => d.name == name,
      orElse: () => WeekendDay.saturday,
    );
  }
}

enum TimeSlot {
  morning(
    label: 'Morning',
    window: '8:00 – 11:30 AM',
    icon: Icons.wb_sunny_rounded,
  ),
  afternoon(
    label: 'Afternoon',
    window: '12:00 – 4:30 PM',
    icon: Icons.light_mode_rounded,
  ),
  evening(
    label: 'Evening',
    window: '5:00 – 9:30 PM',
    icon: Icons.nights_stay_rounded,
  );

  const TimeSlot({
    required this.label,
    required this.window,
    required this.icon,
  });

  final String label;
  final String window;
  final IconData icon;

  Color accent(PastelPalette p) {
    switch (this) {
      case TimeSlot.morning:
        return p.butter;
      case TimeSlot.afternoon:
        return p.peach;
      case TimeSlot.evening:
        return p.lavender;
    }
  }

  Color softBg(PastelPalette p) {
    switch (this) {
      case TimeSlot.morning:
        return p.butterSoft;
      case TimeSlot.afternoon:
        return p.peachSoft;
      case TimeSlot.evening:
        return p.lavenderSoft;
    }
  }

  static TimeSlot fromName(String name) {
    return TimeSlot.values.firstWhere(
      (s) => s.name == name,
      orElse: () => TimeSlot.morning,
    );
  }
}

@immutable
class ActivityModel {
  const ActivityModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.category,
    required this.durationMinutes,
    required this.estimatedCost,
    required this.energyLevel,
    required this.isIndoor,
    required this.groupFriendly,
    this.isFeatured = false,
    this.tip = '',
  });

  final String id;
  final String title;
  final String subtitle;
  final String description;
  final ActivityCategory category;
  final int durationMinutes;
  final int estimatedCost;
  /// 1 = super chill, 2 = balanced, 3 = active
  final int energyLevel;
  final bool isIndoor;
  final bool groupFriendly;
  final bool isFeatured;
  final String tip;

  String get energyLabel {
    switch (energyLevel) {
      case 1:
        return 'Chill';
      case 2:
        return 'Balanced';
      default:
        return 'Active';
    }
  }
}

enum PlanPriority {
  low('Low'),
  medium('Medium'),
  high('High');

  const PlanPriority(this.label);
  final String label;

  Color accent(PastelPalette p) {
    switch (this) {
      case PlanPriority.low:
        return p.mint;
      case PlanPriority.medium:
        return p.butter;
      case PlanPriority.high:
        return p.rose;
    }
  }

  Color softBg(PastelPalette p) {
    switch (this) {
      case PlanPriority.low:
        return p.mintSoft;
      case PlanPriority.medium:
        return p.butterSoft;
      case PlanPriority.high:
        return p.roseSoft;
    }
  }

  static PlanPriority fromName(String name) => PlanPriority.values.firstWhere(
        (p) => p.name == name,
        orElse: () => PlanPriority.medium,
      );
}

@immutable
class PlannedItem {
  const PlannedItem({
    required this.id,
    required this.activityId,
    required this.title,
    required this.category,
    required this.day,
    required this.slot,
    required this.durationMinutes,
    required this.estimatedCost,
    this.description = '',
    this.timing = '',
    this.priority = PlanPriority.medium,
    this.notes = '',
    this.isCompleted = false,
  });

  final String id;
  final String? activityId;
  final String title;
  final ActivityCategory category;
  final WeekendDay day;
  final TimeSlot slot;
  final int durationMinutes;
  final int estimatedCost;
  final String description;
  final String timing;
  final PlanPriority priority;
  final String notes;
  final bool isCompleted;

  PlannedItem copyWith({
    String? id,
    String? activityId,
    String? title,
    ActivityCategory? category,
    WeekendDay? day,
    TimeSlot? slot,
    int? durationMinutes,
    int? estimatedCost,
    String? description,
    String? timing,
    PlanPriority? priority,
    String? notes,
    bool? isCompleted,
  }) {
    return PlannedItem(
      id: id ?? this.id,
      activityId: activityId ?? this.activityId,
      title: title ?? this.title,
      category: category ?? this.category,
      day: day ?? this.day,
      slot: slot ?? this.slot,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      description: description ?? this.description,
      timing: timing ?? this.timing,
      priority: priority ?? this.priority,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'activityId': activityId,
        'title': title,
        'category': category.name,
        'day': day.name,
        'slot': slot.name,
        'durationMinutes': durationMinutes,
        'estimatedCost': estimatedCost,
        'description': description,
        'timing': timing,
        'priority': priority.name,
        'notes': notes,
        'isCompleted': isCompleted,
      };

  factory PlannedItem.fromJson(Map<String, dynamic> json) {
    return PlannedItem(
      id: json['id'] as String? ?? '',
      activityId: json['activityId'] as String?,
      title: json['title'] as String? ?? 'Weekend Plan',
      category: ActivityCategory.fromName(json['category'] as String? ?? 'cozy'),
      day: WeekendDay.fromName(json['day'] as String? ?? 'saturday'),
      slot: TimeSlot.fromName(json['slot'] as String? ?? 'morning'),
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 60,
      estimatedCost: (json['estimatedCost'] as num?)?.toInt() ?? 0,
      description: json['description'] as String? ?? '',
      timing: json['timing'] as String? ?? '',
      priority: PlanPriority.fromName(json['priority'] as String? ?? 'medium'),
      notes: json['notes'] as String? ?? '',
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}

@immutable
class TemplateSlotSeed {
  const TemplateSlotSeed({
    required this.activityId,
    required this.day,
    required this.slot,
    this.notes = '',
  });

  final String activityId;
  final WeekendDay day;
  final TimeSlot slot;
  final String notes;
}

@immutable
class WeekendTemplate {
  const WeekendTemplate({
    required this.id,
    required this.title,
    required this.tagline,
    required this.category,
    required this.slots,
  });

  final String id;
  final String title;
  final String tagline;
  final ActivityCategory category;
  final List<TemplateSlotSeed> slots;
}
