import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/activity.dart';
import '../theme/app_theme.dart';
import '../utils/weekend_utils.dart';

Future<void> showAddToPlanSheet({
  required BuildContext context,
  required ActivityModel activity,
  required void Function(WeekendDay day, TimeSlot slot, String notes) onConfirm,
  WeekendDay initialDay = WeekendDay.saturday,
  TimeSlot initialSlot = TimeSlot.afternoon,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => _AddToPlanSheet(
      activity: activity,
      initialDay: initialDay,
      initialSlot: initialSlot,
      onConfirm: (day, slot, notes) {
        Navigator.of(sheetContext).pop();
        onConfirm(day, slot, notes);
      },
    ),
  );
}

class _AddToPlanSheet extends StatefulWidget {
  const _AddToPlanSheet({
    required this.activity,
    required this.initialDay,
    required this.initialSlot,
    required this.onConfirm,
  });

  final ActivityModel activity;
  final WeekendDay initialDay;
  final TimeSlot initialSlot;
  final void Function(WeekendDay day, TimeSlot slot, String notes) onConfirm;

  @override
  State<_AddToPlanSheet> createState() => _AddToPlanSheetState();
}

class _AddToPlanSheetState extends State<_AddToPlanSheet> {
  late WeekendDay _selectedDay = widget.initialDay;
  late TimeSlot _selectedSlot = widget.initialSlot;
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    final theme = Theme.of(context);
    final activity = widget.activity;
    final accent = activity.category.accent(pastel);
    final softBg = activity.category.softBg(pastel);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(22, 4, 22, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: softBg,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(activity.category.icon, color: accent, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        activity.title,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${WeekendUtils.formatDuration(activity.durationMinutes)} · ${WeekendUtils.formatCost(activity.estimatedCost)} · ${activity.energyLabel}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(activity.description, style: theme.textTheme.bodyMedium),
            if (activity.tip.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: pastel.butterSoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 16,
                      color: pastel.butter,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        activity.tip,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: pastel.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            Text('Pick a day', style: theme.textTheme.titleSmall),
            const SizedBox(height: 10),
            Row(
              children: WeekendDay.values.map((day) {
                final selected = day == _selectedDay;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: day == WeekendDay.saturday ? 10 : 0,
                    ),
                    child: _ChoiceTile(
                      selected: selected,
                      accent: pastel.lavender,
                      softBg: pastel.lavenderSoft,
                      label: day.label,
                      icon: day == WeekendDay.saturday
                          ? Icons.wb_twilight_rounded
                          : Icons.spa_rounded,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedDay = day);
                      },
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Text('Choose a time slot', style: theme.textTheme.titleSmall),
            const SizedBox(height: 10),
            Row(
              children: TimeSlot.values.map((slot) {
                final selected = slot == _selectedSlot;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: slot != TimeSlot.evening ? 8 : 0,
                    ),
                    child: _ChoiceTile(
                      selected: selected,
                      accent: slot.accent(pastel),
                      softBg: slot.softBg(pastel),
                      label: slot.label,
                      icon: slot.icon,
                      compact: true,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedSlot = slot);
                      },
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _notesController,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Little note (optional)',
                hintText: 'Bring snacks, invite Maya, book table...',
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  widget.onConfirm(
                    _selectedDay,
                    _selectedSlot,
                    _notesController.text,
                  );
                },
                icon: const Icon(Icons.calendar_today_rounded, size: 18),
                label: Text(
                  'Add to ${_selectedDay.label} ${_selectedSlot.label}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.selected,
    required this.accent,
    required this.softBg,
    required this.label,
    required this.icon,
    required this.onTap,
    this.compact = false,
  });

  final bool selected;
  final Color accent;
  final Color softBg;
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 14,
          vertical: compact ? 12 : 13,
        ),
        decoration: BoxDecoration(
          color: selected ? softBg : theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? accent : theme.colorScheme.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: compact
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    icon,
                    size: 19,
                    color: selected ? accent : theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: selected ? accent : theme.colorScheme.onSurface,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    icon,
                    size: 18,
                    color: selected ? accent : theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: selected ? accent : theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
