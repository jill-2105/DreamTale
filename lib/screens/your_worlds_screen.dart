import 'package:dreamtale/screens/choose_characters_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../services/supabase_service.dart';
import '../routes/app_routes.dart';
import '../constants/subscription_limits.dart';

class YourWorldsScreen extends StatefulWidget {
  const YourWorldsScreen({super.key});

  @override
  State<YourWorldsScreen> createState() => _YourWorldsScreenState();
}

class _YourWorldsScreenState extends State<YourWorldsScreen> {
  List<Map<String, dynamic>> _worlds = [];
  bool _isLoading = true;
  String _tier = 'free';

  @override
  void initState() {
    super.initState();
    _loadWorlds();
  }

  // ── Load Worlds + Tier ────────────────────────────
  Future<void> _loadWorlds() async {
    try {
      final worlds = await SupabaseService.getUserWorlds();
      final tier = await SupabaseService.getSubscriptionTier();
      if (mounted) {
        setState(() {
          _worlds = worlds;
          _tier = tier;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error loading worlds: $e',
              style: TextStyle(fontSize: 13.sp),
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  // ── Upgrade Dialog ─────────────────────────────────
  void _showUpgradeDialog(String reason) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          '⭐ Upgrade Required',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF111111),
          ),
        ),
        content: Text(
          '$reason\nUpgrade to Pro or Elite to unlock more.',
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
              'Not now',
              style: TextStyle(fontSize: 14.sp, color: const Color(0xFF888888)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await Navigator.pushNamed(context, AppRoutes.subscription);
              _loadWorlds();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E88E5),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            child: Text(
              'View Plans',
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  // ── Delete Confirmation Dialog ─────────────────────
  void _confirmDelete(Map<String, dynamic> world) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          'Delete World?',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF111111),
          ),
        ),
        content: Text(
          '"${world['title']}" and all its chapters will be permanently deleted.',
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
              style: TextStyle(fontSize: 14.sp, color: const Color(0xFF888888)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _deleteWorld(world['id'].toString());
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
              'Delete',
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  // ── Delete World ───────────────────────────────────
  Future<void> _deleteWorld(String worldId) async {
    try {
      await SupabaseService.deleteWorld(worldId);
      if (mounted) {
        setState(() {
          _worlds.removeWhere((w) => w['id'].toString() == worldId);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('World deleted.', style: TextStyle(fontSize: 13.sp)),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error deleting world: $e',
              style: TextStyle(fontSize: 13.sp),
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  // ── Check & Create World ───────────────────────────
  Future<void> _handleCreateWorld() async {
    final maxWorlds = SubscriptionLimits.get(_tier, 'max_worlds');

    if (maxWorlds != null && _worlds.length >= maxWorlds) {
      _showUpgradeDialog(
        "You've reached the $maxWorlds world limit on the free plan.",
      );
      return;
    }

    await Navigator.pushNamed(context, AppRoutes.createWorld);
    _loadWorlds();
  }

  @override
  Widget build(BuildContext context) {
    final maxWorlds = SubscriptionLimits.get(_tier, 'max_worlds');

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F9FF),
        elevation: 0,
        title: Text(
          'Your Worlds',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w800,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        actions: [
          // ── Add before the subscription badge ────────────
          IconButton(
            icon: Icon(Icons.person_outline, size: 24.sp, color: Colors.black),
            onPressed: () async {
              await Navigator.pushNamed(context, AppRoutes.profile);
              _loadWorlds(); // ← reload in case tier changed
            },
          ),

          // ── Subscription badge ───────────────────
          GestureDetector(
            onTap: () async {
              await Navigator.pushNamed(context, AppRoutes.subscription);
              _loadWorlds();
            },
            child: Container(
              margin: EdgeInsets.only(right: 8.w),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: _tier == 'elite'
                    ? const Color(0xFFFFD700).withOpacity(0.2)
                    : _tier == 'pro'
                    ? const Color(0xFF1E88E5).withOpacity(0.1)
                    : const Color(0xFFEEEEEE),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: _tier == 'elite'
                      ? const Color(0xFFFFD700)
                      : _tier == 'pro'
                      ? const Color(0xFF1E88E5)
                      : const Color(0xFFCCCCCC),
                ),
              ),
              child: Text(
                _tier == 'elite'
                    ? '👑 Elite'
                    : _tier == 'pro'
                    ? '⭐ Pro'
                    : '🆓 Free',
                style: TextStyle(
                  fontSize: 11.sp,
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
          IconButton(
            icon: Icon(Icons.logout, size: 22.sp, color: Colors.black),
            onPressed: () async {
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
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // ── Usage bar (future-proof: any tier with a limit) ─
                if (maxWorlds != null)
                  Container(
                    margin: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: const Color(0xFFEDEDED)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Worlds Used',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF444444),
                              ),
                            ),
                            Text(
                              '${_worlds.length} / $maxWorlds',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: _worlds.length >= maxWorlds
                                    ? Colors.redAccent
                                    : const Color(0xFF1E88E5),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4.r),
                          child: LinearProgressIndicator(
                            value: _worlds.length / maxWorlds,
                            minHeight: 6.h,
                            backgroundColor: const Color(0xFFE3F2FD),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _worlds.length >= maxWorlds
                                  ? Colors.redAccent
                                  : const Color(0xFF1E88E5),
                            ),
                          ),
                        ),
                        if (_worlds.length >= maxWorlds)
                          Padding(
                            padding: EdgeInsets.only(top: 6.h),
                            child: GestureDetector(
                              onTap: () async {
                                await Navigator.pushNamed(
                                  context,
                                  AppRoutes.subscription,
                                );
                                _loadWorlds();
                              },
                              child: Text(
                                '⭐ Upgrade to create more worlds',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: const Color(0xFF1E88E5),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                // ── Worlds list ────────────────────────
                Expanded(
                  child: _worlds.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.public_off,
                                size: 60.sp,
                                color: const Color(0xFFBBDEFB),
                              ),
                              SizedBox(height: 16.h),
                              Text(
                                'No worlds yet. Create one!',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  color: const Color(0xFF888888),
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.all(16.w),
                          itemCount: _worlds.length,
                          itemBuilder: (context, index) {
                            final world = _worlds[index];
                            return GestureDetector(
                              // ── FIX: await + _loadWorlds on return ──
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ChooseCharactersScreen(
                                          worldId: world['id'].toString(),
                                          world: world,
                                        ),
                                  ),
                                );
                                _loadWorlds(); // ← refresh on return
                              },
                              child: Container(
                                margin: EdgeInsets.only(bottom: 12.h),
                                padding: EdgeInsets.all(16.w),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14.r),
                                  border: Border.all(
                                    color: const Color(0xFFEDEDED),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 52.w,
                                      height: 52.h,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE3F2FD),
                                        borderRadius: BorderRadius.circular(
                                          12.r,
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.public,
                                        color: const Color(0xFF1E88E5),
                                        size: 28.sp,
                                      ),
                                    ),
                                    SizedBox(width: 14.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            world['title'] ?? '',
                                            style: TextStyle(
                                              fontSize: 15.sp,
                                              fontWeight: FontWeight.w800,
                                              color: const Color(0xFF111111),
                                            ),
                                          ),
                                          SizedBox(height: 4.h),
                                          Text(
                                            '${world['genre']} · ${world['era']}',
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: const Color(0xFF888888),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.delete_outline,
                                        color: Colors.redAccent,
                                        size: 20.sp,
                                      ),
                                      onPressed: () => _confirmDelete(world),
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      size: 14.sp,
                                      color: const Color(0xFFAAAAAA),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        onPressed: _handleCreateWorld,
        child: Icon(Icons.add, size: 26.sp),
      ),
    );
  }
}
