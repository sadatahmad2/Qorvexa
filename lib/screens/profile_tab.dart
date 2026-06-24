import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:brandsip/theme/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:brandsip/screens/login_screen.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  void _showSettingSheet(BuildContext context, String type) {
    Widget content;
    if (type == 'company') {
      content = const _CompanyDetailsSheet();
    } else if (type == 'security') {
      content = const _SecuritySheet();
    } else if (type == 'notifications') {
      content = const _NotificationsSheet();
    } else if (type == 'help') {
      content = _HelpCenterSheet(
        onContactSupport: () {
          Navigator.pop(context); // Close FAQ sheet
          // Wait briefly then show VIP Support sheet
          Future.delayed(const Duration(milliseconds: 300), () {
            if (context.mounted) {
              _showSettingSheet(context, 'vip');
            }
          });
        },
      );
    } else {
      content = const _VIPChatSheet();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black87.withValues(alpha: 0.8),
      builder: (context) => content,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              const SizedBox(height: 20),
              _buildProfileHeader(),
              const SizedBox(height: 40),
              _buildSectionTitle('ACCOUNT SETTINGS'),
              _buildSettingTile(
                context,
                LucideIcons.building,
                'Company Details',
                'Manage business information',
                () => _showSettingSheet(context, 'company'),
              ),
              _buildSettingTile(
                context,
                LucideIcons.shieldCheck,
                'Security',
                'Password & Two-factor auth',
                () => _showSettingSheet(context, 'security'),
              ),
              _buildSettingTile(
                context,
                LucideIcons.bell,
                'Notifications',
                'Order & delivery alerts',
                () => _showSettingSheet(context, 'notifications'),
              ),
              const SizedBox(height: 32),
              _buildSectionTitle('SUPPORT'),
              _buildSettingTile(
                context,
                LucideIcons.helpCircle,
                'Help Center',
                'FAQs & Documentation',
                () => _showSettingSheet(context, 'help'),
              ),
              _buildSettingTile(
                context,
                LucideIcons.headphones,
                'VIP Support',
                'Priority concierge service',
                () => _showSettingSheet(context, 'vip'),
              ),
              const SizedBox(height: 40),
              _buildLogoutButton(context),
              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    final user = Supabase.instance.client.auth.currentUser;
    final userMetadata = user?.userMetadata ?? {};
    final email = user?.email ?? 'No email';
    final name = userMetadata['full_name'] ?? userMetadata['name'] ?? 'Guest User';
    final avatarUrl = userMetadata['avatar_url'] ?? userMetadata['picture'] ?? 'https://images.unsplash.com/photo-1560250097-0b93528c311a?auto=format&fit=crop&q=80&w=1000';

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.premiumGradient,
          ),
          child: CircleAvatar(
            radius: 60,
            backgroundImage: NetworkImage(avatarUrl),
          ),
        ).animate().fadeIn().scale(),
        const SizedBox(height: 20),
        Text(
          name,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.silver),
        ),
        Text(
          email,
          style: const TextStyle(color: Colors.white38, fontSize: 14),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.amber.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.crown, color: Colors.amber, size: 12),
              SizedBox(width: 6),
              Text('VIP MEMBER', style: TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(fontSize: 12, letterSpacing: 2, color: Colors.white24, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildSettingTile(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.white38)),
                ],
              ),
            ),
            const Icon(LucideIcons.chevronRight, color: Colors.white24, size: 20),
          ],
        ),
      ),
    ).animate().fadeIn().slideX(begin: 0.05);
  }

  Widget _buildLogoutButton(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        try {
          await Supabase.instance.client.auth.signOut();
        } catch (e) {
          debugPrint('Logout Error: $e');
        }
        if (context.mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const LoginScreen()),
            (route) => false,
          );
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.red.withValues(alpha: 0.1)),
        ),
        child: const Center(
          child: Text(
            'Logout Account',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// PREMIUM GLASSMORPHIC BOTTOM SHEET SHELL
// -------------------------------------------------------------
class _PremiumSheetShell extends StatelessWidget {
  final String title;
  final Widget child;
  final double heightFactor;

  const _PremiumSheetShell({
    required this.title,
    required this.child,
    this.heightFactor = 0.8,
  });

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Container(
        height: MediaQuery.of(context).size.height * heightFactor,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          border: Border(
            top: BorderSide(color: Colors.white12),
            left: BorderSide(color: Colors.white10),
            right: BorderSide(color: Colors.white10),
          ),
        ),
        child: Column(
          children: [
            // Slide indicator
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              height: 4,
              width: 40,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.silver,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(LucideIcons.x, color: Colors.white60),
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white10, height: 1),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// 1. COMPANY DETAILS SHEET
// -------------------------------------------------------------
class _CompanyDetailsSheet extends StatefulWidget {
  const _CompanyDetailsSheet();

  @override
  State<_CompanyDetailsSheet> createState() => _CompanyDetailsSheetState();
}

class _CompanyDetailsSheetState extends State<_CompanyDetailsSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _gstinController;
  late TextEditingController _addressController;
  String _businessType = 'Hotel & Hospitality';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: 'Grand Royale Resorts');
    _gstinController = TextEditingController(text: '27AAAAA1111A1Z1');
    _addressController = TextEditingController(text: 'Marine Drive, Mumbai - 400021');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _gstinController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() => _isLoading = false);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(LucideIcons.checkCircle, color: Colors.green),
              SizedBox(width: 12),
              Text('Company Details saved successfully!'),
            ],
          ),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.all(24),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return _PremiumSheetShell(
      title: 'Company Details',
      heightFactor: 0.8,
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _buildInputField('Company Name', _nameController, LucideIcons.building2),
            const SizedBox(height: 20),
            _buildBusinessTypeSelector(),
            const SizedBox(height: 20),
            _buildInputField('GSTIN / Tax ID', _gstinController, LucideIcons.fileText),
            const SizedBox(height: 20),
            _buildInputField('Registered Address', _addressController, LucideIcons.mapPin, maxLines: 3),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(
    String label,
    TextEditingController controller,
    IconData icon, {
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.white60, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white),
          validator: (value) => value == null || value.trim().isEmpty ? 'Required field' : null,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.03),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Colors.white10),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBusinessTypeSelector() {
    final types = ['Hotel & Hospitality', 'Corporate Office', 'Premium Event', 'Private Lounge'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Business Type',
          style: TextStyle(fontSize: 14, color: Colors.white60, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: types.map((type) {
            final isSelected = _businessType == type;
            return ChoiceChip(
              label: Text(type),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() => _businessType = type);
                }
              },
              backgroundColor: Colors.white.withValues(alpha: 0.03),
              selectedColor: AppColors.primary.withValues(alpha: 0.2),
              checkmarkColor: AppColors.accent,
              labelStyle: TextStyle(
                color: isSelected ? AppColors.silver : Colors.white60,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: isSelected ? AppColors.primary : Colors.white10),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// -------------------------------------------------------------
// 2. SECURITY SHEET
// -------------------------------------------------------------
class _SecuritySheet extends StatefulWidget {
  const _SecuritySheet();

  @override
  State<_SecuritySheet> createState() => _SecuritySheetState();
}

class _SecuritySheetState extends State<_SecuritySheet> {
  bool _twoFactor = false;
  bool _biometrics = true;
  bool _isLoading = false;
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  void _updateSecurity() {
    setState(() => _isLoading = true);
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() => _isLoading = false);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(LucideIcons.checkCircle, color: Colors.green),
              SizedBox(width: 12),
              Text('Security settings updated successfully!'),
            ],
          ),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.all(24),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return _PremiumSheetShell(
      title: 'Security Settings',
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildToggleOption(
            'Biometric Login',
            'Use FaceID / TouchID for quick authentication',
            _biometrics,
            (v) => setState(() => _biometrics = v),
          ),
          const SizedBox(height: 12),
          _buildToggleOption(
            'Two-Factor Authentication',
            'Secure your transactions with dynamic SMS codes',
            _twoFactor,
            (v) => setState(() => _twoFactor = v),
          ),
          const SizedBox(height: 32),
          const Text(
            'Change Corporate Password',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.silver),
          ),
          const SizedBox(height: 16),
          _buildPasswordField('Current Password', _currentPasswordController),
          const SizedBox(height: 16),
          _buildPasswordField('New Secure Password', _newPasswordController),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _updateSecurity,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Text('Update Settings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleOption(String title, String desc, bool val, ValueChanged<bool> onChange) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 4),
                Text(desc, style: const TextStyle(fontSize: 11, color: Colors.white38)),
              ],
            ),
          ),
          Switch(
            value: val,
            onChanged: onChange,
            activeThumbColor: AppColors.accent,
            activeTrackColor: AppColors.primary.withValues(alpha: 0.4),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      obscureText: true,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white38),
        prefixIcon: const Icon(LucideIcons.lock, color: AppColors.primary, size: 20),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.03),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.white10),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// 3. NOTIFICATIONS SHEET
// -------------------------------------------------------------
class _NotificationsSheet extends StatefulWidget {
  const _NotificationsSheet();

  @override
  State<_NotificationsSheet> createState() => _NotificationsSheetState();
}

class _NotificationsSheetState extends State<_NotificationsSheet> {
  bool _orderUpdates = true;
  bool _deliveryAlerts = true;
  bool _invoices = false;
  bool _offers = true;

  void _toastPreference(String item, bool val) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$item ${val ? "enabled" : "disabled"}'),
        duration: const Duration(milliseconds: 500),
        backgroundColor: AppColors.surfaceLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 100),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _PremiumSheetShell(
      title: 'Alert Preferences',
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildToggleTile(
            LucideIcons.package2,
            'Order Updates',
            'Receive real-time push alerts on your customization and draft reviews.',
            _orderUpdates,
            (v) {
              setState(() => _orderUpdates = v);
              _toastPreference('Order Updates', v);
            },
          ),
          const SizedBox(height: 16),
          _buildToggleTile(
            LucideIcons.truck,
            'Delivery Alerts',
            'Get instant updates during active cargo transport and dispatch events.',
            _deliveryAlerts,
            (v) {
              setState(() => _deliveryAlerts = v);
              _toastPreference('Delivery alerts', v);
            },
          ),
          const SizedBox(height: 16),
          _buildToggleTile(
            LucideIcons.receipt,
            'Invoices & Statement',
            'Automatically email billing reports and corporate credit updates.',
            _invoices,
            (v) {
              setState(() => _invoices = v);
              _toastPreference('Billing emails', v);
            },
          ),
          const SizedBox(height: 16),
          _buildToggleTile(
            LucideIcons.sparkles,
            'VIP Promotions',
            'Early access to limited label designers and volume discounts.',
            _offers,
            (v) {
              setState(() => _offers = v);
              _toastPreference('Partnership offers', v);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildToggleTile(IconData icon, String title, String desc, bool val, ValueChanged<bool> onChange) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.accent, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(desc, style: const TextStyle(fontSize: 12, color: Colors.white38)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Switch(
            value: val,
            onChanged: onChange,
            activeThumbColor: AppColors.accent,
            activeTrackColor: AppColors.primary.withValues(alpha: 0.4),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// 4. HELP CENTER SHEET
// -------------------------------------------------------------
class _HelpCenterSheet extends StatefulWidget {
  final VoidCallback onContactSupport;
  const _HelpCenterSheet({required this.onContactSupport});

  @override
  State<_HelpCenterSheet> createState() => _HelpCenterSheetState();
}

class _HelpCenterSheetState extends State<_HelpCenterSheet> {
  int _expandedIndex = -1;

  final List<Map<String, String>> _faqs = [
    {
      'question': 'How fast is custom order delivery?',
      'answer': 'Custom-branded orders are processed immediately. Production takes 2-3 business days, and premium delivery takes 1-2 business days depending on your location.'
    },
    {
      'question': 'What is the Minimum Order Quantity (MOQ)?',
      'answer': 'For customized glass/PET branding, the MOQ is 10 cases (240 bottles) for 500ml and 1L variants.'
    },
    {
      'question': 'Can I upload my own SVG/PNG logo?',
      'answer': 'Absolutely! Step 3 of the Design Studio supports uploading high-resolution SVG, PNG, and PDF formats.'
    },
    {
      'question': 'Is the water filtered using reverse osmosis?',
      'answer': 'Yes, Qorvexa water undergoes 7-stage premium purification including RO, UV, and mineralization for a pristine natural taste.'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return _PremiumSheetShell(
      title: 'Help Center',
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Frequently Asked Questions',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.silver),
          ),
          const SizedBox(height: 16),
          ...List.generate(_faqs.length, (index) {
            final isExpanded = _expandedIndex == index;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.03),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isExpanded ? AppColors.primary.withValues(alpha: 0.3) : Colors.white10),
              ),
              child: Column(
                children: [
                  ListTile(
                    title: Text(
                      _faqs[index]['question']!,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: isExpanded ? AppColors.accent : AppColors.silver,
                      ),
                    ),
                    trailing: Icon(
                      isExpanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                      color: isExpanded ? AppColors.accent : Colors.white30,
                    ),
                    onTap: () {
                      setState(() {
                        _expandedIndex = isExpanded ? -1 : index;
                      });
                    },
                  ),
                  if (isExpanded)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Text(
                        _faqs[index]['answer']!,
                        style: const TextStyle(fontSize: 13, color: Colors.white60, height: 1.4),
                      ),
                    ),
                ],
              ),
            );
          }),
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.premiumGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Icon(LucideIcons.headphones, color: Colors.white, size: 28),
                const SizedBox(height: 12),
                const Text(
                  'Still have questions?',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Connect with a luxury brand assistant immediately.',
                  style: TextStyle(fontSize: 12, color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: widget.onContactSupport,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Contact VIP Support', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// 5. VIP SUPPORT SHEET (CONCIERGE CHATBOT SIMULATOR)
// -------------------------------------------------------------
class _VIPChatSheet extends StatefulWidget {
  const _VIPChatSheet();

  @override
  State<_VIPChatSheet> createState() => _VIPChatSheetState();
}

class _VIPChatSheetState extends State<_VIPChatSheet> {
  final List<Map<String, dynamic>> _messages = [
    {
      'sender': 'Arthur',
      'text': 'Greetings. Welcome to Qorvexa VIP Concierge. How may I assist your establishment today?',
      'isUser': false,
      'time': '12:22 PM',
    }
  ];
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;

  void _sendMessage() {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({
        'sender': 'You',
        'text': text,
        'isUser': true,
        'time': '12:22 PM',
      });
      _chatController.clear();
      _isTyping = true;
    });

    _scrollToBottom();

    // Simulated luxury chatbot assistant reply
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;

      String replyText = "Understood. I am coordinating with our logistics director to prioritize this for you.";
      final query = text.toLowerCase();
      if (query.contains('order') || query.contains('delivery') || query.contains('track')) {
        replyText = "I will check the status of your latest batch immediately. It is currently in transit and scheduled to arrive today.";
      } else if (query.contains('price') || query.contains('cost') || query.contains('discount')) {
        replyText = "For bulk corporate credits and custom volume pricing, your account executive will send an updated quote within the hour.";
      } else if (query.contains('hello') || query.contains('hi') || query.contains('hey')) {
        replyText = "It is an honor to serve you. How can I facilitate your hospitality logistics today?";
      }

      setState(() {
        _messages.add({
          'sender': 'Arthur',
          'text': replyText,
          'isUser': false,
          'time': '12:22 PM',
        });
        _isTyping = false;
      });
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _chatController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _PremiumSheetShell(
      title: 'VIP Support',
      child: Column(
        children: [
          // Rep Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            color: Colors.white.withValues(alpha: 0.01),
            child: Row(
              children: [
                Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.premiumGradient),
                      child: const CircleAvatar(
                        radius: 20,
                        backgroundImage: NetworkImage('https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&q=80&w=100'),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        height: 12,
                        width: 12,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.surface, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Arthur Pendelton', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text('Dedicated Brand Concierge', style: TextStyle(fontSize: 11, color: Colors.white38)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _callConcierge(),
                  icon: const Icon(LucideIcons.phone, color: AppColors.accent),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white10, height: 1),
          // Chat Messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(24),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['isUser'] as bool;
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    decoration: BoxDecoration(
                      color: isUser ? AppColors.primary : Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(20),
                        topRight: const Radius.circular(20),
                        bottomLeft: isUser ? const Radius.circular(20) : Radius.zero,
                        bottomRight: isUser ? Radius.zero : const Radius.circular(20),
                      ),
                      border: isUser ? null : Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg['text'] as String,
                          style: const TextStyle(fontSize: 14, color: Colors.white, height: 1.3),
                        ),
                        const SizedBox(height: 4),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: Text(
                            msg['time'] as String,
                            style: const TextStyle(fontSize: 9, color: Colors.white30),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // Typing Indicator
          if (_isTyping)
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    SizedBox(
                      height: 12,
                      width: 12,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white24),
                    ),
                    SizedBox(width: 8),
                    Text('Arthur is typing...', style: TextStyle(fontSize: 11, color: Colors.white38)),
                  ],
                ),
              ),
            ),
          // Text Input Bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            decoration: const BoxDecoration(
              color: Colors.transparent,
              border: Border(top: BorderSide(color: Colors.white10)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.03),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      controller: _chatController,
                      style: const TextStyle(color: Colors.white),
                      onSubmitted: (_) => _sendMessage(),
                      decoration: const InputDecoration(
                        hintText: 'Type your message...',
                        hintStyle: TextStyle(color: Colors.white24, fontSize: 14),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.premiumGradient,
                    ),
                    child: const Icon(LucideIcons.send, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _callConcierge() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(LucideIcons.phoneCall, color: AppColors.accent),
            SizedBox(width: 12),
            Text('Initiating call to VIP concierge...'),
          ],
        ),
        backgroundColor: AppColors.surface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(24),
      ),
    );
  }
}
