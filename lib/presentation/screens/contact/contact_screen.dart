import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../routes/app_router.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/glass_card.dart';

class ContactScreen extends ConsumerStatefulWidget {
  const ContactScreen({super.key});

  @override
  ConsumerState<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends ConsumerState<ContactScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _messageController = TextEditingController();
  String _subject = 'General Inquiry';
  bool _isSending = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final msg = _messageController.text.trim();

    if (name.isEmpty || email.isEmpty || msg.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in Name, Email, and Message.'),
        ),
      );
      return;
    }

    setState(() => _isSending = true);
    await Future.delayed(const Duration(milliseconds: 500));

    if (mounted) {
      setState(() {
        _isSending = false;
        _nameController.clear();
        _emailController.clear();
        _phoneController.clear();
        _messageController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.success,
          content: Text(
            'Thank you! Your message has been sent to Kruzly Support.',
          ),
        ),
      );
    }
  }

  Future<void> _launchUrlStr(String urlStr) async {
    final uri = Uri.parse(urlStr);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Widget _buildFieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: context.themeTextSecondary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.themeBackground,
      appBar: AppBar(
        backgroundColor: context.themeBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            color: context.themeTextPrimary,
          ),
          onPressed: () => context.popOrHome(),
        ),
        title: Text(
          'Contact & Support',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: context.themeTextPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Need help with a booking or fleet inquiry? Reach out to our team below.',
              style: TextStyle(
                fontSize: 13.5,
                color: context.themeTextSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),

            // Message Form Card
            GlassCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Send us a message',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: context.themeTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),

                  _buildFieldLabel('Full Name *'),
                  TextField(
                    controller: _nameController,
                    style: TextStyle(
                      color: context.themeTextPrimary,
                      fontSize: 14,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Your full name',
                    ),
                  ),
                  const SizedBox(height: 12),

                  _buildFieldLabel('Email Address *'),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: TextStyle(
                      color: context.themeTextPrimary,
                      fontSize: 14,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'name@example.com',
                    ),
                  ),
                  const SizedBox(height: 12),

                  _buildFieldLabel('Phone Number'),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    style: TextStyle(
                      color: context.themeTextPrimary,
                      fontSize: 14,
                    ),
                    decoration: const InputDecoration(
                      hintText: '+91 98765 43210',
                    ),
                  ),
                  const SizedBox(height: 12),

                  _buildFieldLabel('Topic'),
                  DropdownButtonFormField<String>(
                    initialValue: _subject,
                    style: TextStyle(
                      color: context.themeTextPrimary,
                      fontSize: 14,
                    ),
                    dropdownColor: context.themeSurfaceElevated,
                    items: const [
                      DropdownMenuItem(
                        value: 'General Inquiry',
                        child: Text('General Inquiry'),
                      ),
                      DropdownMenuItem(
                        value: 'Booking Assistance',
                        child: Text('Booking Assistance'),
                      ),
                      DropdownMenuItem(
                        value: 'Corporate Rental',
                        child: Text('Corporate Rental'),
                      ),
                      DropdownMenuItem(
                        value: 'Customer Feedback',
                        child: Text('Customer Feedback'),
                      ),
                    ],
                    onChanged: (val) =>
                        setState(() => _subject = val ?? 'General Inquiry'),
                  ),
                  const SizedBox(height: 12),

                  _buildFieldLabel('Message *'),
                  TextField(
                    controller: _messageController,
                    maxLines: 4,
                    style: TextStyle(
                      color: context.themeTextPrimary,
                      fontSize: 14,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Tell us how we can help...',
                    ),
                  ),
                  const SizedBox(height: 16),

                  CustomButton(
                    text: _isSending ? 'Sending...' : 'Send Message',
                    height: 46,
                    onPressed: _isSending ? null : _sendMessage,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Direct Contact Details
            GlassCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Direct Support',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: context.themeTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),

                  _buildChannelTile(
                    icon: Icons.phone_outlined,
                    label: 'Helpline (Tap to Call)',
                    value: '+91 91671 64547',
                    valueColor: AppColors.primary,
                    onTap: () => _launchUrlStr('tel:+919167164547'),
                  ),
                  const SizedBox(height: 10),

                  _buildChannelTile(
                    icon: Icons.mail_outline_rounded,
                    label: 'Email',
                    value: 'support@kruizly.com',
                    valueColor: AppColors.primary,
                    onTap: () => _launchUrlStr('mailto:support@kruizly.com'),
                  ),
                  const SizedBox(height: 10),

                  _buildChannelTile(
                    icon: Icons.location_on_outlined,
                    label: 'Office Address',
                    value: 'Gavson Business Park, Ghansoli, Navi Mumbai',
                    onTap: () => _launchUrlStr(
                      'https://maps.google.com/?q=Gavson+Business+Park+Ghansoli',
                    ),
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: _buildSocialPill(
                          'WhatsApp',
                          Icons.chat_outlined,
                          () => _launchUrlStr('https://wa.me/919167164547'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildSocialPill(
                          'Instagram',
                          Icons.camera_alt_outlined,
                          () => _launchUrlStr('https://instagram.com/kruzly'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildSocialPill(
                          'Maps',
                          Icons.open_in_new_rounded,
                          () => _launchUrlStr(
                            'https://maps.google.com/?q=Gavson+Business+Park+Ghansoli',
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
      ),
    );
  }

  Widget _buildChannelTile({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.themeSurfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.themeBorder),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: context.themeTextMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: valueColor ?? context.themeTextPrimary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: context.themeTextMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialPill(String name, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: context.themeSurfaceElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: context.themeBorder),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: context.themeTextPrimary),
            const SizedBox(width: 5),
            Text(
              name,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: context.themeTextPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
