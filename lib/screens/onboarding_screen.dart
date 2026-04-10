import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../routes/app_routes.dart';
import '../services/supabase_service.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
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
        child: SafeArea(
          child: SingleChildScrollView(           // ← FIXED
            child: Column(
              children: [
                SizedBox(height: 20.h),

                // Hero image
                Image.asset(
                  'assets/images/image1.png',
                  height: 300.h,
                  fit: BoxFit.contain,
                ),

                SizedBox(height: 16.h),

                // App title
                Text(
                  'Dream Tale',
                  style: TextStyle(
                    fontSize: 48.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E88E5),
                    letterSpacing: -0.5,
                    height: 1.2,
                  ),
                ),

                // Underline bar
                Container(
                  margin: EdgeInsets.only(top: 4.h),
                  width: 200.w,
                  height: 3.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E88E5),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),

                SizedBox(height: 30.h),

                // Subtitle
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: Text(
                    'Step into infinite worlds where your imagination meets AI storytelling',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: const Color(0xFF333333),
                      height: 1.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),

                SizedBox(height: 40.h),

                // Continue as Guest button
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56.h,
                    child: ElevatedButton(
                      onPressed: () async {
                        await SupabaseService.signInAsGuest();
                        if (context.mounted) {
                          Navigator.pushNamed(context, AppRoutes.published);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E88E5),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        'Continue as Guest',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 24.h),

                // Divider
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Divider(color: Color(0xFFD0D0D0), height: 1),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Text(
                          'Or',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: const Color(0xFFAAAAAA),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Divider(color: Color(0xFFD0D0D0), height: 1),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 24.h),

                // Login & Create Account buttons
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 56.h,
                          child: OutlinedButton(
                            onPressed: () => Navigator.pushNamed(
                                context, AppRoutes.login),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF333333),
                              side: const BorderSide(
                                color: Color(0xFFE0E0E0),
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              backgroundColor: Colors.white,
                            ),
                            child: Text(
                              'Login',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: SizedBox(
                          height: 56.h,
                          child: OutlinedButton(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              AppRoutes.createAccount,
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF333333),
                              side: const BorderSide(
                                color: Color(0xFFE0E0E0),
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              backgroundColor: Colors.white,
                            ),
                            child: Text(
                              'Create Account',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 40.h),  // ← bottom breathing room
              ],
            ),
          ),
        ),
      ),
    );
  }
}
