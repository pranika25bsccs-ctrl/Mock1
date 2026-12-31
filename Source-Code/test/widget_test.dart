import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/data/seed_activities.dart';
import 'package:rainwater_calculator/models/activity.dart';
import 'package:rainwater_calculator/providers/weekend_controller.dart';
import 'package:rainwater_calculator/screens/relaxation_screen.dart';
import 'package:rainwater_calculator/services/ai_recommendation_service.dart';
import 'package:rainwater_calculator/services/auth_service.dart';
import 'package:rainwater_calculator/services/balanced_scheduler.dart';
import 'package:rainwater_calculator/services/mood_recommender.dart';
import 'package:rainwater_calculator/services/schedule_generator.dart';
import 'package:rainwater_calculator/services/time_manager.dart';

void main() {
  AuthController signedInAuth() => AuthController(
        initialUser: const AuthUser(
          name: 'Pranika',
          email: 'pranika@example.com',
          salt: 'salt',
          passwordHash: 'hash',
        ),
      );

  testWidgets('WeekendWise home renders branding and key actions',
      (tester) async {
    final controller = WeekendController();
    final auth = signedInAuth();
    addTearDown(controller.dispose);
    addTearDown(auth.dispose);

    await tester.pumpWidget(
      WeekendWiseApp(controller: controller, authController: auth),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('WeekendWise'), findsOneWidget);
    expect(find.text('Weekend weather'), findsOneWidget);
    expect(find.text('My planner'), findsOneWidget);
    expect(find.text('Surprise me'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Saturday & Sunday plans'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Saturday & Sunday plans'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Relaxation suggestions'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Relaxation suggestions'), findsOneWidget);

  });

  testWidgets('Navigation switches across Explore, Planner, and Saved',
      (tester) async {
    final controller = WeekendController();
    final auth = signedInAuth();
    addTearDown(controller.dispose);
    addTearDown(auth.dispose);

    await tester.pumpWidget(
      WeekendWiseApp(controller: controller, authController: auth),
    );
    await tester.pump(const Duration(milliseconds: 400));

    // Open Explore
    await tester.tap(find.byIcon(Icons.explore_outlined));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Explore ideas'), findsOneWidget);

    // Open Planner
    await tester.tap(find.byIcon(Icons.calendar_today_outlined));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Your planner'), findsOneWidget);
    expect(find.text('Saturday snapshot'), findsOneWidget);

    // Toggle Sunday
    await tester.tap(find.text('Sunday'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Sunday snapshot'), findsOneWidget);

    // Open Saved
    await tester.tap(find.byIcon(Icons.favorite_outline_rounded));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Saved & balance'), findsOneWidget);
    expect(find.text('Mood balance'), findsOneWidget);

    // Open Profile
    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Your profile'), findsOneWidget);
    expect(find.text('Interests'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Weekend preferences'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Weekend preferences'), findsOneWidget);
  });

  test('WeekendController manages plans, favorites, and templates', () {
    final controller = WeekendController();
    addTearDown(controller.dispose);

    final initialCount = controller.plans.length;
    controller.addActivityToPlan(
      activity: SeedActivities.all.first,
      day: WeekendDay.sunday,
      slot: TimeSlot.evening,
      notes: 'Bring a warm throw blanket',
    );
    expect(controller.plans.length, initialCount + 1);

    final added = controller.plans.last;
    controller.toggleComplete(added.id);
    expect(
      controller.plans.firstWhere((p) => p.id == added.id).isCompleted,
      isTrue,
    );

    controller.removePlan(added.id);
    expect(controller.plans.length, initialCount);

    controller.toggleFavorite('bakery-crawl');
    expect(controller.isFavorite('bakery-crawl'), isTrue);

    controller.applyTemplate(SeedActivities.templates.first);
    expect(controller.plans.length, SeedActivities.templates.first.slots.length);

    controller.addCustomPlan(
      title: 'Sunset Sketching',
      category: ActivityCategory.creative,
      day: WeekendDay.saturday,
      slot: TimeSlot.evening,
      durationMinutes: 60,
      estimatedCost: 0,
      description: 'Bring pastel pencils to the terrace',
      timing: '5:30 PM – 6:30 PM',
      priority: PlanPriority.high,
    );
    final custom = controller.plans.last;
    expect(custom.description, 'Bring pastel pencils to the terrace');
    expect(custom.timing, '5:30 PM – 6:30 PM');
    expect(custom.priority, PlanPriority.high);

    controller.applyBalancedSchedule();
    final satStatus = BalancedScheduler.evaluateDay(
      WeekendDay.saturday,
      controller.itemsForDay(WeekendDay.saturday),
    );
    final sunStatus = BalancedScheduler.evaluateDay(
      WeekendDay.sunday,
      controller.itemsForDay(WeekendDay.sunday),
    );
    expect(satStatus.isOvercrowded, isFalse);
    expect(sunStatus.isOvercrowded, isFalse);
    final allPillars = <SchedulePillar>{
      ...satStatus.coveredPillars,
      ...sunStatus.coveredPillars,
    };
    expect(allPillars.length, SchedulePillar.values.length);
  });

  test(
      'AiRecommendationService recommends activities matching interests, hobbies, and time',
      () async {
    final result = await AiRecommendationService.recommend(
      interests: <String>{'Coffee & Cafés', 'Art & Journaling'},
      hobbies: <String>['Watercolor sketching'],
      availableMinutes: 90,
    );
    expect(result.activities, isNotEmpty);
    expect(result.poweredByGemini, isFalse);
    for (final activity in result.activities) {
      expect(activity.durationMinutes, lessThanOrEqualTo(90));
    }
  });

  test('MoodRecommender returns tailored activities for every mood', () {
    for (final mood in UserMood.values) {
      final recs = MoodRecommender.recommendFor(mood);
      expect(recs, isNotEmpty);
    }
    final tiredRecs = MoodRecommender.recommendFor(UserMood.tired);
    for (final item in tiredRecs) {
      expect(item.energyLevel, 1);
      expect(item.isIndoor, isTrue);
    }
  });

  test('TimeManager detects overlaps, calculates free time, and adds breaks',
      () {
    const item1 = PlannedItem(
      id: 't1',
      activityId: null,
      title: 'Morning Walk',
      category: ActivityCategory.outdoor,
      day: WeekendDay.saturday,
      slot: TimeSlot.morning,
      durationMinutes: 60,
      estimatedCost: 0,
      timing: '9:00 AM',
    );
    const overlapping = PlannedItem(
      id: 't2',
      activityId: null,
      title: 'Coffee',
      category: ActivityCategory.cozy,
      day: WeekendDay.saturday,
      slot: TimeSlot.morning,
      durationMinutes: 45,
      estimatedCost: 100,
      timing: '9:30 AM',
    );
    const later = PlannedItem(
      id: 't3',
      activityId: null,
      title: 'Reading',
      category: ActivityCategory.cozy,
      day: WeekendDay.saturday,
      slot: TimeSlot.afternoon,
      durationMinutes: 60,
      estimatedCost: 0,
      timing: '1:00 PM',
    );

    expect(TimeManager.hasOverlap(<PlannedItem>[item1], overlapping), isTrue);
    expect(TimeManager.hasOverlap(<PlannedItem>[item1], later), isFalse);

    final summary = TimeManager.summarizeDay(<PlannedItem>[item1, later]);
    expect(summary.plannedMinutes, 120);
    expect(summary.breakMinutes, 15);
    expect(summary.freeMinutes, 840 - 120 - 15);
    expect(summary.overlapCount, 0);
  });

  test(
      'ScheduleGenerator builds schedule from interests, time, priority, and energy',
      () {
    final generated = ScheduleGenerator.generate(
      const SchedulePreferences(
        interests: <String>{'Coffee & Cafés', 'Art & Journaling'},
        availableMinutesPerDay: 180,
        defaultPriority: PlanPriority.high,
        maxEnergyLevel: 1,
      ),
    );
    expect(generated, isNotEmpty);
    for (final item in generated) {
      expect(item.priority, PlanPriority.high);
      final source = SeedActivities.byId(item.activityId);
      if (source != null) {
        expect(source.energyLevel, lessThanOrEqualTo(1));
      }
    }
  });

  test('RelaxationScreen includes all 7 relaxation rituals', () {
    final titles = RelaxationScreen.rituals.map((r) => r.title).toList();
    expect(
      titles,
      containsAll(<String>[
        'Meditation',
        'Reading',
        'Music',
        'Sleeping',
        'Skincare',
        'Hobbies',
        'Peaceful Personal Time',
      ]),
    );
  });

  test('AuthController validates, registers, logs in, and logs out securely',
      () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final auth = AuthController();
    addTearDown(auth.dispose);

    expect(AuthController.validateEmail('bad-email'), isNotNull);
    expect(AuthController.validatePassword('weak'), isNotNull);
    expect(AuthController.validatePassword('Strong@123'), isNull);

    final reg = await auth.register(
      name: 'Pranika',
      email: 'pranika@example.com',
      password: 'Strong@123',
    );
    expect(reg.success, isTrue);
    expect(auth.isAuthenticated, isTrue);

    await auth.logout();
    expect(auth.isAuthenticated, isFalse);

    final badLogin = await auth.login(
      email: 'pranika@example.com',
      password: 'WrongPassword@1',
    );
    expect(badLogin.success, isFalse);

    final okLogin = await auth.login(
      email: 'pranika@example.com',
      password: 'Strong@123',
    );
    expect(okLogin.success, isTrue);
    expect(auth.currentUser?.name, 'Pranika');
  });
}
