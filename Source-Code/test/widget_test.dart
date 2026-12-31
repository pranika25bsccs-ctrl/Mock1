import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/data/seed_activities.dart';
import 'package:rainwater_calculator/models/activity.dart';
import 'package:rainwater_calculator/providers/weekend_controller.dart';

void main() {
  testWidgets('WeekendWise home renders branding and key actions',
      (tester) async {
    final controller = WeekendController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(WeekendWiseApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('WeekendWise'), findsOneWidget);
    expect(find.text('Weekend weather'), findsOneWidget);
    expect(find.text('My planner'), findsOneWidget);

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
    expect(find.text('Surprise me'), findsOneWidget);

  });

  testWidgets('Navigation switches across Explore, Planner, and Saved',
      (tester) async {
    final controller = WeekendController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(WeekendWiseApp(controller: controller));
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
  });
}
