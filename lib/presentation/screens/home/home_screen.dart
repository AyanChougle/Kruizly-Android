import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/vehicle_model.dart';
import '../../state/app_providers.dart';
import '../../state/auth_provider.dart';
import '../../state/booking_provider.dart';
import '../../state/fleet_provider.dart';
import 'components/category_selector.dart';
import 'components/featured_fleet_section.dart';
import 'components/home_hero_banner.dart';
import 'components/quick_search_card.dart';
import 'components/why_choose_section.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _selectedCategory = 'all';

  void _onCategorySelected(String category) {
    setState(() => _selectedCategory = category);
    ref.read(fleetProvider.notifier).setCategory(category);
    context.go('/fleet');
  }

  void _handleQuickSearch(DateTime pickup, DateTime drop, String hub) {
    ref.read(bookingProvider.notifier).setDates(pickup, drop);
    ref.read(fleetProvider.notifier).setHub(hub);
    context.go('/fleet');
  }

  void _handleVehicleTap(String vehicleId) {
    context.push('/fleet/$vehicleId');
  }

  void _handleBookNow(String vehicleId) {
    final vehicles = ref.read(fleetProvider).vehicles;
    final match = vehicles.where((v) => v.id.toString() == vehicleId).firstOrNull;
    if (match != null) {
      ref.read(bookingProvider.notifier).setVehicle(match);
      context.push('/booking');
      return;
    }
    if (vehicleId == '9001') {
      _handleBookSpecific('bmw');
    } else if (vehicleId == '9002') {
      _handleBookTharRoxx();
    } else if (vehicleId == '9003') {
      _handleBookSpecific('swift');
    } else {
      context.go('/fleet');
    }
  }

  void _handleBookTharRoxx() {
    final vehicles = ref.read(fleetProvider).vehicles;
    final thar = vehicles.firstWhere(
      (v) =>
          v.model.toLowerCase().contains('thar') ||
          v.brand.toLowerCase().contains('thar'),
      orElse: () => const VehicleModel(
        id: 9002,
        regNo: 'FEATURED-THAR-ROXX',
        brand: 'Mahindra',
        model: 'Thar Roxx',
        year: 2026,
        category: 'suv',
        transmission: 'Automatic',
        fuel: 'Diesel',
        seats: 5,
        bags: 3,
        priceDay: 5500,
        priceHour: 229,
        driverPrice: 1500,
        securityDeposit: 3000,
        freeKm: 200,
        extraKm: 10,
        location: 'Pune',
        isAvailable: true,
        status: 'active',
      ),
    );
    ref.read(bookingProvider.notifier).setVehicle(thar);
    context.push('/booking');
  }

  void _handleBookSpecific(String modelKey) {
    final vehicles = ref.read(fleetProvider).vehicles;
    final match = vehicles.firstWhere(
      (v) =>
          v.model.toLowerCase().contains(modelKey) ||
          v.brand.toLowerCase().contains(modelKey),
      orElse: () {
        if (modelKey == 'bmw') {
          return const VehicleModel(
            id: 9001,
            regNo: 'FEATURED-BMW',
            brand: 'BMW',
            model: '520D',
            year: 2026,
            category: 'luxury',
            transmission: 'Automatic',
            fuel: 'Diesel',
            seats: 5,
            bags: 3,
            priceDay: 18000,
            priceHour: 750,
            driverPrice: 2000,
            securityDeposit: 5000,
            freeKm: 250,
            extraKm: 15,
            location: 'Pune',
            isAvailable: true,
            status: 'active',
          );
        } else if (modelKey == 'swift') {
          return const VehicleModel(
            id: 9003,
            regNo: 'FEATURED-SWIFT',
            brand: 'Maruti Suzuki',
            model: 'Swift',
            year: 2026,
            category: 'economy',
            transmission: 'Manual',
            fuel: 'Petrol',
            seats: 5,
            bags: 2,
            priceDay: 2500,
            priceHour: 104,
            driverPrice: 1000,
            securityDeposit: 2000,
            freeKm: 200,
            extraKm: 8,
            location: 'Pune',
            isAvailable: true,
            status: 'active',
          );
        } else if (modelKey == 'innova') {
          return const VehicleModel(
            id: 9004,
            regNo: 'FEATURED-INNOVA',
            brand: 'Toyota',
            model: 'Innova Crysta',
            year: 2026,
            category: 'mpv',
            transmission: 'Manual',
            fuel: 'Diesel',
            seats: 7,
            bags: 4,
            priceDay: 3800,
            priceHour: 158,
            driverPrice: 1500,
            securityDeposit: 3000,
            freeKm: 200,
            extraKm: 12,
            location: 'Pune',
            isAvailable: true,
            status: 'active',
          );
        }
        return const VehicleModel(
          id: 9002,
          regNo: 'FEATURED-THAR-ROXX',
          brand: 'Mahindra',
          model: 'Thar Roxx',
          year: 2026,
          category: 'suv',
          transmission: 'Automatic',
          fuel: 'Diesel',
          seats: 5,
          bags: 3,
          priceDay: 5500,
          priceHour: 229,
          driverPrice: 1500,
          securityDeposit: 3000,
          freeKm: 200,
          extraKm: 10,
          location: 'Pune',
          isAvailable: true,
          status: 'active',
        );
      },
    );
    ref.read(bookingProvider.notifier).setVehicle(match);
    context.push('/booking');
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.background : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.background : Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 16,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
            height: 1,
          ),
        ),
        title: Image.asset(
          isDark ? AppAssets.logoDark : AppAssets.logoLight,
          height: 36,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => Text(
            'Kruzly',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.8,
              color: isDark ? AppColors.primaryLight : AppColors.primary,
            ),
          ),
        ),
        actions: [
          if (authState.isAuthenticated)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: GestureDetector(
                onTap: () => context.go('/profile'),
                child: CircleAvatar(
                  radius: 15,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    (authState.user?.name ?? 'U').substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: TextButton(
                onPressed: () => context.push('/sign-in'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryLight,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                ),
                child: const Text(
                  'Sign In',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: isDark ? AppColors.surface : AppColors.lightSurface,
        onRefresh: () async {
          await ref.read(fleetProvider.notifier).fetchFleet();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Quick Search Field
                  GestureDetector(
                    onTap: () => context.go('/fleet'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF101620)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF1E293B)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Search cars by model or hub...',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? const Color(0xFF94A3B8)
                                    : const Color(0xFF64748B),
                              ),
                            ),
                          ),
                          Icon(
                            Icons.tune_rounded,
                            size: 18,
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 2. Featured Hero Carousel
                  HomeHeroBanner(
                    onExploreTap: () => context.go('/fleet'),
                    onBookTharRoxx: _handleBookTharRoxx,
                    onBookSpecific: _handleBookSpecific,
                  ),
                  const SizedBox(height: 18),

                  // 3. Trip Planner Card
                  QuickSearchCard(onSearch: _handleQuickSearch),
                  const SizedBox(height: 12),

                  // Subtle Promo Line (instead of bright gradient banner card)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(
                        alpha: isDark ? 0.12 : 0.07,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.local_offer_outlined,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'First ride? Use code FIRST500 for ₹500 off',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.textPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // 4. Browse by Category
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Browse by Category',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AppColors.textPrimary
                              : AppColors.lightTextPrimary,
                          letterSpacing: -0.2,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go('/fleet'),
                        child: const Text(
                          'View All',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  CategorySelector(
                    selectedCategory: _selectedCategory,
                    onSelectCategory: _onCategorySelected,
                  ),
                  const SizedBox(height: 22),

                  // 5. Featured Fleet
                  FeaturedFleetSection(
                    onVehicleTap: _handleVehicleTap,
                    onBookNow: _handleBookNow,
                    onViewAll: () => context.go('/fleet'),
                  ),
                  const SizedBox(height: 20),

                  // 6. Customer Assurances
                  const WhyChooseSection(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
