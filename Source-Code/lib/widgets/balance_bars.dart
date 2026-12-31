import 'package:material_ui/material_ui.dart';

import '../models/activity.dart';
import '../theme/app_theme.dart';

class WeekendBalanceBars extends StatelessWidget {
  const WeekendBalanceBars({
    super.key,
    required this.counts,
  });

  final Map<ActivityCategory, int> counts;

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    final theme = Theme.of(context);
    final total = counts.values.fold<int>(0, (sum, v) => sum + v);

    if (total == 0) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Text(
          'Add a few plans to see your weekend mood balance light up here.',
          style: theme.textTheme.bodyMedium,
        ),
      );
    }

    final sorted = ActivityCategory.values.toList()
      ..sort((a, b) => (counts[b] ?? 0).compareTo(counts[a] ?? 0));

    return Container(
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
              Text('Mood balance', style: theme.textTheme.titleMedium),
              const Spacer(),
              Text(
                '$total ${total == 1 ? 'plan' : 'plans'}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 14,
              child: Row(
                children: sorted
                    .where((c) => (counts[c] ?? 0) > 0)
                    .map((category) {
                  final weight = counts[category]!;
                  return Expanded(
                    flex: weight,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: category.accent(pastel),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...sorted.where((c) => (counts[c] ?? 0) > 0).map((category) {
            final count = counts[category]!;
            final fraction = count / total;
            final accent = category.accent(pastel);
            final softBg = category.softBg(pastel);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: softBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(category.icon, size: 17, color: accent),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 72,
                    child: Text(
                      category.label,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Stack(
                        children: <Widget>[
                          Container(height: 9, color: softBg),
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: fraction),
                            duration: const Duration(milliseconds: 650),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) {
                              return FractionallySizedBox(
                                widthFactor: value,
                                child: Container(
                                  height: 9,
                                  decoration: BoxDecoration(
                                    color: accent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 22,
                    child: Text(
                      '$count',
                      textAlign: TextAlign.right,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: pastel.mutedInk,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
