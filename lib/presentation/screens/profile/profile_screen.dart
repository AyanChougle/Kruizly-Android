import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../state/app_providers.dart';
import '../../state/auth_provider.dart';
import '../../state/profile_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/glass_card.dart';
import 'components/profile_header.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _showEditProfileModal(BuildContext context, WidgetRef ref) {
    final user = ref.read(authProvider).user;
    final nameController = TextEditingController(text: user?.name ?? '');
    final phoneController = TextEditingController(text: user?.phone ?? '');
    final messenger = ScaffoldMessenger.of(context);
    var isSaving = false;
    String? errorText;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.themeSurface,
      barrierColor: Colors.black54,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: ctx.themeBorderLight,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Edit Profile',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: ctx.themeTextPrimary,
                      ),
                    ),
                    IconButton(
                      onPressed: isSaving ? null : () => Navigator.pop(ctx),
                      icon: Icon(
                        Icons.close_rounded,
                        color: ctx.themeTextSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Full Name',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: ctx.themeTextSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,
                  enabled: !isSaving,
                  style: TextStyle(color: ctx.themeTextPrimary, fontSize: 14.5),
                  decoration: const InputDecoration(
                    hintText: 'Enter your full name',
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Phone Number',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: ctx.themeTextSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  enabled: !isSaving,
                  style: TextStyle(color: ctx.themeTextPrimary, fontSize: 14.5),
                  decoration: const InputDecoration(
                    hintText: 'Enter 10-digit mobile number',
                  ),
                ),
                if (errorText != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    errorText!,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: isSaving ? null : () => Navigator.pop(ctx),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: isSaving
                            ? null
                            : () async {
                                final name = nameController.text.trim();
                                final phone = phoneController.text.trim();
                                if (name.isEmpty) {
                                  setSheetState(() {
                                    errorText = 'Please enter your name.';
                                  });
                                  return;
                                }
                                setSheetState(() {
                                  isSaving = true;
                                  errorText = null;
                                });
                                final ok = await ref
                                    .read(profileProvider.notifier)
                                    .updateProfile(name: name, phone: phone);
                                if (!ctx.mounted) return;
                                if (ok) {
                                  Navigator.pop(ctx);
                                  messenger.showSnackBar(
                                    const SnackBar(
                                      backgroundColor: AppColors.success,
                                      content: Text('Profile updated.'),
                                    ),
                                  );
                                } else {
                                  final err =
                                      ref.read(profileProvider).errorMessage;
                                  setSheetState(() {
                                    isSaving = false;
                                    errorText =
                                        err ?? 'Could not update profile.';
                                  });
                                }
                              },
                        child: isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Save Changes'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    ).whenComplete(() {
      nameController.dispose();
      phoneController.dispose();
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    if (!authState.isAuthenticated) {
      return Scaffold(
        backgroundColor: context.themeBackground,
        appBar: AppBar(
          backgroundColor: context.themeBackground,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            tooltip: 'Back to Home',
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 19,
              color: isDark
                  ? AppColors.textPrimary
                  : AppColors.lightTextPrimary,
            ),
            onPressed: () => context.go('/home'),
          ),
          title: Text(
            'Account',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppColors.textPrimary
                  : AppColors.lightTextPrimary,
            ),
          ),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    size: 56,
                    color: AppColors.primaryLight,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Sign In to Your Kruzly Account',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textPrimary
                        : AppColors.lightTextPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Manage your profile, upload driving license & KYC, and track your rental bookings and invoices.',
                  style: TextStyle(
                    color: isDark
                        ? AppColors.textSecondary
                        : AppColors.lightTextSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomButton(
                      text: 'Sign In',
                      width: 140,
                      onPressed: () => context.push('/sign-in'),
                    ),
                    const SizedBox(width: 12),
                    CustomButton(
                      text: 'Sign Up',
                      width: 140,
                      isOutlined: true,
                      onPressed: () => context.push('/sign-up'),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      _buildSwitchTile(
                        icon: isDark
                            ? Icons.dark_mode_outlined
                            : Icons.light_mode_outlined,
                        title: 'Dark Mode',
                        subtitle: isDark ? 'Dark appearance' : 'Light appearance',
                        value: isDark,
                        isDark: isDark,
                        onChanged: (val) {
                          ref
                              .read(themeModeProvider.notifier)
                              .setTheme(val ? ThemeMode.dark : ThemeMode.light);
                        },
                      ),
                      Divider(
                        color: isDark ? AppColors.border : AppColors.lightBorder,
                        height: 1,
                      ),
                      _buildMenuTile(
                        icon: Icons.support_agent_outlined,
                        title: 'Contact & Concierge Support',
                        subtitle: '24/7 assistance for bookings & inquiries',
                        isDark: isDark,
                        onTap: () => context.push('/contact'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final user = authState.user!;
    final profileState = ref.watch(profileProvider);
    final kycStatus = profileState.kyc?.overallStatus ?? 'pending';

    return Scaffold(
      backgroundColor: context.themeBackground,
      appBar: AppBar(
        backgroundColor: context.themeBackground,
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
          'My Account',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
          ),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: isDark ? AppColors.surface : AppColors.lightSurface,
        onRefresh: () async {
          await ref.read(authProvider.notifier).refreshProfile();
          await ref.read(profileProvider.notifier).fetchKyc();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Column(
            children: [
              ProfileHeader(
                user: user,
                kycStatus: kycStatus,
                onEditProfile: () => _showEditProfileModal(context, ref),
              ),
              const SizedBox(height: 16),
              if (kycStatus.toLowerCase() != 'approved' &&
                  kycStatus.toLowerCase() != 'verified')
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: GlassCard(
                    padding: const EdgeInsets.all(14),
                    borderColor: AppColors.warning.withValues(alpha: 0.4),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          color: AppColors.warning,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Complete KYC Verification',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.warning,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Upload license & Aadhaar for faster pickup.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.themeTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: () => context.push('/kyc'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.warning,
                            foregroundColor: Colors.black,
                            minimumSize: const Size(0, 36),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                          ),
                          child: const Text(
                            'Verify',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              GlassCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    _buildSwitchTile(
                      icon: isDark
                          ? Icons.dark_mode_outlined
                          : Icons.light_mode_outlined,
                      title: 'Dark Mode',
                      subtitle: isDark ? 'Dark appearance' : 'Light appearance',
                      value: isDark,
                      isDark: isDark,
                      onChanged: (val) {
                        ref
                            .read(themeModeProvider.notifier)
                            .setTheme(val ? ThemeMode.dark : ThemeMode.light);
                      },
                    ),
                    Divider(
                      color: isDark ? AppColors.border : AppColors.lightBorder,
                      height: 1,
                    ),
                    _buildMenuTile(
                      icon: Icons.luggage_outlined,
                      title: 'My Trips & Invoices',
                      subtitle: 'View upcoming bookings, status & tax invoices',
                      isDark: isDark,
                      onTap: () => context.go('/trips'),
                    ),
                    Divider(
                      color: isDark ? AppColors.border : AppColors.lightBorder,
                      height: 1,
                    ),
                    _buildMenuTile(
                      icon: Icons.badge_outlined,
                      title: 'KYC Document Verification',
                      subtitle: 'Driving License, Aadhaar, PAN',
                      isDark: isDark,
                      onTap: () => context.push('/kyc'),
                    ),
                    Divider(
                      color: isDark ? AppColors.border : AppColors.lightBorder,
                      height: 1,
                    ),
                    _buildMenuTile(
                      icon: Icons.support_agent_outlined,
                      title: 'Contact Concierge',
                      subtitle: 'Send an inquiry or get booking assistance',
                      isDark: isDark,
                      onTap: () => context.push('/contact'),
                    ),
                    Divider(
                      color: isDark ? AppColors.border : AppColors.lightBorder,
                      height: 1,
                    ),
                    _buildMenuTile(
                      icon: Icons.phone_in_talk_outlined,
                      title: '24x7 Concierge Helpline',
                      subtitle: '${AppConfig.supportPhone} (Tap to Call)',
                      isDark: isDark,
                      onTap: () async {
                        final cleanPhone = AppConfig.supportPhone.replaceAll(
                          RegExp(r'\s+'),
                          '',
                        );
                        final uri = Uri.parse('tel:$cleanPhone');
                        if (await canLaunchUrl(uri)) await launchUrl(uri);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'Sign Out',
                isOutlined: true,
                backgroundColor: AppColors.error,
                textColor: AppColors.error,
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: isDark
                          ? AppColors.surface
                          : AppColors.lightSurface,
                      title: Text(
                        'Sign Out?',
                        style: TextStyle(
                          color: isDark
                              ? AppColors.textPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                      content: Text(
                        'Are you sure you want to sign out of your Kruzly account?',
                        style: TextStyle(
                          color: isDark
                              ? AppColors.textSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.error,
                          ),
                          child: const Text('Sign Out'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await ref.read(authProvider.notifier).signOut();
                    if (context.mounted) context.go('/home');
                  }
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDark = true,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: isDark
              ? AppColors.textSecondary
              : AppColors.lightTextSecondary,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 14,
        color: AppColors.textMuted,
      ),
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool isDark = true,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: isDark
              ? AppColors.textSecondary
              : AppColors.lightTextSecondary,
        ),
      ),
      trailing: Switch.adaptive(
        value: value,
        activeTrackColor: AppColors.primary,
        onChanged: onChanged,
      ),
    );
  }
}
