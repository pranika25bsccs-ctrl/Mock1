import 'package:material_ui/material_ui.dart';

import '../models/activity.dart';
import '../providers/weekend_controller.dart';
import '../theme/app_theme.dart';
import '../utils/weekend_utils.dart';
import '../widgets/add_to_plan_sheet.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/pastel_pressable.dart';

class RelaxationScreen extends StatelessWidget {
  const RelaxationScreen({
    super.key,
    required this.controller,
  });

  final WeekendController controller;

  static const List<ActivityModel> rituals = <ActivityModel>[
    ActivityModel(
      id: 'relax-meditation',
      title: 'Meditation',
      subtitle: '15–20 min guided breathwork & stillness',
      description:
          'Sit comfortably, soften your shoulders, and follow slow 4-7-8 breaths to quiet mental noise.',
      category: ActivityCategory.wellness,
      durationMinutes: 20,
      estimatedCost: 0,
      energyLevel: 1,
      isIndoor: true,
      groupFriendly: false,
      tip: 'Dim the lights or sit near an open window.',
    ),
    ActivityModel(
      id: 'relax-reading',
      title: 'Reading',
      subtitle: 'Unhurried chapters with warm tea',
      description:
          'Curl up with a comforting novel or essay collection and read purely for pleasure without rushing.',
      category: ActivityCategory.cozy,
      durationMinutes: 60,
      estimatedCost: 0,
      energyLevel: 1,
      isIndoor: true,
      groupFriendly: false,
      tip: 'Leave your phone in another room while reading.',
    ),
    ActivityModel(
      id: 'relax-music',
      title: 'Music',
      subtitle: 'Lo-fi, acoustic or vinyl listening',
      description:
          'Put on an album from start to finish, lie back, and let gentle melodies set a soft weekend mood.',
      category: ActivityCategory.cozy,
      durationMinutes: 45,
      estimatedCost: 0,
      energyLevel: 1,
      isIndoor: true,
      groupFriendly: false,
      tip: 'Try instrumental or ambient acoustic playlists.',
    ),
    ActivityModel(
      id: 'relax-sleeping',
      title: 'Sleeping',
      subtitle: 'Guilt-free afternoon nap or early rest',
      description:
          'Catch up on deep restorative sleep with fresh pillowcases, cool air, and zero alarms.',
      category: ActivityCategory.wellness,
      durationMinutes: 90,
      estimatedCost: 0,
      energyLevel: 1,
      isIndoor: true,
      groupFriendly: false,
      tip: 'Keep naps under 90 minutes or wind down 45m before bed.',
    ),
    ActivityModel(
      id: 'relax-skincare',
      title: 'Skincare',
      subtitle: 'Sheet mask, gentle massage & hydration',
      description:
          'Take your time with a soothing cleanse, hydrating serum, lip balm, and a calming face mask.',
      category: ActivityCategory.wellness,
      durationMinutes: 30,
      estimatedCost: 150,
      energyLevel: 1,
      isIndoor: true,
      groupFriendly: false,
      tip: 'Chill your sheet mask in the fridge for 10 minutes first.',
    ),
    ActivityModel(
      id: 'relax-hobbies',
      title: 'Hobbies',
      subtitle: 'Sketching, knitting, puzzles or baking',
      description:
          'Spend tactile, screen-free time on a favorite creative hobby with zero pressure for perfection.',
      category: ActivityCategory.creative,
      durationMinutes: 75,
      estimatedCost: 0,
      energyLevel: 1,
      isIndoor: true,
      groupFriendly: false,
      tip: 'Pick something you enjoy purely for the process.',
    ),
    ActivityModel(
      id: 'relax-personal-time',
      title: 'Peaceful Personal Time',
      subtitle: 'Quiet solitude, journaling & slow tea',
      description:
          'Protect an hour just for yourself—sip herbal tea, jot down reflections, and simply be.',
      category: ActivityCategory.cozy,
      durationMinutes: 60,
      estimatedCost: 0,
      energyLevel: 1,
      isIndoor: true,
      groupFriendly: false,
      tip: 'Silence notifications so your mind can truly exhale.',
    ),
  ];

  void _planRitual(BuildContext context, ActivityModel ritual) {
    showAddToPlanSheet(
      context: context,
      activity: ritual,
      onConfirm: (day, slot, notes) {
        controller.addActivityToPlan(
          activity: ritual,
          day: day,
          slot: slot,
          notes: notes,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Added "${ritual.title}" to ${day.label} ${slot.label}',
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Relaxation'),
      ),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: <Widget>[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              sliver: SliverToBoxAdapter(
                child: AnimatedEntrance(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: <Color>[pastel.lavenderSoft, pastel.mintSoft],
                      ),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Slow down softly',
                          style: AppTheme.displayStyle(
                            fontSize: 24,
                            color: pastel.ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Meditation, reading, music, sleep, skincare, hobbies & peaceful personal time.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: pastel.ink.withValues(alpha: 0.78),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              sliver: SliverList.separated(
                itemCount: rituals.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final ritual = rituals[index];
                  final accent = ritual.category.accent(pastel);
                  final softBg = ritual.category.softBg(pastel);
                  return PastelPressable(
                    onTap: () => _planRitual(context, ritual),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(22),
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
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: softBg,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Icon(
                              ritual.category.icon,
                              color: accent,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  ritual.title,
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  ritual.subtitle,
                                  style: theme.textTheme.bodySmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  WeekendUtils.formatDuration(
                                    ritual.durationMinutes,
                                  ),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: accent,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          FilledButton.tonal(
                            onPressed: () => _planRitual(context, ritual),
                            child: const Text('Plan'),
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
      ),
    );
  }
}
