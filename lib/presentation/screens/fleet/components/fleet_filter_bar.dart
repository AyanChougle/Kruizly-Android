import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class FleetFilterBar extends StatefulWidget {
  final String searchQuery;
  final String selectedCategory;
  final String selectedTransmission;
  final String selectedHub;
  final String sortBy;
  final Function(String query) onSearchChanged;
  final Function(String category) onCategoryChanged;
  final Function(String transmission) onTransmissionChanged;
  final Function(String hub) onHubChanged;
  final Function(String sort) onSortChanged;
  final VoidCallback? onReset;

  const FleetFilterBar({
    super.key,
    required this.searchQuery,
    required this.selectedCategory,
    required this.selectedTransmission,
    this.selectedHub = 'all',
    required this.sortBy,
    required this.onSearchChanged,
    required this.onCategoryChanged,
    required this.onTransmissionChanged,
    required this.onHubChanged,
    required this.onSortChanged,
    this.onReset,
  });

  static const List<String> categories = ['all', 'suv', 'luxury', 'mpv', 'sedan', 'economy'];
  static const List<String> transmissions = ['all', 'Automatic', 'Manual'];
  static const List<({String key, String label})> hubs = [
    (key: 'all', label: 'All Hubs'),
    (key: 'ghansoli', label: 'Ghansoli Hub'),
    (key: 'kandivali', label: 'Kandivali Hub'),
  ];
  static const List<({String key, String label, IconData icon})> sortOptions = [
    (key: 'recommended', label: 'Recommended', icon: Icons.star_outline_rounded),
    (key: 'price_asc', label: 'Price: Low to High', icon: Icons.arrow_upward_rounded),
    (key: 'price_desc', label: 'Price: High to Low', icon: Icons.arrow_downward_rounded),
    (key: 'name', label: 'Name: A to Z', icon: Icons.sort_by_alpha_rounded),
  ];

  @override
  State<FleetFilterBar> createState() => FleetFilterBarState();
}

class FleetFilterBarState extends State<FleetFilterBar> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _expandAnimation;
  final TextEditingController _searchController = TextEditingController();
  bool _filtersExpanded = false;

  bool get isExpanded => _filtersExpanded;

  bool get _hasActiveFilters =>
      widget.searchQuery.isNotEmpty ||
      widget.selectedCategory != 'all' ||
      widget.selectedTransmission != 'all' ||
      widget.selectedHub != 'all' ||
      widget.sortBy != 'recommended';

  void closeFilters() {
    if (_filtersExpanded) {
      setState(() => _filtersExpanded = false);
      _controller.reverse();
    }
  }

  void _handleReset() {
    _searchController.clear();
    if (widget.onReset != null) {
      widget.onReset!();
    } else {
      widget.onSearchChanged('');
      widget.onCategoryChanged('all');
      widget.onTransmissionChanged('all');
      widget.onHubChanged('all');
      widget.onSortChanged('recommended');
    }
  }

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.searchQuery;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
      value: 0.0,
    );
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void didUpdateWidget(covariant FleetFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != _searchController.text && widget.searchQuery.isEmpty) {
      _searchController.clear();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _toggleFilters() {
    setState(() => _filtersExpanded = !_filtersExpanded);
    if (_filtersExpanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Search + Filter Toggle Row
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: widget.onSearchChanged,
                style: TextStyle(
                  color: isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: 'Search fleet...',
                  hintStyle: TextStyle(
                    color: isDark ? AppColors.textMuted : AppColors.lightTextMuted,
                    fontSize: 13.5,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: isDark ? AppColors.textSecondary : AppColors.lightTextSecondary,
                    size: 20,
                  ),
                  suffixIcon: widget.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear_rounded,
                            size: 18,
                            color: isDark
                                ? AppColors.textSecondary
                                : AppColors.lightTextSecondary,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            widget.onSearchChanged('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: isDark ? AppColors.surfaceElevated : Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: isDark ? AppColors.border : AppColors.lightBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: isDark ? AppColors.border : AppColors.lightBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDark ? AppColors.primaryLight : AppColors.primary,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _toggleFilters,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _filtersExpanded
                      ? AppColors.primary.withValues(alpha: 0.14)
                      : (isDark ? AppColors.surfaceElevated : Colors.white),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _filtersExpanded
                        ? AppColors.primary
                        : (isDark ? AppColors.border : AppColors.lightBorder),
                  ),
                ),
                child: Icon(
                  Icons.tune_rounded,
                  size: 20,
                  color: _filtersExpanded
                      ? (isDark ? AppColors.primaryLight : AppColors.primaryDark)
                      : (isDark ? AppColors.textSecondary : AppColors.lightTextSecondary),
                ),
              ),
            ),
            if (_hasActiveFilters) ...[
              const SizedBox(width: 8),
              TextButton(
                onPressed: _handleReset,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  minimumSize: const Size(0, 40),
                ),
                child: Text(
                  'Reset',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.primaryLight : AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),

        // Hub Quick Selector
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: FleetFilterBar.hubs.map((hub) {
              final isActive = widget.selectedHub.toLowerCase() == hub.key.toLowerCase();
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _FilterChipItem(
                  label: hub.label,
                  icon: Icons.location_on_outlined,
                  isSelected: isActive,
                  isDark: isDark,
                  onTap: () => widget.onHubChanged(hub.key),
                ),
              );
            }).toList(),
          ),
        ),

        // Expandable filters
        SizeTransition(
          sizeFactor: _expandAnimation,
          alignment: Alignment.topCenter,
          child: FadeTransition(
            opacity: _expandAnimation,
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionLabel(label: 'Sort by', isDark: isDark),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: FleetFilterBar.sortOptions.map((opt) {
                        final isActive = widget.sortBy == opt.key;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _FilterChipItem(
                            label: opt.label,
                            icon: opt.icon,
                            isSelected: isActive,
                            isDark: isDark,
                            onTap: () {
                              widget.onSortChanged(opt.key);
                              if (_filtersExpanded) _toggleFilters();
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  _SectionLabel(label: 'Category', isDark: isDark),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: FleetFilterBar.categories.map((cat) {
                        final isActive = widget.selectedCategory.toLowerCase() == cat.toLowerCase();
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _FilterChipItem(
                            label: cat == 'all' ? 'All Types' : cat.toUpperCase(),
                            isSelected: isActive,
                            isDark: isDark,
                            onTap: () {
                              widget.onCategoryChanged(cat);
                              if (_filtersExpanded) _toggleFilters();
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  _SectionLabel(label: 'Transmission', isDark: isDark),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: FleetFilterBar.transmissions.map((tr) {
                        final isActive = widget.selectedTransmission.toLowerCase() == tr.toLowerCase();
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _FilterChipItem(
                            label: tr == 'all' ? 'All' : tr,
                            isSelected: isActive,
                            isDark: isDark,
                            onTap: () {
                              widget.onTransmissionChanged(tr);
                              if (_filtersExpanded) _toggleFilters();
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.label,
    this.icon,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : (isDark ? AppColors.surfaceElevated : Colors.white),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : (isDark ? AppColors.border : AppColors.lightBorder),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: isSelected
                    ? Colors.white
                    : (isDark ? AppColors.textSecondary : AppColors.lightTextSecondary),
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : (isDark ? AppColors.textPrimary : AppColors.lightTextPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final bool isDark;

  const _SectionLabel({required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: isDark ? AppColors.textSecondary : AppColors.lightTextSecondary,
      ),
    );
  }
}
