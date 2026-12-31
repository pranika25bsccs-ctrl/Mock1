import 'package:material_ui/material_ui.dart';

import '../data/seed_activities.dart';
import '../models/activity.dart';
import '../providers/weekend_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/activity_card.dart';
import '../widgets/add_to_plan_sheet.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/pastel_pressable.dart';
import '../widgets/surprise_me_dialog.dart';

enum _VibeFilter { all, free, indoor, outdoor, friends }

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.controller,
    required this.initialCategory,
    required this.onJumpToPlanner,
  });

  final WeekendController controller;
  final ActivityCategory? initialCategory;
  final ValueChanged<WeekendDay> onJumpToPlanner;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  ActivityCategory? _selectedCategory;
  _VibeFilter _vibeFilter = _VibeFilter.all;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  @override
  void didUpdateWidget(covariant ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCategory != oldWidget.initialCategory) {
      setState(() => _selectedCategory = widget.initialCategory);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ActivityModel> get _filteredActivities {
    final query = _searchController.text.trim().toLowerCase();
    return SeedActivities.all.where((activity) {
      if (_selectedCategory != null && activity.category != _selectedCategory) {
        return false;
      }
      switch (_vibeFilter) {
        case _VibeFilter.all:
          break;
        case _VibeFilter.free:
          if (activity.estimatedCost > 0) return false;
        case _VibeFilter.indoor:
          if (!activity.isIndoor) return false;
        case _VibeFilter.outdoor:
          if (activity.isIndoor) return false;
        case _VibeFilter.friends:
          if (!activity.groupFriendly) return false;
      }
      if (query.isNotEmpty) {
        final haystack =
            '${activity.title} ${activity.subtitle} ${activity.description} ${activity.category.label}'
                .toLowerCase();
        return haystack.contains(query);
      }
      return true;
    }).toList();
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
            content: Text('Scheduled "${activity.title}" for ${day.label}'),
            action: SnackBarAction(
              label: 'Open',
              textColor: context.pastel.butter,
              onPressed: () => widget.onJumpToPlanner(day),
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
    final results = _filteredActivities;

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
                      'Explore ideas',
                      style: AppTheme.displayStyle(
                        fontSize: 28,
                        color: pastel.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Handpicked cozy, creative & sunlit plans.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Search picnic, matcha, books...',
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: pastel.lavender,
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                tooltip: 'Clear search',
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.close_rounded, size: 19),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.only(top: 14),
            sliver: SliverToBoxAdapter(
              child: SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: <Widget>[
                    _CategoryPill(
                      label: 'All moods',
                      icon: Icons.auto_awesome_rounded,
                      selected: _selectedCategory == null,
                      accent: pastel.lavender,
                      softBg: pastel.lavenderSoft,
                      onTap: () => setState(() => _selectedCategory = null),
                    ),
                    ...ActivityCategory.values.map((category) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: _CategoryPill(
                          label: category.label,
                          icon: category.icon,
                          selected: _selectedCategory == category,
                          accent: category.accent(pastel),
                          softBg: category.softBg(pastel),
                          onTap: () => setState(() {
                            _selectedCategory = _selectedCategory == category
                                ? null
                                : category;
                          }),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  _VibeChip(
                    label: 'All vibes',
                    selected: _vibeFilter == _VibeFilter.all,
                    onTap: () => setState(() => _vibeFilter = _VibeFilter.all),
                  ),
                  _VibeChip(
                    label: 'Free only',
                    selected: _vibeFilter == _VibeFilter.free,
                    onTap: () => setState(() => _vibeFilter = _VibeFilter.free),
                  ),
                  _VibeChip(
                    label: 'Indoors',
                    selected: _vibeFilter == _VibeFilter.indoor,
                    onTap: () =>
                        setState(() => _vibeFilter = _VibeFilter.indoor),
                  ),
                  _VibeChip(
                    label: 'Outdoors',
                    selected: _vibeFilter == _VibeFilter.outdoor,
                    onTap: () =>
                        setState(() => _vibeFilter = _VibeFilter.outdoor),
                  ),
                  _VibeChip(
                    label: 'With friends',
                    selected: _vibeFilter == _VibeFilter.friends,
                    onTap: () =>
                        setState(() => _vibeFilter = _VibeFilter.friends),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverToBoxAdapter(
              child: PastelPressable(
                onTap: () => showSurpriseMeDialog(
                  context: context,
                  onPick: _openAddSheet,
                ),
                haptic: true,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[pastel.butterSoft, pastel.roseSoft],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: pastel.butter.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface.withValues(
                            alpha: 0.85,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.casino_rounded,
                          color: pastel.rose,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Can’t decide?',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: pastel.ink,
                              ),
                            ),
                            Text(
                              'Tap for a surprise weekend idea',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: pastel.ink.withValues(alpha: 0.72),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 15,
                        color: pastel.ink.withValues(alpha: 0.65),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Text(
                '${results.length} ${results.length == 1 ? 'idea' : 'ideas'} ready',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          if (results.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 108),
              sliver: SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Column(
                    children: <Widget>[
                      Icon(
                        Icons.search_off_rounded,
                        size: 38,
                        color: pastel.lavender,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No matching ideas yet',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Try clearing a mood or vibe filter.',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _selectedCategory = null;
                            _vibeFilter = _VibeFilter.all;
                          });
                        },
                        child: const Text('Reset filters'),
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
                itemCount: results.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final activity = results[index];
                  return AnimatedEntrance(
                    key: ValueKey<String>(
                      '${activity.id}-${_selectedCategory?.name ?? 'all'}-${_vibeFilter.name}',
                    ),
                    delay: Duration(milliseconds: (index * 45).clamp(0, 280)),
                    child: ActivityCard(
                      activity: activity,
                      isFavorite: widget.controller.isFavorite(activity.id),
                      isPlanned: widget.controller.isActivityPlanned(activity.id),
                      onToggleFavorite: () =>
                          widget.controller.toggleFavorite(activity.id),
                      onAddToPlan: () => _openAddSheet(activity),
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

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.accent,
    required this.softBg,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color accent;
  final Color softBg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? accent : softBg,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              icon,
              size: 16,
              color: selected ? Colors.white : accent,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: selected ? Colors.white : context.pastel.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VibeChip extends StatelessWidget {
  const _VibeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? pastel.lavenderSoft
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? pastel.lavender
                : theme.colorScheme.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: selected ? pastel.lavender : pastel.mutedInk,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
