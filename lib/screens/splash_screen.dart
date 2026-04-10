import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../routes/app_routes.dart';
import '../services/supabase_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _scaleAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _controller.forward();
    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;

    final user = SupabaseService.currentUser;

    if (context.mounted) {
      Navigator.pushReplacementNamed(
        context,
        user != null ? AppRoutes.yourWorlds : AppRoutes.onboarding,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF5F9FF),
              Color(0xFFFFFFFF),
              Color(0xFFFFFFF8),
            ],
          ),
        ),
        child: FadeTransition(
          opacity: _fadeAnim,
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                // ── Circular Logo ──────────────────────────
                Container(
                  width: 160.w,
                  height: 160.w,         // equal = perfect circle
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFF0F4FF),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1E88E5).withOpacity(0.15),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/image1.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                SizedBox(height: 24.h),

                // ── App Name ───────────────────────────────
                Text(
                  'Dream Tale',
                  style: TextStyle(
                    fontSize: 42.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E88E5),
                    letterSpacing: -0.5,
                    height: 1.2,
                  ),
                ),

                // ── Underline Bar ──────────────────────────
                Container(
                  margin: EdgeInsets.only(top: 6.h),
                  width: 160.w,
                  height: 3.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E88E5),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),

                SizedBox(height: 16.h),

                // ── Tagline ────────────────────────────────
                Text(
                  'Where your imagination meets AI',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: const Color(0xFF888888),
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.2,
                  ),
                ),

                SizedBox(height: 60.h),

                // ── Loading Indicator ──────────────────────
                SizedBox(
                  width: 24.w,
                  height: 24.h,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      const Color(0xFF1E88E5).withOpacity(0.6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
