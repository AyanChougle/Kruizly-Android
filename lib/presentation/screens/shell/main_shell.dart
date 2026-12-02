import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../state/app_providers.dart';
import '../../state/auth_provider.dart';
import '../../state/fleet_provider.dart';
import '../../state/profile_provider.dart';
import '../../state/trips_provider.dart';

class MainShell extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;

  const MainShell({super.key, required this.navigationShell});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell>
    with WidgetsBindingObserver {
  final Map<int, DateTime> _lastTabSync = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshAllData();
    }
  }

  void _refreshAllData() {
    ref.read(fleetProvider.notifier).fetchFleet(silent: true);
    ref.invalidate(activeFleetProvider);
    final auth = ref.read(authProvider);
    if (auth.isAuthenticated) {
      ref.read(tripsProvider.notifier).fetchTrips(silent: true);
      ref.read(authProvider.notifier).refreshProfile();
      ref.read(profileProvider.notifier).fetchKyc();
    }
  }

  void _refreshActiveTab(int index) {
    final now = DateTime.now();
    final last = _lastTabSync[index];
    if (last != null && now.difference(last).inSeconds < 30) {
      return;
    }
    _lastTabSync[index] = now;

    switch (index) {
      case 0: // Home
      case 1: // Fleet
        ref.read(fleetProvider.notifier).fetchFleet(silent: true);
        break;
      case 2: // Trips
        if (ref.read(authProvider).isAuthenticated) {
          ref.read(tripsProvider.notifier).fetchTrips(silent: true);
        }
        break;
      case 3: // Account / Profile
        if (ref.read(authProvider).isAuthenticated) {
          ref.read(authProvider.notifier).refreshProfile();
          ref.read(profileProvider.notifier).fetchKyc();
        }
        break;
    }
  }

  int _previousIndex = 0;

  @override
  Widget build(BuildContext context) {
    final currentIndex = widget.navigationShell.currentIndex;
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final slideDir = currentIndex >= _previousIndex ? 1.0 : -1.0;

    return PopScope(
      canPop: currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && currentIndex != 0) {
          _previousIndex = currentIndex;
          widget.navigationShell.goBranch(0);
        }
      },
      child: Scaffold(
        backgroundColor: isDark ? AppColors.background : AppColors.lightBackground,
        body: TweenAnimationBuilder<double>(
          key: ValueKey<int>(currentIndex),
          tween: Tween<double>(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: 0.75 + (0.25 * value),
              child: Transform.translate(
                offset: Offset((1.0 - value) * 14.0 * slideDir, 0),
                child: child,
              ),
            );
          },
          child: widget.navigationShell,
        ),
        bottomNavigationBar: _BottomNavBar(
          currentIndex: currentIndex,
          isDark: isDark,
          onTap: (index) {
            HapticFeedback.selectionClick();
            _previousIndex = currentIndex;
            widget.navigationShell.goBranch(
              index,
              initialLocation: index == widget.navigationShell.currentIndex,
            );
            _refreshActiveTab(index);
          },
        ),
      ),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final bool isDark;
  final ValueChanged<int> onTap;

  const _BottomNavBar({
    required this.currentIndex,
    required this.isDark,
    required this.onTap,
  });

  static const _items = [
    (icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
    (
      icon: Icons.directions_car_outlined,
      activeIcon: Icons.directions_car_rounded,
      label: 'Fleet',
    ),
    (
      icon: Icons.luggage_outlined,
      activeIcon: Icons.luggage_rounded,
      label: 'Trips',
    ),
    (
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Account',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0C111B) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
            width: 0.8,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_items.length, (i) {
              return Expanded(
                child: _NavItem(
                  index: i,
                  icon: _items[i].icon,
                  activeIcon: _items[i].activeIcon,
                  label: _items[i].label,
                  currentIndex: currentIndex,
                  isDark: isDark,
                  onTap: onTap,
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final int index;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int currentIndex;
  final bool isDark;
  final ValueChanged<int> onTap;

  const _NavItem({
    required this.index,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.currentIndex,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = index == currentIndex;
    final activeColor = AppColors.primary;
    final inactiveColor = isDark
        ? const Color(0xFF8A99AD)
        : const Color(0xFF64748B);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSelected ? activeIcon : icon,
            color: isSelected ? activeColor : inactiveColor,
            size: 23,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? activeColor : inactiveColor,
            ),
          ),
        ],
      ),
    );
  }
}
