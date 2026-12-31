import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/seed_activities.dart';
import '../models/activity.dart';
import '../theme/app_theme.dart';
import '../utils/weekend_utils.dart';

Future<void> showSurpriseMeDialog({
  required BuildContext context,
  required ValueChanged<ActivityModel> onPick,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => _SurpriseMeDialog(
      onPick: (activity) {
        Navigator.of(dialogContext).pop();
        onPick(activity);
      },
    ),
  );
}

class _SurpriseMeDialog extends StatefulWidget {
  const _SurpriseMeDialog({required this.onPick});

  final ValueChanged<ActivityModel> onPick;

  @override
  State<_SurpriseMeDialog> createState() => _SurpriseMeDialogState();
}

class _SurpriseMeDialogState extends State<_SurpriseMeDialog>
    with SingleTickerProviderStateMixin {
  final Random _random = Random();
  late ActivityModel _current;
  late final AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _current = SeedActivities.all[_random.nextInt(SeedActivities.all.length)];
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _spinController.forward();
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  void _shuffle() {
    HapticFeedback.lightImpact();
    var next = _current;
    while (next.id == _current.id && SeedActivities.all.length > 1) {
      next = SeedActivities.all[_random.nextInt(SeedActivities.all.length)];
    }
    setState(() => _current = next);
    _spinController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    final theme = Theme.of(context);
    final accent = _current.category.accent(pastel);
    final softBg = _current.category.softBg(pastel);

    return Dialog(
      backgroundColor: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'Surprise pick',
                  style: theme.textTheme.headlineSmall,
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, anim) {
                return FadeTransition(
                  opacity: anim,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.92, end: 1.0).animate(
                      CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
                    ),
                    child: child,
                  ),
                );
              },
              child: Container(
                key: ValueKey<String>(_current.id),
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: softBg,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: <Widget>[
                    RotationTransition(
                      turns: Tween<double>(begin: -0.06, end: 0).animate(
                        CurvedAnimation(
                          parent: _spinController,
                          curve: Curves.elasticOut,
                        ),
                      ),
                      child: Container(
                        width: 66,
                        height: 66,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _current.category.icon,
                          color: accent,
                          size: 32,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _current.title,
                      textAlign: TextAlign.center,
                      style: AppTheme.displayStyle(
                        fontSize: 22,
                        color: pastel.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _current.subtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: pastel.ink.withValues(alpha: 0.78),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: <Widget>[
                        _Pill(label: _current.category.label, color: accent),
                        _Pill(
                          label: WeekendUtils.formatDuration(
                            _current.durationMinutes,
                          ),
                          color: accent,
                        ),
                        _Pill(
                          label: WeekendUtils.formatCost(
                            _current.estimatedCost,
                          ),
                          color: accent,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _shuffle,
                    icon: const Icon(Icons.casino_rounded, size: 18),
                    label: const Text('Spin again'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => widget.onPick(_current),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Plan it'),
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

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
