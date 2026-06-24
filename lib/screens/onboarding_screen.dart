import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:brandsip/screens/login_screen.dart';
import 'package:brandsip/theme/app_theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingData> _pages = [
    OnboardingData(
      title: 'Luxury Bottled Water\nFor Hospitality Brands',
      subtitle: 'Elevate your guest experience with private-label water crafted for elite establishments.',
      image: 'assets/onboarding/page1.png',
    ),
    OnboardingData(
      title: 'Create Custom\nBranded Bottles',
      subtitle: 'Design every detail from bottle shape to labels using our premium AI-driven studio.',
      image: 'assets/onboarding/page2.png',
    ),
    OnboardingData(
      title: 'Track Orders &\nDeliveries In Real Time',
      subtitle: 'Experience transparency with live logistics tracking and smart reordering systems.',
      image: 'assets/onboarding/page3.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background Image with Gradient Overlay
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 800),
            child: Container(
              key: ValueKey(_currentPage),
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(_pages[_currentPage].image),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    AppColors.background.withValues(alpha: 0.7),
                    BlendMode.darken,
                  ),
                ),
              ),
            ),
          ),
          
          // Ambient Glow
          Positioned(
            top: -100,
            right: -100,
            child: _AmbientGlow(color: AppColors.primary.withValues(alpha: 0.2)),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  // Logo
                  Row(
                    children: [
                      Image.asset('assets/qorvexa_logo.png', height: 40),
                      const SizedBox(width: 12),
                      const Text(
                        'QORVEXA',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 4,
                          color: AppColors.silver,
                        ),
                      ),
                    ],
                  ).animate().fadeIn().slideY(begin: -0.2),

                  const Spacer(),

                  // Content PageView
                  SizedBox(
                    height: 280,
                    child: PageView.builder(
                      controller: _pageController,
                      onPageChanged: (index) => setState(() => _currentPage = index),
                      itemCount: _pages.length,
                      itemBuilder: (context, index) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _pages[index].title,
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: AppColors.silver,
                                height: 1.1,
                              ),
                            ).animate().fadeIn().slideX(begin: 0.2),
                            const SizedBox(height: 20),
                            Text(
                              _pages[index].subtitle,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white.withValues(alpha: 0.6),
                                height: 1.5,
                              ),
                            ).animate().fadeIn(delay: 200.ms),
                          ],
                        );
                      },
                    ),
                  ),

                  // Pagination Dots
                  Row(
                    children: List.generate(_pages.length, (index) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 8),
                        height: 4,
                        width: _currentPage == index ? 30 : 10,
                        decoration: BoxDecoration(
                          color: _currentPage == index ? AppColors.primary : Colors.white24,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 40),

                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: _LuxuryButton(
                          text: 'Get Started',
                          onPressed: () {
                            if (_currentPage < _pages.length - 1) {
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.easeOut,
                              );
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const LoginScreen()),
                              );
                            }
                          },
                          isPrimary: true,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _LuxuryButton(
                          text: 'Sign In',
                          onPressed: () {
                             Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const LoginScreen()),
                              );
                          },
                          isPrimary: false,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingData {
  final String title;
  final String subtitle;
  final String image;
  OnboardingData({required this.title, required this.subtitle, required this.image});
}

class _LuxuryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isPrimary;

  const _LuxuryButton({
    required this.text,
    required this.onPressed,
    this.isPrimary = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.primary : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: isPrimary ? null : Border.all(color: Colors.white10),
          boxShadow: isPrimary ? [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          ] : null,
        ),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}

class _AmbientGlow extends StatelessWidget {
  final Color color;
  const _AmbientGlow({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 400,
      height: 400,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color,
            blurRadius: 150,
            spreadRadius: 50,
          ),
        ],
      ),
    );
  }
}
