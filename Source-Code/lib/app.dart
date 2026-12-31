import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'models/activity.dart';
import 'providers/profile_controller.dart';
import 'providers/weekend_controller.dart';
import 'screens/auth_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/home_screen.dart';
import 'screens/planner_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/saved_screen.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

class WeekendWiseApp extends StatefulWidget {
  const WeekendWiseApp({
    super.key,
    this.controller,
    this.authController,
    this.profileController,
  });

  final WeekendController? controller;
  final AuthController? authController;
  final ProfileController? profileController;

  @override
  State<WeekendWiseApp> createState() => _WeekendWiseAppState();
}

class _WeekendWiseAppState extends State<WeekendWiseApp> {
  late final WeekendController _controller;
  late final AuthController _authController;
  late final ProfileController _profileController;
  late final bool _ownsController;
  late final bool _ownsAuthController;
  late final bool _ownsProfileController;
  int _selectedIndex = 0;
  ActivityCategory? _exploreCategory;
  WeekendDay? _plannerDay;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _ownsAuthController = widget.authController == null;
    _ownsProfileController = widget.profileController == null;
    _controller = widget.controller ?? WeekendController();
    _authController = widget.authController ?? AuthController();
    _profileController = widget.profileController ??
        ProfileController(initialName: _authController.currentUser?.name);
    _controller.load();
    _authController.load();
    _profileController.load();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    if (_ownsAuthController) {
      _authController.dispose();
    }
    if (_ownsProfileController) {
      _profileController.dispose();
    }
    super.dispose();
  }

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
  }

  void _openExplore([ActivityCategory? category]) {
    setState(() {
      _exploreCategory = category;
      _selectedIndex = 1;
    });
  }

  void _openPlanner([WeekendDay? day]) {
    setState(() {
      _plannerDay = day;
      _selectedIndex = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(
        <Listenable>[_controller, _authController, _profileController],
      ),
      builder: (context, _) {
        final pages = <Widget>[
          HomeScreen(
            controller: _controller,
            onOpenPlanner: _openPlanner,
            onOpenExplore: _openExplore,
          ),
          ExploreScreen(
            controller: _controller,
            initialCategory: _exploreCategory,
            onJumpToPlanner: (day) => _openPlanner(day),
          ),
          PlannerScreen(
            controller: _controller,
            initialDay: _plannerDay,
          ),
          SavedScreen(
            controller: _controller,
            authController: _authController,
            onJumpToExplore: () => _openExplore(),
            onJumpToPlanner: (day) => _openPlanner(day),
          ),
          ProfileScreen(
            profileController: _profileController,
            authController: _authController,
          ),
        ];

        return MaterialApp(
          title: 'WeekendWise',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _controller.themeMode,
          themeAnimationDuration: const Duration(milliseconds: 350),
          themeAnimationCurve: Curves.easeOutCubic,
          home: !_authController.isAuthenticated
              ? AuthScreen(authController: _authController)
              : Scaffold(
            extendBody: true,
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.025),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey<int>(_selectedIndex),
                    child: pages[_selectedIndex],
                  ),
                ),
              ),
            ),
            bottomNavigationBar: _FloatingPastelNavBar(
              selectedIndex: _selectedIndex,
              planCount: _controller.plans.length,
              onSelect: _selectTab,
            ),
          ),
        );
      },
    );
  }
}

class _FloatingPastelNavBar extends StatelessWidget {
  const _FloatingPastelNavBar({
    required this.selectedIndex,
    required this.planCount,
    required this.onSelect,
  });

  final int selectedIndex;
  final int planCount;
  final ValueChanged<int> onSelect;

  static const List<({String label, IconData icon, IconData activeIcon})>
      _items = <({String label, IconData icon, IconData activeIcon})>[
    (
      label: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    (
      label: 'Explore',
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore_rounded,
    ),
    (
      label: 'Planner',
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_today_rounded,
    ),
    (
      label: 'Saved',
      icon: Icons.favorite_outline_rounded,
      activeIcon: Icons.favorite_rounded,
    ),
    (
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    final theme = Theme.of(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        0,
        18,
        bottomPadding > 0 ? bottomPadding : 14,
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: theme.colorScheme.outlineVariant),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: pastel.cardShadow,
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List<Widget>.generate(_items.length, (index) {
                final item = _items[index];
                final active = index == selectedIndex;
                final showBadge = index == 2 && planCount > 0;
                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelect(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(
                        vertical: 9,
                        horizontal: 6,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? pastel.lavenderSoft
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Stack(
                            clipBehavior: Clip.none,
                            children: <Widget>[
                              Icon(
                                active ? item.activeIcon : item.icon,
                                size: 21,
                                color: active
                                    ? pastel.lavender
                                    : pastel.mutedInk,
                              ),
                              if (showBadge)
                                Positioned(
                                  right: -6,
                                  top: -5,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: pastel.peach,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '$planCount',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          if (active) ...<Widget>[
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: pastel.lavender,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
