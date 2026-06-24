import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:brandsip/screens/main_navigation_wrapper.dart';
import 'package:brandsip/theme/app_theme.dart';

class AccountSelectionScreen extends StatelessWidget {
  const AccountSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> accountTypes = [
      {'title': 'Hotel', 'icon': LucideIcons.building, 'subtitle': 'Luxury resorts & boutique stays'},
      {'title': 'Restaurant', 'icon': LucideIcons.utensils, 'subtitle': 'Fine dining & gourmet bistro'},
      {'title': 'Cafe', 'icon': LucideIcons.coffee, 'subtitle': 'Premium artisan coffee shops'},
      {'title': 'Corporate', 'icon': LucideIcons.briefcase, 'subtitle': 'Elite offices & tech hubs'},
      {'title': 'Event Organizer', 'icon': LucideIcons.calendar, 'subtitle': 'Weddings & high-end galas'},
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  const Text(
                    'Tell us about your\nBusiness',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.silver,
                      height: 1.1,
                    ),
                  ).animate().fadeIn().slideX(begin: -0.2),
                  const SizedBox(height: 12),
                  Text(
                    'We will tailor the Qorvexa experience to your hospitality needs.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: 40),
                  Expanded(
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: accountTypes.length,
                      itemBuilder: (context, index) {
                        return _buildTypeCard(
                          context,
                          accountTypes[index]['title'],
                          accountTypes[index]['subtitle'],
                          accountTypes[index]['icon'],
                          index,
                        ).animate().fadeIn(delay: (400 + index * 100).ms).slideY(begin: 0.1);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeCard(BuildContext context, String title, String subtitle, IconData icon, int index) {
    return GestureDetector(
      onTap: () {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const MainNavigationWrapper()),
          (route) => false,
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.silver,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.4),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(LucideIcons.chevronRight, color: Colors.white24, size: 20),
          ],
        ),
      ),
    );
  }
}
