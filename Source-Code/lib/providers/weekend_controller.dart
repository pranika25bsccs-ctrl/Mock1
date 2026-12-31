import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/seed_activities.dart';
import '../models/activity.dart';
import '../services/balanced_scheduler.dart';
import '../services/schedule_generator.dart';

class WeekendController extends ChangeNotifier {
  WeekendController() {
    _plans = SeedActivities.defaultPlans();
    _favoriteIds = <String>{
      'slow-matcha-morning',
      'golden-hour-park',
      'watercolor-journal',
    };
  }

  static const String _plansKey = 'ww_plans_v1';
  static const String _favsKey = 'ww_favorites_v1';
  static const String _budgetKey = 'ww_budget_goal_v1';
  static const String _darkModeKey = 'ww_dark_mode_v1';

  List<PlannedItem> _plans = <PlannedItem>[];
  Set<String> _favoriteIds = <String>{};
  int _budgetGoal = 2500;
  ThemeMode _themeMode = ThemeMode.light;
  bool _hydrated = false;

  List<PlannedItem> get plans => List<PlannedItem>.unmodifiable(_plans);
  Set<String> get favoriteIds => Set<String>.unmodifiable(_favoriteIds);
  int get budgetGoal => _budgetGoal;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get isHydrated => _hydrated;

  int get totalPlannedCost =>
      _plans.fold<int>(0, (sum, item) => sum + item.estimatedCost);

  int get totalPlannedMinutes =>
      _plans.fold<int>(0, (sum, item) => sum + item.durationMinutes);

  int get completedCount =>
      _plans.where((item) => item.isCompleted).length;

  double get completionProgress {
    if (_plans.isEmpty) return 0;
    return completedCount / _plans.length;
  }

  double get budgetRatio {
    if (_budgetGoal <= 0) return 0;
    return (totalPlannedCost / _budgetGoal).clamp(0.0, 1.0);
  }

  List<PlannedItem> itemsForDay(WeekendDay day) {
    final items = _plans.where((p) => p.day == day).toList();
    items.sort((a, b) => a.slot.index.compareTo(b.slot.index));
    return items;
  }

  List<PlannedItem> itemsForDayAndSlot(WeekendDay day, TimeSlot slot) {
    return _plans.where((p) => p.day == day && p.slot == slot).toList();
  }

  bool isFavorite(String activityId) => _favoriteIds.contains(activityId);

  bool isActivityPlanned(String activityId) =>
      _plans.any((p) => p.activityId == activityId);

  List<ActivityModel> get favoriteActivities => SeedActivities.all
      .where((activity) => _favoriteIds.contains(activity.id))
      .toList();

  Map<ActivityCategory, int> get categoryCounts {
    final counts = <ActivityCategory, int>{};
    for (final item in _plans) {
      counts[item.category] = (counts[item.category] ?? 0) + 1;
    }
    return counts;
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawPlans = prefs.getString(_plansKey);
      if (rawPlans != null && rawPlans.isNotEmpty) {
        final decoded = jsonDecode(rawPlans);
        if (decoded is List) {
          _plans = decoded
              .whereType<Map>()
              .map((m) => PlannedItem.fromJson(Map<String, dynamic>.from(m)))
              .toList();
        }
      }
      final rawFavs = prefs.getStringList(_favsKey);
      if (rawFavs != null) {
        _favoriteIds = rawFavs.toSet();
      }
      final storedBudget = prefs.getInt(_budgetKey);
      if (storedBudget != null && storedBudget >= 0) {
        _budgetGoal = storedBudget;
      }
      final dark = prefs.getBool(_darkModeKey);
      if (dark != null) {
        _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
      }
    } catch (_) {
      // Keep default in-memory seed data if persistence is unavailable.
    } finally {
      _hydrated = true;
      notifyListeners();
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _plansKey,
        jsonEncode(_plans.map((p) => p.toJson()).toList()),
      );
      await prefs.setStringList(_favsKey, _favoriteIds.toList());
      await prefs.setInt(_budgetKey, _budgetGoal);
      await prefs.setBool(_darkModeKey, isDarkMode);
    } catch (_) {
      // Ignore write failures in environments without storage plugin support.
    }
  }

  void toggleFavorite(String activityId) {
    if (_favoriteIds.contains(activityId)) {
      _favoriteIds.remove(activityId);
    } else {
      _favoriteIds.add(activityId);
    }
    notifyListeners();
    _persist();
  }

  void addActivityToPlan({
    required ActivityModel activity,
    required WeekendDay day,
    required TimeSlot slot,
    String notes = '',
  }) {
    final item = PlannedItem(
      id: 'plan-${DateTime.now().microsecondsSinceEpoch}',
      activityId: activity.id,
      title: activity.title,
      category: activity.category,
      day: day,
      slot: slot,
      durationMinutes: activity.durationMinutes,
      estimatedCost: activity.estimatedCost,
      notes: notes.trim(),
    );
    _plans.add(item);
    notifyListeners();
    _persist();
  }

  void addCustomPlan({
    required String title,
    required ActivityCategory category,
    required WeekendDay day,
    required TimeSlot slot,
    required int durationMinutes,
    required int estimatedCost,
    String description = '',
    String timing = '',
    PlanPriority priority = PlanPriority.medium,
    String notes = '',
  }) {
    final item = PlannedItem(
      id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
      activityId: null,
      title: title.trim(),
      category: category,
      day: day,
      slot: slot,
      durationMinutes: durationMinutes,
      estimatedCost: estimatedCost,
      description: description.trim(),
      timing: timing.trim(),
      priority: priority,
      notes: notes.trim(),
    );
    _plans.add(item);
    notifyListeners();
    _persist();
  }

  void toggleComplete(String planId) {
    final index = _plans.indexWhere((p) => p.id == planId);
    if (index == -1) return;
    final current = _plans[index];
    _plans[index] = current.copyWith(isCompleted: !current.isCompleted);
    notifyListeners();
    _persist();
  }

  void removePlan(String planId) {
    _plans.removeWhere((p) => p.id == planId);
    notifyListeners();
    _persist();
  }

  void restorePlan(PlannedItem item, [int? index]) {
    if (index != null && index >= 0 && index <= _plans.length) {
      _plans.insert(index, item);
    } else {
      _plans.add(item);
    }
    notifyListeners();
    _persist();
  }

  void applyTemplate(WeekendTemplate template) {
    final nextPlans = <PlannedItem>[];
    var counter = 0;
    for (final slotSeed in template.slots) {
      final activity = SeedActivities.byId(slotSeed.activityId);
      if (activity == null) continue;
      nextPlans.add(
        PlannedItem(
          id: 'tpl-${DateTime.now().microsecondsSinceEpoch}-${counter++}',
          activityId: activity.id,
          title: activity.title,
          category: activity.category,
          day: slotSeed.day,
          slot: slotSeed.slot,
          durationMinutes: activity.durationMinutes,
          estimatedCost: activity.estimatedCost,
          notes: slotSeed.notes,
        ),
      );
    }
    _plans = nextPlans;
    notifyListeners();
    _persist();
  }

  void applyBalancedSchedule() {
    _plans = BalancedScheduler.generateBalancedWeekend();
    notifyListeners();
    _persist();
  }

  void generatePersonalizedSchedule(SchedulePreferences prefs) {
    _plans = ScheduleGenerator.generate(prefs);
    notifyListeners();
    _persist();
  }

  void setBudgetGoal(int value) {
    _budgetGoal = value.clamp(500, 10000);
    notifyListeners();
    _persist();
  }

  void toggleThemeMode() {
    _themeMode = isDarkMode ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    _persist();
  }

  void resetSampleData() {
    _plans = SeedActivities.defaultPlans();
    _favoriteIds = <String>{
      'slow-matcha-morning',
      'golden-hour-park',
      'watercolor-journal',
    };
    _budgetGoal = 2500;
    notifyListeners();
    _persist();
  }
}
