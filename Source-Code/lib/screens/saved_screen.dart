import 'package:material_ui/material_ui.dart';

import '../models/activity.dart';
import '../providers/weekend_controller.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/weekend_utils.dart';
import '../widgets/activity_card.dart';
import '../widgets/add_to_plan_sheet.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/balance_bars.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({
    super.key,
    required this.controller,
    required this.authController,
    required this.onJumpToExplore,
    required this.onJumpToPlanner,
  });

  final WeekendController controller;
  final AuthController authController;
  final VoidCallback onJumpToExplore;
  final ValueChanged<WeekendDay> onJumpToPlanner;

  void _confirmReset(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        title: const Text('Reset sample weekend?'),
        content: const Text(
          'This restores the default curated plans, favorites, and ₹2,500 budget goal.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              controller.resetSampleData();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sample weekend restored')),
              );
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    final theme = Theme.of(context);
    final favorites = controller.favoriteActivities;
    final overBudget = controller.totalPlannedCost > controller.budgetGoal;

    return SafeArea(
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: <Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverToBoxAdapter(
              child: AnimatedEntrance(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Saved & balance',
                      style: AppTheme.displayStyle(
                        fontSize: 28,
                        color: pastel.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your favorite ideas, mood mix & soft preferences.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            sliver: SliverToBoxAdapter(
              child: AnimatedEntrance(
                delay: const Duration(milliseconds: 60),
                child: WeekendBalanceBars(counts: controller.categoryCounts),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            sliver: SliverToBoxAdapter(
              child: AnimatedEntrance(
                delay: const Duration(milliseconds: 120),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: pastel.cardShadow,
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: overBudget
                                  ? pastel.roseSoft
                                  : pastel.peachSoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.savings_rounded,
                              color: overBudget ? pastel.rose : pastel.peach,
                              size: 19,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Budget goal',
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  'Currently ${WeekendUtils.formatCost(controller.totalPlannedCost)} planned',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: overBudget
                                        ? pastel.rose
                                        : pastel.mutedInk,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '₹${controller.budgetGoal}',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: pastel.lavender,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Slider(
                        value: controller.budgetGoal.toDouble(),
                        min: 500,
                        max: 10000,
                        divisions: 19,
                        onChanged: (value) =>
                            controller.setBudgetGoal(value.round()),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            sliver: SliverToBoxAdapter(
              child: AnimatedEntrance(
                delay: const Duration(milliseconds: 170),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Column(
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: pastel.lavenderSoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              controller.isDarkMode
                                  ? Icons.nights_stay_rounded
                                  : Icons.wb_sunny_rounded,
                              color: pastel.lavender,
                              size: 19,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Soft dark mode',
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  'Cozy twilight pastel palette',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: controller.isDarkMode,
                            onChanged: (_) => controller.toggleThemeMode(),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        children: <Widget>[
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: pastel.skySoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.restart_alt_rounded,
                              color: pastel.sky,
                              size: 19,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Sample weekend',
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  'Restore curated starter plans',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => _confirmReset(context),
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        children: <Widget>[
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: pastel.roseSoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.logout_rounded,
                              color: pastel.rose,
                              size: 19,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  authController.currentUser?.name ??
                                      'Weekend Explorer',
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  authController.currentUser?.email ??
                                      'Signed in',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: authController.logout,
                            child: Text(
                              'Logout',
                              style: TextStyle(color: pastel.rose),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'Saved favorites (${favorites.length})',
                    style: theme.textTheme.titleLarge,
                  ),
                  if (favorites.isNotEmpty)
                    TextButton(
                      onPressed: onJumpToExplore,
                      child: const Text('Find more'),
                    ),
                ],
              ),
            ),
          ),
          if (favorites.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 108),
              sliver: SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Column(
                    children: <Widget>[
                      Icon(
                        Icons.favorite_border_rounded,
                        size: 36,
                        color: pastel.rose,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No favorites saved yet',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap the heart on any idea in Explore to keep it close.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 14),
                      FilledButton.tonal(
                        onPressed: onJumpToExplore,
                        child: const Text('Browse ideas'),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 108),
              sliver: SliverList.separated(
                itemCount: favorites.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final activity = favorites[index];
                  return ActivityCard(
                    activity: activity,
                    compact: true,
                    isFavorite: true,
                    isPlanned: controller.isActivityPlanned(activity.id),
                    onToggleFavorite: () =>
                        controller.toggleFavorite(activity.id),
                    onAddToPlan: () {
                      showAddToPlanSheet(
                        context: context,
                        activity: activity,
                        onConfirm: (day, slot, notes) {
                          controller.addActivityToPlan(
                            activity: activity,
                            day: day,
                            slot: slot,
                            notes: notes,
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Added "${activity.title}" to ${day.label}',
                              ),
                              action: SnackBarAction(
                                label: 'View',
                                textColor: pastel.butter,
                                onPressed: () => onJumpToPlanner(day),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
