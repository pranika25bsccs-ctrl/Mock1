import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/activity.dart';
import '../theme/app_theme.dart';
import '../utils/weekend_utils.dart';
import 'pastel_pressable.dart';

class ActivityCard extends StatelessWidget {
  const ActivityCard({
    super.key,
    required this.activity,
    required this.isFavorite,
    required this.isPlanned,
    required this.onToggleFavorite,
    required this.onAddToPlan,
    this.compact = false,
  });

  final ActivityModel activity;
  final bool isFavorite;
  final bool isPlanned;
  final VoidCallback onToggleFavorite;
  final VoidCallback onAddToPlan;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    final theme = Theme.of(context);
    final accent = activity.category.accent(pastel);
    final softBg = activity.category.softBg(pastel);

    return PastelPressable(
      onTap: onAddToPlan,
      child: Container(
        padding: EdgeInsets.all(compact ? 14 : 16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isPlanned
                ? accent.withValues(alpha: 0.45)
                : theme.colorScheme.outlineVariant,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: pastel.cardShadow,
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: compact ? 44 : 50,
                  height: compact ? 44 : 50,
                  decoration: BoxDecoration(
                    color: softBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    activity.category.icon,
                    color: accent,
                    size: compact ? 22 : 25,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: softBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              activity.category.label,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (isPlanned) ...<Widget>[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: pastel.mintSoft,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    Icons.check_rounded,
                                    size: 12,
                                    color: pastel.mint,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    'Planned',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: pastel.mint,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        activity.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        activity.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                _FavoriteHeartButton(
                  isFavorite: isFavorite,
                  onPressed: onToggleFavorite,
                ),
              ],
            ),
            if (!compact) ...<Widget>[
              const SizedBox(height: 11),
              Text(
                activity.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      _MetaPill(
                        icon: Icons.schedule_rounded,
                        label: WeekendUtils.formatDuration(
                          activity.durationMinutes,
                        ),
                      ),
                      _MetaPill(
                        icon: Icons.payments_outlined,
                        label: WeekendUtils.formatCost(activity.estimatedCost),
                        tint: activity.estimatedCost == 0 ? pastel.mint : null,
                      ),
                      _EnergyDots(level: activity.energyLevel, color: accent),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: softBg,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      HapticFeedback.lightImpact();
                      onAddToPlan();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.add_rounded,
                            size: 17,
                            color: accent,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'Plan',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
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

class _FavoriteHeartButton extends StatelessWidget {
  const _FavoriteHeartButton({
    required this.isFavorite,
    required this.onPressed,
  });

  final bool isFavorite;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    return IconButton(
      tooltip: isFavorite ? 'Remove favorite' : 'Save favorite',
      onPressed: () {
        HapticFeedback.selectionClick();
        onPressed();
      },
      visualDensity: VisualDensity.compact,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 240),
        transitionBuilder: (child, animation) {
          return ScaleTransition(
            scale: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
            ),
            child: child,
          );
        },
        child: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          key: ValueKey<bool>(isFavorite),
          color: isFavorite ? pastel.rose : pastel.mutedInk,
          size: 22,
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
    this.tint,
  });

  final IconData icon;
  final String label;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final color = tint ?? context.pastel.mutedInk;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

class _EnergyDots extends StatelessWidget {
  const _EnergyDots({
    required this.level,
    required this.color,
  });

  final int level;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(3, (index) {
        final active = index < level;
        return Container(
          margin: const EdgeInsets.only(right: 3),
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? color : color.withValues(alpha: 0.2),
          ),
        );
      }),
    );
  }
}
