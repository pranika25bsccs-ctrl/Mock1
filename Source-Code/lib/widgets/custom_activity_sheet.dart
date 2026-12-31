import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/activity.dart';
import '../theme/app_theme.dart';
import '../utils/weekend_utils.dart';

Future<void> showCustomActivitySheet({
  required BuildContext context,
  required WeekendDay initialDay,
  required void Function({
    required String title,
    required ActivityCategory category,
    required WeekendDay day,
    required TimeSlot slot,
    required int durationMinutes,
    required int estimatedCost,
    required String description,
    required String timing,
    required PlanPriority priority,
    required String notes,
  }) onSave,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => _CustomActivitySheet(
      initialDay: initialDay,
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
        Navigator.of(sheetContext).pop();
        onSave(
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
      },
    ),
  );
}

class _CustomActivitySheet extends StatefulWidget {
  const _CustomActivitySheet({
    required this.initialDay,
    required this.onSave,
  });

  final WeekendDay initialDay;
  final void Function({
    required String title,
    required ActivityCategory category,
    required WeekendDay day,
    required TimeSlot slot,
    required int durationMinutes,
    required int estimatedCost,
    required String description,
    required String timing,
    required PlanPriority priority,
    required String notes,
  }) onSave;

  @override
  State<_CustomActivitySheet> createState() => _CustomActivitySheetState();
}

class _CustomActivitySheetState extends State<_CustomActivitySheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _timingController = TextEditingController();
  final TextEditingController _costController =
      TextEditingController(text: '0');
  final TextEditingController _notesController = TextEditingController();
  ActivityCategory _category = ActivityCategory.cozy;
  late WeekendDay _day = widget.initialDay;
  TimeSlot _slot = TimeSlot.morning;
  PlanPriority _priority = PlanPriority.medium;
  int _durationMinutes = 90;
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _timingController.dispose();
    _costController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Give your weekend plan a quick title');
      return;
    }
    final cost = int.tryParse(_costController.text.trim()) ?? 0;
    HapticFeedback.mediumImpact();
    widget.onSave(
      title: title,
      category: _category,
      day: _day,
      slot: _slot,
      durationMinutes: _durationMinutes,
      estimatedCost: cost.clamp(0, 50000),
      description: _descriptionController.text,
      timing: _timingController.text,
      priority: _priority,
      notes: _notesController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(22, 4, 22, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Create a custom plan',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Add anything personal to your weekend flow.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              decoration: InputDecoration(
                labelText: 'Activity title',
                hintText: 'Brunch with cousins, paint tote bag...',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'What will you do or bring?',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _timingController,
              decoration: const InputDecoration(
                labelText: 'Timing (e.g. 9:30 AM – 11:00 AM)',
                prefixIcon: Icon(Icons.access_time_rounded),
              ),
            ),
            const SizedBox(height: 16),
            Text('Priority', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<PlanPriority>(
              showSelectedIcon: false,
              segments: PlanPriority.values
                  .map(
                    (p) => ButtonSegment<PlanPriority>(
                      value: p,
                      label: Text(p.label),
                    ),
                  )
                  .toList(),
              selected: <PlanPriority>{_priority},
              onSelectionChanged: (s) => setState(() => _priority = s.first),
            ),
            const SizedBox(height: 16),
            Text('Mood category', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ActivityCategory.values.map((category) {
                final selected = category == _category;
                final accent = category.accent(pastel);
                final bg = category.softBg(pastel);
                return GestureDetector(
                  onTap: () => setState(() => _category = category),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? bg
                          : theme.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: selected
                            ? accent
                            : theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(category.icon, size: 15, color: accent),
                        const SizedBox(width: 6),
                        Text(
                          category.label,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: selected ? accent : pastel.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Day', style: theme.textTheme.titleSmall),
                      const SizedBox(height: 8),
                      SegmentedButton<WeekendDay>(
                        showSelectedIcon: false,
                        segments: const <ButtonSegment<WeekendDay>>[
                          ButtonSegment<WeekendDay>(
                            value: WeekendDay.saturday,
                            label: Text('Sat'),
                          ),
                          ButtonSegment<WeekendDay>(
                            value: WeekendDay.sunday,
                            label: Text('Sun'),
                          ),
                        ],
                        selected: <WeekendDay>{_day},
                        onSelectionChanged: (s) =>
                            setState(() => _day = s.first),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Estimated ₹', style: theme.textTheme.titleSmall),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _costController,
                        keyboardType: TextInputType.number,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          prefixText: '₹ ',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Time slot', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Row(
              children: TimeSlot.values.map((slot) {
                final selected = slot == _slot;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: slot != TimeSlot.evening ? 8 : 0,
                    ),
                    child: GestureDetector(
                      onTap: () => setState(() => _slot = slot),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: selected
                              ? slot.softBg(pastel)
                              : theme.colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: selected
                                ? slot.accent(pastel)
                                : theme.colorScheme.outlineVariant,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          slot.label,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: selected
                                ? slot.accent(pastel)
                                : pastel.mutedInk,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text('Duration', style: theme.textTheme.titleSmall),
                Text(
                  WeekendUtils.formatDuration(_durationMinutes),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: pastel.lavender,
                  ),
                ),
              ],
            ),
            Slider(
              value: _durationMinutes.toDouble(),
              min: 30,
              max: 240,
              divisions: 14,
              onChanged: (v) => setState(() => _durationMinutes = v.round()),
            ),
            TextField(
              controller: _notesController,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'Any reminders or ideas...',
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Save to Weekend'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
