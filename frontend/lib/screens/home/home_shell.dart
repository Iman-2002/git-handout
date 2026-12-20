import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../activity/activity_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../profile/profile_screen.dart';

/// Main screen with the three tabs: Home, Activity, Profile.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  /// Lets children switch tabs (e.g. the avatar on the dashboard).
  static HomeShellState? of(BuildContext context) => context.findAncestorStateOfType<HomeShellState>();

  @override
  State<HomeShell> createState() => HomeShellState();
}

class HomeShellState extends State<HomeShell> {
  int _index = 0;

  void selectTab(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final hasActivity = context.select<AppState, bool>((s) => s.openRequests > 0);
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [DashboardScreen(), ActivityScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: _BottomBar(
        index: _index,
        onTap: selectTab,
        activityBadge: hasActivity,
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.index, required this.onTap, required this.activityBadge});

  final int index;
  final ValueChanged<int> onTap;
  final bool activityBadge;

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_outlined, 'Home'),
      (Icons.notifications_none_rounded, 'Activity'),
      (Icons.person_outline_rounded, 'Profile'),
    ];
    final accent = Theme.of(context).colorScheme.primary;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.dust)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    selected: i == index,
                    button: true,
                    label: items[i].$2,
                    child: InkWell(
                      onTap: () => onTap(i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Icon(items[i].$1, size: 24, color: i == index ? AppColors.carbon : AppColors.muted),
                              if (i == 1 && activityBadge)
                                Positioned(
                                  right: -2,
                                  top: -2,
                                  child: Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: AppColors.carbon,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: AppColors.white, width: 2),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            items[i].$2,
                            style: GoogleFonts.outfit(
                              fontSize: 12,
                              fontWeight: i == index ? FontWeight.w600 : FontWeight.w500,
                              color: i == index ? AppColors.carbon : AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            width: 18,
                            height: 3,
                            decoration: BoxDecoration(
                              color: i == index ? accent : Colors.transparent,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
