import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:brandsip/screens/onboarding_screen.dart';
import 'package:brandsip/screens/account_selection_screen.dart';
import 'package:brandsip/theme/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 4), () {
      if (mounted) {
        final session = Supabase.instance.client.auth.currentSession;
        final nextScreen = session != null 
            ? const AccountSelectionScreen() 
            : const OnboardingScreen();
            
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => nextScreen,
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 800),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background Gradient (Same as HomeScreen for consistency)
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.background,
                    Color(0xFF0F172A),
                    AppColors.background,
                  ],
                ),
              ),
            ),
          ),

          // Ambient Glows
          Positioned(
            top: -50,
            right: -50,
            child: _AmbientGlow(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          Positioned(
            bottom: -100,
            left: -100,
            child: _AmbientGlow(color: Colors.blue.withValues(alpha: 0.2)),
          ),

          // Center Logo and Branding
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated Logo
                Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/qorvexa_logo.png',
                    fit: BoxFit.contain,
                  ),
                )
                .animate()
                .fadeIn(duration: 1200.ms)
                .scale(begin: const Offset(0.8, 0.8), curve: Curves.easeOutBack)
                .shimmer(delay: 1500.ms, duration: 1800.ms, color: Colors.white24),

                const SizedBox(height: 40),

                // Animated Tagline
                const Text(
                  'QORVEXA',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 8,
                    color: AppColors.silver,
                  ),
                )
                .animate()
                .fadeIn(delay: 500.ms, duration: 1000.ms)
                .slideY(begin: 0.2, end: 0, curve: Curves.easeOut),

                const SizedBox(height: 12),

                const Text(
                  'CRAFTING PREMIUM WATER BRANDS',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 2,
                    color: Colors.white38,
                    fontWeight: FontWeight.w300,
                  ),
                )
                .animate()
                .fadeIn(delay: 1000.ms, duration: 1000.ms),
              ],
            ),
          ),

          // Bottom Loading Indicator (Subtle)
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 40,
                height: 2,
                child: LinearProgressIndicator(
                  backgroundColor: Colors.white10,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary.withValues(alpha: 0.5)),
                ),
              ).animate().fadeIn(delay: 1500.ms),
            ),
          ),
        ],
      ),
    );
  }
}

// Re-using the AmbientGlow from HomeScreen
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
