import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final label = status.toUpperCase().replaceAll('_', ' ');

    final (Color fg, Color bg) = switch (status.toLowerCase()) {
      'confirmed' || 'approved' || 'verified' || 'paid' => (
          isDark ? const Color(0xFF34D399) : const Color(0xFF047857),
          isDark ? const Color(0x2610B981) : const Color(0xFFE6F7F0),
        ),
      'pending' || 'pending_payment' || 'under_review' => (
          isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309),
          isDark ? const Color(0x26F59E0B) : const Color(0xFFFEF5E7),
        ),
      'active' => (
          context.themePrimaryText,
          AppColors.primary.withValues(alpha: isDark ? 0.18 : 0.10),
        ),
      'completed' => (
          isDark ? const Color(0xFFC084FC) : const Color(0xFF6D28D9),
          isDark ? const Color(0x26A855F7) : const Color(0xFFF3ECFE),
        ),
      'cancelled' || 'rejected' || 'failed' => (
          context.themeError,
          AppColors.error.withValues(alpha: isDark ? 0.18 : 0.10),
        ),
      _ => (
          context.themeTextSecondary,
          context.themeSurfaceElevated,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: fg.withValues(alpha: 0.35), width: 0.9),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
