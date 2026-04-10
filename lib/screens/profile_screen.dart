import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../services/supabase_service.dart';
import '../routes/app_routes.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;
  String _name = '';
  String _email = '';
  String _tier = 'free';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final user = SupabaseService.currentUser;
      final response = await SupabaseService.getProfile();
      if (mounted) {
        setState(() {
          _name  = response['name']  ?? user?.email ?? 'User';
          _email = response['email'] ?? user?.email ?? '';
          _tier  = response['subscription_tier'] ?? 'free';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Avatar: initials from name ─────────────────────
  String get _initials {
    final parts = _name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return _name.isNotEmpty ? _name[0].toUpperCase() : '?';
  }

  Color get _tierColor {
    switch (_tier) {
      case 'elite': return const Color(0xFFFFD700);
      case 'pro':   return const Color(0xFF1E88E5);
      default:      return const Color(0xFFCCCCCC);
    }
  }

  String get _tierLabel {
    switch (_tier) {
      case 'elite': return '👑 Elite';
      case 'pro':   return '⭐ Pro';
      default:      return '🆓 Free';
    }
  }

  // ── Delete Account ─────────────────────────────────
  void _confirmDeleteAccount() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          '⚠️ Delete Account?',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: Colors.redAccent,
          ),
        ),
        content: Text(
          'This will permanently delete your account, all your worlds, characters, and chapters. This cannot be undone.',
          style: TextStyle(
            fontSize: 14.sp,
            color: const Color(0xFF666666),
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontSize: 14.sp,
                color: const Color(0xFF888888),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _deleteAccount();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            child: Text(
              'Delete Everything',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAccount() async {
    try {
      await SupabaseService.deleteAccount();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.onboarding,
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting account: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F9FF),
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: 18.sp,
            color: Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Profile',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w800,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(20.w),
              child: Column(
                children: [

                  // ── Avatar + Name + Tier ───────────
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(24.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: const Color(0xFFEDEDED)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 12,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Avatar circle
                        Container(
                          width: 80.w,
                          height: 80.h,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E88E5),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              _initials,
                              style: TextStyle(
                                fontSize: 28.sp,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 14.h),

                        // Name
                        Text(
                          _name,
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF111111),
                          ),
                        ),
                        SizedBox(height: 4.h),

                        // Email
                        Text(
                          _email,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: const Color(0xFF888888),
                          ),
                        ),
                        SizedBox(height: 12.h),

                        // Tier badge
                        GestureDetector(
                          onTap: () async {
                            await Navigator.pushNamed(
                                context, AppRoutes.subscription);
                            _loadProfile();
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: _tierColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(color: _tierColor),
                            ),
                            child: Text(
                              _tierLabel,
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w700,
                                color: _tier == 'elite'
                                    ? const Color(0xFFB8860B)
                                    : _tier == 'pro'
                                        ? const Color(0xFF1E88E5)
                                        : const Color(0xFF888888),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20.h),

                  // ── Settings ───────────────────────
                  _sectionHeader('Settings'),
                  _settingsTile(
                    icon: Icons.star_outline,
                    iconColor: const Color(0xFF1E88E5),
                    title: 'Subscription',
                    subtitle: 'Manage your plan',
                    onTap: () async {
                      await Navigator.pushNamed(
                          context, AppRoutes.subscription);
                      _loadProfile();
                    },
                  ),
                  _settingsTile(
                    icon: Icons.lock_outline,
                    iconColor: const Color(0xFF1E88E5),
                    title: 'Change Password',
                    subtitle: 'Update your password',
                    onTap: () => Navigator.pushNamed(
                        context, AppRoutes.setNewPassword),
                  ),

                  SizedBox(height: 20.h),

                  // ── Account ────────────────────────
                  _sectionHeader('Account'),
                  _settingsTile(
                    icon: Icons.logout,
                    iconColor: const Color(0xFF888888),
                    title: 'Log Out',
                    subtitle: 'Sign out of your account',
                    onTap: () async {
                      await SupabaseService.logout();
                      if (context.mounted) {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          AppRoutes.onboarding,
                          (route) => false,
                        );
                      }
                    },
                  ),

                  SizedBox(height: 20.h),

                  // ── Danger Zone ────────────────────
                  _sectionHeader('Danger Zone'),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
                    ),
                    child: _settingsTile(
                      icon: Icons.delete_forever_outlined,
                      iconColor: Colors.redAccent,
                      title: 'Delete Account',
                      subtitle: 'Permanently delete everything',
                      titleColor: Colors.redAccent,
                      onTap: _confirmDeleteAccount,
                      showBorder: false,
                    ),
                  ),

                  SizedBox(height: 40.h),

                  // ── App version ────────────────────
                  Text(
                    'Dreamtale v1.0.0',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xFFCCCCCC),
                    ),
                  ),
                  SizedBox(height: 8.h),
                ],
              ),
            ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF888888),
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? titleColor,
    bool showBorder = true,
  }) {
    return Container(
      decoration: showBorder
          ? BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: const Color(0xFFEDEDED)),
            )
          : null,
      margin: showBorder ? EdgeInsets.only(bottom: 10.h) : EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 40.w,
          height: 40.h,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(icon, color: iconColor, size: 20.sp),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: titleColor ?? const Color(0xFF111111),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12.sp,
            color: const Color(0xFF888888),
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 14.sp,
          color: const Color(0xFFAAAAAA),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
      ),
    );
  }
}
