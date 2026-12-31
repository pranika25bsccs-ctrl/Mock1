import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/seed_activities.dart';
import '../models/activity.dart';
import '../providers/weekend_controller.dart';
import '../services/balanced_scheduler.dart';
import '../services/time_manager.dart';
import '../theme/app_theme.dart';
import '../utils/weekend_utils.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/custom_activity_sheet.dart';
import '../widgets/pastel_pressable.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({
    super.key,
    required this.controller,
    required this.initialDay,
  });

  final WeekendController controller;
  final WeekendDay? initialDay;

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  WeekendDay _selectedDay = WeekendDay.saturday;

  @override
  void initState() {
    super.initState();
    if (widget.initialDay != null) {
      _selectedDay = widget.initialDay!;
    }
  }

  @override
  void didUpdateWidget(covariant PlannerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDay != null &&
        widget.initialDay != oldWidget.initialDay) {
      setState(() => _selectedDay = widget.initialDay!);
    }
  }

  void _openCustomSheet() {
    showCustomActivitySheet(
      context: context,
      initialDay: _selectedDay,
      onSave: ({
        required title,
        required category,
        required day,
        required slot,
        required durationMinutes,
        required estimatedCost,
        required description,
        required timing,
        required priority,
        required notes,
      }) {
        widget.controller.addCustomPlan(
          title: title,
          category: category,
          day: day,
          slot: slot,
          durationMinutes: durationMinutes,
          estimatedCost: estimatedCost,
          description: description,
          timing: timing,
          priority: priority,
          notes: notes,
        );
        setState(() => _selectedDay = day);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added "$title" to ${day.label}')),
        );
      },
    );
  }

  void _confirmTemplate(WeekendTemplate template) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          title: Text('Use "${template.title}"?'),
          content: Text(
            'This replaces your current weekend schedule with ${template.slots.length} curated activities.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                widget.controller.applyTemplate(template);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Loaded "${template.title}" weekend plan'),
                  ),
                );
              },
              child: const Text('Apply'),
            ),
          ],
        );
      },
    );
  }

  void _removeWithUndo(PlannedItem item) {
    final originalIndex = widget.controller.plans.indexOf(item);
    widget.controller.removePlan(item.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${item.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            textColor: context.pastel.butter,
            onPressed: () => widget.controller.restorePlan(item, originalIndex),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    final theme = Theme.of(context);
    final dayItems = widget.controller.itemsForDay(_selectedDay);
    final dayCost =
        dayItems.fold<int>(0, (sum, item) => sum + item.estimatedCost);
    final dayMinutes =
        dayItems.fold<int>(0, (sum, item) => sum + item.durationMinutes);
    final dayCompleted = dayItems.where((i) => i.isCompleted).length;
    final dayProgress = dayItems.isEmpty ? 0.0 : dayCompleted / dayItems.length;
    final balance = BalancedScheduler.evaluateDay(_selectedDay, dayItems);
    final timeSummary = TimeManager.summarizeDay(dayItems);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 76),
        child: FloatingActionButton.extended(
          onPressed: _openCustomSheet,
          backgroundColor: pastel.lavender,
          foregroundColor: theme.brightness == Brightness.dark
              ? const Color(0xFF1A1432)
              : Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add plan'),
        ),
      ),
      body: SafeArea(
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
                        'Your planner',
                        style: AppTheme.displayStyle(
                          fontSize: 28,
                          color: pastel.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Shape a calm Saturday & unhurried Sunday.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      _DaySegmentedPill(
                        selectedDay: _selectedDay,
                        satCount: widget.controller
                            .itemsForDay(WeekendDay.saturday)
                            .length,
                        sunCount: widget.controller
                            .itemsForDay(WeekendDay.sunday)
                            .length,
                        onSelect: (day) {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedDay = day);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: SliverToBoxAdapter(
                child: AnimatedEntrance(
                  delay: const Duration(milliseconds: 70),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: _selectedDay == WeekendDay.saturday
                          ? pastel.lavenderSoft
                          : pastel.mintSoft,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: <Widget>[
                        SizedBox(
                          width: 58,
                          height: 58,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: dayProgress),
                            duration: const Duration(milliseconds: 520),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) {
                              final color = _selectedDay == WeekendDay.saturday
                                  ? pastel.lavender
                                  : pastel.mint;
                              return Stack(
                                fit: StackFit.expand,
                                children: <Widget>[
                                  CircularProgressIndicator(
                                    value: value,
                                    strokeWidth: 6,
                                    backgroundColor: theme.colorScheme.surface
                                        .withValues(alpha: 0.65),
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(color),
                                    strokeCap: StrokeCap.round,
                                  ),
                                  Center(
                                    child: Text(
                                      '${(value * 100).round()}%',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: pastel.ink,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                '${_selectedDay.label} snapshot',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: pastel.ink,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${WeekendUtils.formatDuration(dayMinutes)} · ${WeekendUtils.formatCost(dayCost)} · $dayCompleted/${dayItems.length} done',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: pastel.ink.withValues(alpha: 0.72),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Free: ${WeekendUtils.formatDuration(timeSummary.freeMinutes)} · Breaks: ${timeSummary.breakMinutes}m'
                                '${timeSummary.overlapCount > 0 ? ' · ${timeSummary.overlapCount} overlap' : ''}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: timeSummary.overlapCount > 0
                                      ? pastel.rose
                                      : pastel.ink.withValues(alpha: 0.78),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      balance.isOvercrowded
                                          ? 'Day looks crowded — consider trimming'
                                          : 'Uncrowded · ${balance.coveredPillars.length}/5 life pillars',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: balance.isOvercrowded
                                            ? pastel.rose
                                            : pastel.ink,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      widget.controller.applyBalancedSchedule();
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Applied 5-pillar balanced weekend',
                                          ),
                                        ),
                                      );
                                    },
                                    style: TextButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    child: const Text('Auto-balance'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'Quick templates',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 86,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: SeedActivities.templates.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final template = SeedActivities.templates[index];
                    final accent = template.category.accent(pastel);
                    final bg = template.category.softBg(pastel);
                    return PastelPressable(
                      onTap: () => _confirmTemplate(template),
                      child: Container(
                        width: 215,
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
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                template.category.icon,
                                color: accent,
                                size: 21,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    template.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    template.tagline,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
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
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 160),
              sliver: SliverToBoxAdapter(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: Curves.easeOutCubic,
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.04),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: Column(
                    key: ValueKey<WeekendDay>(_selectedDay),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: TimeSlot.values.map((slot) {
                      final slotItems = widget.controller
                          .itemsForDayAndSlot(_selectedDay, slot);
                      final accent = slot.accent(pastel);
                      final bg = slot.softBg(pastel);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: bg,
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Icon(
                                    slot.icon,
                                    size: 18,
                                    color: accent,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  slot.label,
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  slot.window,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            if (slotItems.isEmpty)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: theme.colorScheme.outlineVariant,
                                  ),
                                ),
                                child: Text(
                                  'Open space — enjoy a slow moment or tap + Add plan.',
                                  style: theme.textTheme.bodySmall,
                                ),
                              )
                            else
                              ...slotItems.map((item) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _PlanTile(
                                    item: item,
                                    onToggle: () {
                                      HapticFeedback.selectionClick();
                                      widget.controller.toggleComplete(item.id);
                                    },
                                    onDelete: () => _removeWithUndo(item),
                                  ),
                                );
                              }),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DaySegmentedPill extends StatelessWidget {
  const _DaySegmentedPill({
    required this.selectedDay,
    required this.satCount,
    required this.sunCount,
    required this.onSelect,
  });

  final WeekendDay selectedDay;
  final int satCount;
  final int sunCount;
  final ValueChanged<WeekendDay> onSelect;

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: WeekendDay.values.map((day) {
          final selected = day == selectedDay;
          final count = day == WeekendDay.saturday ? satCount : sunCount;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelect(day),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: selected
                      ? (day == WeekendDay.saturday
                          ? pastel.lavenderSoft
                          : pastel.mintSoft)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      day.label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: selected
                            ? (day == WeekendDay.saturday
                                ? pastel.lavender
                                : pastel.mint)
                            : pastel.mutedInk,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? theme.colorScheme.surface
                            : theme.colorScheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$count',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: pastel.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.item,
    required this.onToggle,
    required this.onDelete,
  });

  final PlannedItem item;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    final theme = Theme.of(context);
    final accent = item.category.accent(pastel);
    final softBg = item.category.softBg(pastel);

    return Dismissible(
      key: ValueKey<String>(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: pastel.roseSoft,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Icon(Icons.delete_outline_rounded, color: pastel.rose),
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 220),
        opacity: item.isCompleted ? 0.68 : 1.0,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: item.isCompleted
                  ? pastel.mint.withValues(alpha: 0.4)
                  : theme.colorScheme.outlineVariant,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: pastel.cardShadow,
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              GestureDetector(
                onTap: onToggle,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 26,
                  height: 26,
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    color: item.isCompleted ? pastel.mint : softBg,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: item.isCompleted ? pastel.mint : accent,
                      width: 1.6,
                    ),
                  ),
                  child: item.isCompleted
                      ? const Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: Colors.white,
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        decoration: item.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          item.category.label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: item.priority.softBg(pastel),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${item.priority.label} priority',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: item.priority.accent(pastel),
                              fontWeight: FontWeight.w700,
                              fontSize: 10.5,
                            ),
                          ),
                        ),
                        if (item.timing.isNotEmpty)
                          Text(
                            '· ${item.timing}',
                            style: theme.textTheme.bodySmall,
                          ),
                        Text(
                          '· ${WeekendUtils.formatDuration(item.durationMinutes)}',
                          style: theme.textTheme.bodySmall,
                        ),
                        Text(
                          '· ${WeekendUtils.formatCost(item.estimatedCost)}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    if (item.description.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 5),
                      Text(
                        item.description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: pastel.ink.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                    if (item.notes.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(
                        item.notes,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: pastel.mutedInk,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remove plan',
                onPressed: onDelete,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: pastel.mutedInk,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
