import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';

class HomeHeroBanner extends StatefulWidget {
  final VoidCallback onExploreTap;
  final VoidCallback? onBookTharRoxx;
  final Function(String vehicleModel)? onBookSpecific;

  const HomeHeroBanner({
    super.key,
    required this.onExploreTap,
    this.onBookTharRoxx,
    this.onBookSpecific,
  });

  @override
  State<HomeHeroBanner> createState() => _HomeHeroBannerState();
}

class _HomeHeroBannerState extends State<HomeHeroBanner> {
  late final PageController _pageController;
  int _currentPage = 0;
  Timer? _autoScrollTimer;

  static const List<Map<String, dynamic>> _heroSlides = [
    {
      'eyebrow': 'SUV • 2026 NEW ARRIVAL',
      'title': 'Mahindra Thar Roxx 4x4',
      'subtitle': 'Diesel Automatic • Panoramic Sunroof • 5 Seats',
      'image': 'assets/fleet/Mahindra Thar Roxx.png',
      'fallback': 'assets/fleet/Mahindra Thar.png',
      'price': '₹5,500',
      'modelKey': 'thar',
    },
    {
      'eyebrow': 'EXECUTIVE LUXURY',
      'title': 'BMW 520D M-Sport',
      'subtitle': 'Diesel Automatic • Cognac Leather • 5 Seats',
      'image': 'assets/fleet/BMW 520D.png',
      'fallback': 'assets/fleet/BMW 520D.png',
      'price': '₹18,000',
      'modelKey': 'bmw',
    },
    {
      'eyebrow': '7-SEATER MPV',
      'title': 'Toyota Innova Crysta',
      'subtitle': 'Diesel • Captain Seats • Highway Touring',
      'image': 'assets/fleet/Toyota Innova Crysta.png',
      'fallback': 'assets/fleet/Toyota Innova Crysta.png',
      'price': '₹3,800',
      'modelKey': 'innova',
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startTimer();
  }

  void _startTimer() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 6), (timer) {
      if (!mounted) return;
      if (_pageController.hasClients) {
        final nextPage = (_currentPage + 1) % _heroSlides.length;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _handleSlideAction(String modelKey) {
    if (modelKey == 'thar') {
      widget.onBookTharRoxx?.call();
    } else if (widget.onBookSpecific != null) {
      widget.onBookSpecific!(modelKey);
    } else {
      widget.onExploreTap();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return LayoutBuilder(
      builder: (context, constraints) {
        final imgH = (constraints.maxWidth / 1.88).clamp(150.0, 240.0);
        final cardH = imgH + 114.0;

        return Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: cardH,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _heroSlides.length,
                  onPageChanged: (idx) {
                    setState(() => _currentPage = idx);
                    _startTimer();
                  },
                  itemBuilder: (context, index) {
                    final slide = _heroSlides[index];

                    return Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.surface : Colors.white,
                        border: Border.all(
                          color: isDark
                              ? AppColors.border
                              : AppColors.lightBorder,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Fitted 1.88:1 studio header
                          SizedBox(
                            width: double.infinity,
                            height: imgH,
                            child: Container(
                              color: const Color(0xFFEDEFF3),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(
                                    slide['image'] as String,
                                    width: double.infinity,
                                    height: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Image.asset(
                                      slide['fallback'] as String,
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Image.asset(
                                        AppAssets.getFleetImage(
                                          slide['title'] as String,
                                        ),
                                        width: double.infinity,
                                        height: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    bottom: 0,
                                    height: 1,
                                    child: Container(
                                      color: isDark
                                          ? AppColors.border
                                          : AppColors.lightBorder,
                                    ),
                                  ),
                                  Positioned(
                                    top: 10,
                                    left: 10,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xE60F172A),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        slide['eyebrow'] as String,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.4,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Clean metadata + CTA footer
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  slide['title'] as String,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: context.themeTextPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  slide['subtitle'] as String,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: context.themeTextSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Text(
                                      slide['price'] as String,
                                      style: TextStyle(
                                        fontSize: 17.5,
                                        fontWeight: FontWeight.w800,
                                        color: context.themeTextPrimary,
                                      ),
                                    ),
                                    Text(
                                      '/day',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: context.themeTextMuted,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '• ₹500 to lock',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: context.themeTextSecondary,
                                      ),
                                    ),
                                    const Spacer(),
                                    ElevatedButton(
                                      onPressed: () => _handleSlideAction(
                                        slide['modelKey'] as String,
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 9,
                                        ),
                                        minimumSize: const Size(0, 38),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        elevation: 0,
                                      ),
                                      child: const Text(
                                        'Book Now',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Carousel Dot Indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_heroSlides.length, (idx) {
                final isSelected = idx == _currentPage;
                return GestureDetector(
                  onTap: () {
                    _pageController.animateToPage(
                      idx,
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 5,
                    width: isSelected ? 18 : 5,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : (isDark ? Colors.white24 : Colors.black12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              }),
            ),
          ],
        );
      },
    );
  }
}
