import 'package:material_ui/material_ui.dart';

import '../data/seed_activities.dart';
import '../models/activity.dart';
import '../providers/weekend_controller.dart';
import '../services/mood_recommender.dart';
import '../theme/app_theme.dart';
import '../utils/weekend_utils.dart';
import '../widgets/add_to_plan_sheet.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/pastel_pressable.dart';
import '../widgets/surprise_me_dialog.dart';
import 'relaxation_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenPlanner,
    required this.onOpenExplore,
  });

  final WeekendController controller;
  final ValueChanged<WeekendDay?> onOpenPlanner;
  final ValueChanged<ActivityCategory?> onOpenExplore;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final PageController _featuredController;
  late final AnimationController _ambientController;
  int _featuredIndex = 0;
  UserMood _selectedMood = UserMood.happy;

  @override
  void initState() {
    super.initState();
    _featuredController = PageController(viewportFraction: 0.86);
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _featuredController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  void _openAddSheet(ActivityModel activity) {
    showAddToPlanSheet(
      context: context,
      activity: activity,
      onConfirm: (day, slot, notes) {
        widget.controller.addActivityToPlan(
          activity: activity,
          day: day,
          slot: slot,
          notes: notes,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Added "${activity.title}" to ${day.label} ${slot.label}',
            ),
            action: SnackBarAction(
              label: 'View',
              textColor: context.pastel.butter,
              onPressed: () => widget.onOpenPlanner(day),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    final theme = Theme.of(context);
    final now = DateTime.now();
    final featured =
        SeedActivities.all.where((a) => a.isFeatured).toList(growable: false);
    final upcoming = widget.controller.plans.take(3).toList(growable: false);
    final countdown = WeekendUtils.weekendCountdownLabel(now);
    final greeting = WeekendUtils.greetingForHour(now.hour);
    final overBudget =
        widget.controller.totalPlannedCost > widget.controller.budgetGoal;

    return SafeArea(
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: <Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverToBoxAdapter(
              child: AnimatedEntrance(
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            WeekendUtils.shortDayLabel(now).toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: pastel.lavender,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '$greeting ✨',
                            style: AppTheme.displayStyle(
                              fontSize: 28,
                              color: pastel.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PastelPressable(
                      onTap: widget.controller.toggleThemeMode,
                      haptic: true,
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: pastel.cardShadow,
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 260),
                          transitionBuilder: (child, anim) => RotationTransition(
                            turns: Tween<double>(begin: 0.75, end: 1)
                                .animate(anim),
                            child: FadeTransition(opacity: anim, child: child),
                          ),
                          child: Icon(
                            widget.controller.isDarkMode
                                ? Icons.light_mode_rounded
                                : Icons.dark_mode_rounded,
                            key: ValueKey<bool>(widget.controller.isDarkMode),
                            color: pastel.lavender,
                            size: 21,
                          ),
                        ),
                      ),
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
                delay: const Duration(milliseconds: 70),
                child: _PastelHeroBanner(
                  ambientController: _ambientController,
                  countdownText: countdown,
                  planCount: widget.controller.plans.length,
                  onPlanTap: () => widget.onOpenPlanner(null),
                  onSurpriseTap: () => showSurpriseMeDialog(
                    context: context,
                    onPick: _openAddSheet,
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            sliver: SliverToBoxAdapter(
              child: AnimatedEntrance(
                delay: const Duration(milliseconds: 140),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: _SnapshotCard(
                        icon: Icons.account_balance_wallet_rounded,
                        accent: overBudget ? pastel.rose : pastel.peach,
                        softBg: overBudget ? pastel.roseSoft : pastel.peachSoft,
                        label: 'Planned budget',
                        value: WeekendUtils.formatCost(
                          widget.controller.totalPlannedCost,
                        ),
                        caption:
                            'of ₹${widget.controller.budgetGoal} goal',
                        progress: widget.controller.budgetRatio,
                        onTap: () => widget.onOpenPlanner(null),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SnapshotCard(
                        icon: Icons.schedule_rounded,
                        accent: pastel.mint,
                        softBg: pastel.mintSoft,
                        label: 'Weekend flow',
                        value: WeekendUtils.formatDuration(
                          widget.controller.totalPlannedMinutes,
                        ),
                        caption:
                            '${widget.controller.completedCount}/${widget.controller.plans.length} done',
                        progress: widget.controller.completionProgress,
                        onTap: () => widget.onOpenPlanner(null),
                      ),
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
                delay: const Duration(milliseconds: 165),
                child: _WeekendWeatherCard(
                  onExploreOutdoor: () =>
                      widget.onOpenExplore(ActivityCategory.outdoor),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Text(
                'How are you feeling?',
                style: theme.textTheme.titleLarge,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: UserMood.values.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final mood = UserMood.values[index];
                  final selected = mood == _selectedMood;
                  return ChoiceChip(
                    label: Text('${mood.emoji} ${mood.label}'),
                    selected: selected,
                    selectedColor: pastel.lavenderSoft,
                    onSelected: (_) => setState(() => _selectedMood = mood),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Column(
                children: MoodRecommender.recommendFor(_selectedMood)
                    .map(
                      (activity) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: PastelPressable(
                          onTap: () => _openAddSheet(activity),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: activity.category.softBg(pastel),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  activity.category.icon,
                                  color: activity.category.accent(pastel),
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    activity.title,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                ),
                                Text(
                                  WeekendUtils.formatDuration(
                                    activity.durationMinutes,
                                  ),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Saturday & Sunday plans',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  TextButton(
                    onPressed: () => widget.onOpenPlanner(null),
                    child: const Text('Full planner'),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: _DayPlanPreviewCard(
                      day: WeekendDay.saturday,
                      items: widget.controller.itemsForDay(WeekendDay.saturday),
                      accent: pastel.lavender,
                      softBg: pastel.lavenderSoft,
                      onTap: () => widget.onOpenPlanner(WeekendDay.saturday),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DayPlanPreviewCard(
                      day: WeekendDay.sunday,
                      items: widget.controller.itemsForDay(WeekendDay.sunday),
                      accent: pastel.mint,
                      softBg: pastel.mintSoft,
                      onTap: () => widget.onOpenPlanner(WeekendDay.sunday),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Relaxation suggestions',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              RelaxationScreen(controller: widget.controller),
                        ),
                      );
                    },
                    child: const Text('More calm'),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 118,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: SeedActivities.all
                    .where((a) => a.energyLevel == 1)
                    .length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final calmList = SeedActivities.all
                      .where((a) => a.energyLevel == 1)
                      .toList(growable: false);
                  final item = calmList[index];
                  return _RelaxationCard(
                    activity: item,
                    onTap: () => _openAddSheet(item),
                  );
                },
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
            sliver: SliverToBoxAdapter(
              child: AnimatedEntrance(
                delay: const Duration(milliseconds: 190),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text('Pick a mood', style: theme.textTheme.titleLarge),
                    TextButton(
                      onPressed: () => widget.onOpenExplore(null),
                      child: const Text('See all'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: AnimatedEntrance(
              delay: const Duration(milliseconds: 220),
              child: SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: ActivityCategory.values.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final category = ActivityCategory.values[index];
                    final accent = category.accent(pastel);
                    final bg = category.softBg(pastel);
                    return PastelPressable(
                      onTap: () => widget.onOpenExplore(category),
                      haptic: true,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(category.icon, size: 18, color: accent),
                            const SizedBox(width: 7),
                            Text(
                              category.label,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: pastel.ink,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
            sliver: SliverToBoxAdapter(
              child: AnimatedEntrance(
                delay: const Duration(milliseconds: 260),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text('Curated for you', style: theme.textTheme.titleLarge),
                    Row(
                      children: List<Widget>.generate(featured.length, (i) {
                        final active = i == _featuredIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.only(left: 5),
                          width: active ? 18 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: active
                                ? pastel.lavender
                                : pastel.lavender.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: AnimatedEntrance(
              delay: const Duration(milliseconds: 300),
              child: SizedBox(
                height: 196,
                child: PageView.builder(
                  controller: _featuredController,
                  padEnds: false,
                  physics: const BouncingScrollPhysics(),
                  itemCount: featured.length,
                  onPageChanged: (i) => setState(() => _featuredIndex = i),
                  itemBuilder: (context, index) {
                    final item = featured[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        left: index == 0 ? 20 : 6,
                        right: index == featured.length - 1 ? 20 : 6,
                        bottom: 10,
                      ),
                      child: _FeaturedCard(
                        activity: item,
                        isFavorite: widget.controller.isFavorite(item.id),
                        onToggleFavorite: () =>
                            widget.controller.toggleFavorite(item.id),
                        onTap: () => _openAddSheet(item),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text('Up next', style: theme.textTheme.titleLarge),
                  TextButton(
                    onPressed: () => widget.onOpenPlanner(null),
                    child: const Text('Open planner'),
                  ),
                ],
              ),
            ),
          ),
          if (upcoming.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 108),
              sliver: SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: pastel.lavenderSoft,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.event_note_rounded,
                          color: pastel.lavender,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Your weekend canvas is wide open. Explore ideas to start planning!',
                          style: theme.textTheme.bodyMedium,
                        ),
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
                itemCount: upcoming.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final plan = upcoming[index];
                  final accent = plan.category.accent(pastel);
                  final softBg = plan.category.softBg(pastel);
                  return PastelPressable(
                    onTap: () => widget.onOpenPlanner(plan.day),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: softBg,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              plan.category.icon,
                              color: accent,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  plan.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    decoration: plan.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${plan.day.label} · ${plan.slot.label} · ${WeekendUtils.formatDuration(plan.durationMinutes)}',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              WeekendUtils.formatCost(plan.estimatedCost),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: pastel.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _PastelHeroBanner extends StatelessWidget {
  const _PastelHeroBanner({
    required this.ambientController,
    required this.countdownText,
    required this.planCount,
    required this.onPlanTap,
    required this.onSurpriseTap,
  });

  final AnimationController ambientController;
  final String countdownText;
  final int planCount;
  final VoidCallback onPlanTap;
  final VoidCallback onSurpriseTap;

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: ambientController,
      builder: (context, child) {
        final t = ambientController.value;
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: LinearGradient(
              begin: Alignment(-1.0 + (t * 0.4), -1.0),
              end: Alignment(1.0, 1.0 - (t * 0.4)),
              colors: pastel.heroGradient,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: pastel.lavender.withValues(alpha: isDark ? 0.25 : 0.22),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Stack(
            children: <Widget>[
              Positioned(
                top: -26 + (t * 10),
                right: -18 - (t * 8),
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: isDark ? 0.08 : 0.38),
                  ),
                ),
              ),
              Positioned(
                bottom: -36 - (t * 6),
                left: -20 + (t * 10),
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: isDark ? 0.06 : 0.3),
                  ),
                ),
              ),
              child!,
            ],
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: isDark ? 0.16 : 0.72),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 14,
                    color: pastel.lavender,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    countdownText,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: pastel.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'WeekendWise',
              style: AppTheme.displayStyle(
                fontSize: 30,
                color: pastel.ink,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Craft soft, memorable weekends with $planCount ${planCount == 1 ? 'activity' : 'activities'} lined up.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: pastel.ink.withValues(alpha: 0.78),
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                FilledButton.icon(
                  onPressed: onPlanTap,
                  style: FilledButton.styleFrom(
                    backgroundColor: isDark ? pastel.lavender : pastel.ink,
                    foregroundColor: isDark ? const Color(0xFF1A1432) : Colors.white,
                  ),
                  icon: const Icon(Icons.calendar_view_day_rounded, size: 18),
                  label: const Text('My planner'),
                ),
                FilledButton.tonalIcon(
                  onPressed: onSurpriseTap,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white.withValues(
                      alpha: isDark ? 0.16 : 0.82,
                    ),
                    foregroundColor: pastel.ink,
                  ),
                  icon: const Icon(Icons.casino_rounded, size: 18),
                  label: const Text('Surprise me'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SnapshotCard extends StatelessWidget {
  const _SnapshotCard({
    required this.icon,
    required this.accent,
    required this.softBg,
    required this.label,
    required this.value,
    required this.caption,
    required this.progress,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final Color softBg;
  final String label;
  final String value;
  final String caption;
  final double progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    final theme = Theme.of(context);
    return PastelPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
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
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: softBg,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, color: accent, size: 18),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(fontSize: 21),
            ),
            const SizedBox(height: 2),
            Text(caption, style: theme.textTheme.bodySmall),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                children: <Widget>[
                  Container(height: 7, color: softBg),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.easeOutCubic,
                    builder: (context, val, _) {
                      return FractionallySizedBox(
                        widthFactor: val.clamp(0.0, 1.0),
                        child: Container(
                          height: 7,
                          decoration: BoxDecoration(
                            color: accent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({
    required this.activity,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onTap,
  });

  final ActivityModel activity;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    final theme = Theme.of(context);
    final accent = activity.category.accent(pastel);
    final softBg = activity.category.softBg(pastel);

    return PastelPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: softBg,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: accent.withValues(alpha: 0.2)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: accent.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(activity.category.icon, color: accent, size: 22),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    activity.category.label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: isFavorite ? 'Remove favorite' : 'Save favorite',
                  onPressed: onToggleFavorite,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: isFavorite ? pastel.rose : pastel.ink,
                    size: 21,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              activity.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.displayStyle(
                fontSize: 21,
                color: pastel.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              activity.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: pastel.ink.withValues(alpha: 0.72),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Icon(
                  Icons.schedule_rounded,
                  size: 14,
                  color: pastel.ink.withValues(alpha: 0.72),
                ),
                const SizedBox(width: 4),
                Text(
                  WeekendUtils.formatDuration(activity.durationMinutes),
                  style: theme.textTheme.labelSmall?.copyWith(color: pastel.ink),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.payments_outlined,
                  size: 14,
                  color: pastel.ink.withValues(alpha: 0.72),
                ),
                const SizedBox(width: 4),
                Text(
                  WeekendUtils.formatCost(activity.estimatedCost),
                  style: theme.textTheme.labelSmall?.copyWith(color: pastel.ink),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '+ Plan',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekendWeatherCard extends StatelessWidget {
  const _WeekendWeatherCard({required this.onExploreOutdoor});

  final VoidCallback onExploreOutdoor;

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    final theme = Theme.of(context);
    return PastelPressable(
      onTap: onExploreOutdoor,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[pastel.skySoft, pastel.butterSoft],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: pastel.sky.withValues(alpha: 0.22)),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.wb_sunny_rounded,
                color: pastel.butter,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Weekend weather',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: pastel.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Sat 26°C Sunny · Sun 24°C Soft Breeze',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: pastel.ink.withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.park_rounded,
              color: pastel.mint,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _DayPlanPreviewCard extends StatelessWidget {
  const _DayPlanPreviewCard({
    required this.day,
    required this.items,
    required this.accent,
    required this.softBg,
    required this.onTap,
  });

  final WeekendDay day;
  final List<PlannedItem> items;
  final Color accent;
  final Color softBg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    final theme = Theme.of(context);
    return PastelPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: theme.colorScheme.outlineVariant),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: pastel.cardShadow,
              blurRadius: 14,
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: softBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    day.shortLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '${items.length} ${items.length == 1 ? 'plan' : 'plans'}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (items.isEmpty)
              Text(
                'Open & unhurried',
                style: theme.textTheme.bodySmall,
              )
            else
              ...items.take(2).map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: pastel.ink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _RelaxationCard extends StatelessWidget {
  const _RelaxationCard({
    required this.activity,
    required this.onTap,
  });

  final ActivityModel activity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    final theme = Theme.of(context);
    final accent = activity.category.accent(pastel);
    final softBg = activity.category.softBg(pastel);
    return PastelPressable(
      onTap: onTap,
      child: Container(
        width: 210,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: softBg,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: accent.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(activity.category.icon, size: 18, color: accent),
                const SizedBox(width: 6),
                Text(
                  WeekendUtils.formatDuration(activity.durationMinutes),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Icon(Icons.add_circle_outline_rounded, size: 18, color: accent),
              ],
            ),
            const Spacer(),
            Text(
              activity.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                color: pastel.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              activity.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: pastel.ink.withValues(alpha: 0.72),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
