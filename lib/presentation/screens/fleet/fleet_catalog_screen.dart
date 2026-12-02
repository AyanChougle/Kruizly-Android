import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../state/app_providers.dart';
import '../../state/booking_provider.dart';
import '../../state/fleet_provider.dart';
import '../../widgets/vehicle_card.dart';
import 'components/fleet_filter_bar.dart';

class FleetCatalogScreen extends ConsumerStatefulWidget {
  const FleetCatalogScreen({super.key});

  @override
  ConsumerState<FleetCatalogScreen> createState() => _FleetCatalogScreenState();
}

class _FleetCatalogScreenState extends ConsumerState<FleetCatalogScreen> {
  final GlobalKey<FleetFilterBarState> _filterBarKey = GlobalKey<FleetFilterBarState>();

  @override
  Widget build(BuildContext context) {
    final fleetState = ref.watch(fleetProvider);
    final fleetNotifier = ref.read(fleetProvider.notifier);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.background : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.background : AppColors.lightBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Back to Home',
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            color: isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
          ),
          onPressed: () => context.go('/home'),
        ),
        title: Text(
          'Our Fleet',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
          ),
        ),
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollStartNotification) {
            _filterBarKey.currentState?.closeFilters();
          }
          return false;
        },
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            _filterBarKey.currentState?.closeFilters();
          },
          child: RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: isDark ? AppColors.surface : AppColors.lightSurface,
            onRefresh: () => fleetNotifier.fetchFleet(),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: FleetFilterBar(
                    key: _filterBarKey,
                    searchQuery: fleetState.searchQuery,
                    selectedCategory: fleetState.selectedCategory,
                    selectedTransmission: fleetState.selectedTransmission,
                    selectedHub: fleetState.selectedHub,
                    sortBy: fleetState.sortBy,
                    onSearchChanged: fleetNotifier.setSearchQuery,
                    onCategoryChanged: fleetNotifier.setCategory,
                    onTransmissionChanged: fleetNotifier.setTransmission,
                    onHubChanged: fleetNotifier.setHub,
                    onSortChanged: fleetNotifier.setSortBy,
                    onReset: fleetNotifier.resetFilters,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
              child: fleetState.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  : fleetState.filteredVehicles.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.car_crash_outlined,
                            size: 54,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No vehicles match your criteria',
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.textPrimary
                                  : AppColors.lightTextPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Try clearing filters or changing search terms.',
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.textSecondary
                                  : AppColors.lightTextSecondary,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextButton(
                            onPressed: fleetNotifier.resetFilters,
                            child: Text(
                              'Reset Filters',
                              style: TextStyle(
                                color: isDark
                                    ? AppColors.primaryLight
                                    : AppColors.primaryDark,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final isTablet = constraints.maxWidth >= 600;
                        if (isTablet) {
                          final colWidth = (constraints.maxWidth - 32 - 14) / 2;
                          final imgH = (colWidth / 1.88).clamp(135.0, 260.0);
                          return GridView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                              mainAxisExtent: imgH + 216,
                            ),
                            itemCount: fleetState.filteredVehicles.length,
                            itemBuilder: (context, index) {
                              final v = fleetState.filteredVehicles[index];
                              return VehicleCard(
                                vehicle: v,
                                margin: EdgeInsets.zero,
                                onTap: () => context.push('/fleet/${v.id}'),
                                onBookNow: () {
                                  ref
                                      .read(bookingProvider.notifier)
                                      .setVehicle(v);
                                  context.push('/booking');
                                },
                              );
                            },
                          );
                        }
                        return ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          itemCount: fleetState.filteredVehicles.length,
                          itemBuilder: (context, index) {
                            final v = fleetState.filteredVehicles[index];
                            return VehicleCard(
                              vehicle: v,
                              onTap: () => context.push('/fleet/${v.id}'),
                              onBookNow: () {
                                ref
                                    .read(bookingProvider.notifier)
                                    .setVehicle(v);
                                context.push('/booking');
                              },
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    ),
    ),
    );
  }
}
