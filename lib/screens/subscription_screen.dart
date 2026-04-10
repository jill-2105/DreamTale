import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../services/supabase_service.dart';
import '../services/fake_payment_service.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  String _currentTier = 'free';
  bool _isLoading = true;
  bool _isPurchasing = false; // ← global lock (blocks all buttons)
  String? _purchasingPlan; // ← which button shows spinner

  final Map<String, int> _tierRank = {'free': 0, 'pro': 1, 'elite': 2};

  bool _isDowngrade(String targetTier) =>
      (_tierRank[targetTier] ?? 0) < (_tierRank[_currentTier] ?? 0);

  @override
  void initState() {
    super.initState();
    _loadTier();
  }

  Future<void> _loadTier() async {
    final tier = await SupabaseService.getSubscriptionTier();
    if (mounted) {
      setState(() {
        _currentTier = tier;
        _isLoading = false;
      });
    }
  }

  // ── Purchase ───────────────────────────────────────
  Future<void> _handlePurchase(String planKey) async {
    if (_isPurchasing) return;

    setState(() {
      _isPurchasing = true;
      _purchasingPlan = planKey;
    });

    final success = await FakePaymentService.purchase(planKey);

    if (mounted) {
      setState(() {
        _isPurchasing = false;
        _purchasingPlan = null;
      });

      if (success) {
        // Reload tier from Supabase — source of truth
        await _loadTier();
        if (mounted) {
          final name = FakePaymentService.plans[planKey]!['name'];
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '🎉 Welcome to $name!',
                style: TextStyle(fontSize: 13.sp),
              ),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Purchase failed. Please try again.',
              style: TextStyle(fontSize: 13.sp),
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  // ── Restore ────────────────────────────────────────
  Future<void> _handleRestore() async {
    if (_isPurchasing) return;

    setState(() {
      _isPurchasing = true;
      _purchasingPlan = 'restore';
    });

    final restored = await FakePaymentService.restorePurchases();

    if (mounted) {
      setState(() {
        _isPurchasing = false;
        _purchasingPlan = null;
      });
      if (restored) await _loadTier();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            restored ? 'Purchases restored!' : 'No purchases to restore.',
            style: TextStyle(fontSize: 13.sp),
          ),
        ),
      );
    }
  }

  // ── Cancel / Downgrade to Free ─────────────────────
  void _handleCancel() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          'Cancel Subscription?',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF111111),
          ),
        ),
        content: Text(
          'You\'ll lose access to your current plan features at the end of the billing period.',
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
              'Keep Plan',
              style: TextStyle(fontSize: 14.sp, color: const Color(0xFF888888)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await FakePaymentService.cancelSubscription();
              await _loadTier();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Subscription cancelled.',
                      style: TextStyle(fontSize: 13.sp),
                    ),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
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
              'Cancel Plan',
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F9FF),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 22.sp, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Choose Your Plan',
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
                  Text(
                    'Unlock Your Full Story',
                    style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF111111),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Choose the plan that fits your imagination.',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: const Color(0xFF888888),
                    ),
                    textAlign: TextAlign.center,
                  ),

                  SizedBox(height: 28.h),

                  // ── Free Card ────────────────────────
                  _buildPlanCard(
                    tier: 'free',
                    label: '🆓 Free',
                    price: '\$0',
                    period: 'forever',
                    color: const Color(0xFFEEEEEE),
                    borderColor: const Color(0xFFCCCCCC),
                    labelColor: const Color(0xFF888888),
                    features: const [
                      '3 worlds',
                      '3 characters per world',
                      '5 chapters per world',
                      '5 AI generations / month',
                      'Read published stories',
                    ],
                    disabledFeatures: const [
                      'Publish stories',
                      'Custom atmosphere & era',
                      'Export as PDF',
                      'Priority AI response',
                    ],
                  ),

                  SizedBox(height: 16.h),

                  // ── Pro Card ─────────────────────────
                  _buildPlanCard(
                    tier: 'pro',
                    label: '⭐ Pro',
                    price: '\$4.99',
                    period: '/ month',
                    color: const Color(0xFF1E88E5),
                    borderColor: const Color(0xFF1E88E5),
                    labelColor: Colors.white,
                    isHighlighted: true,
                    features: const [
                      'Unlimited worlds',
                      '10 characters per world',
                      '20 chapters per world',
                      '50 AI generations / month',
                      'Publish stories',
                      'Custom atmosphere & era',
                    ],
                    disabledFeatures: const [
                      'Export as PDF',
                      'Priority AI response',
                    ],
                  ),

                  SizedBox(height: 16.h),

                  // ── Elite Card ───────────────────────
                  _buildPlanCard(
                    tier: 'elite',
                    label: '👑 Elite',
                    price: '\$9.99',
                    period: '/ month',
                    color: const Color(0xFFFFD700),
                    borderColor: const Color(0xFFFFD700),
                    labelColor: const Color(0xFF7A6000),
                    features: const [
                      'Unlimited worlds',
                      'Unlimited characters',
                      'Unlimited chapters',
                      'Unlimited AI generations',
                      'Publish stories',
                      'Custom atmosphere & era',
                      'Export as PDF',
                      'Priority AI response',
                    ],
                    disabledFeatures: const [],
                  ),

                  SizedBox(height: 24.h),

                  // ── Restore + Cancel row ─────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Restore purchases
                      GestureDetector(
                        onTap: _isPurchasing ? null : _handleRestore,
                        child: _isPurchasing && _purchasingPlan == 'restore'
                            ? SizedBox(
                                height: 14.h,
                                width: 14.w,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF1E88E5),
                                ),
                              )
                            : Text(
                                'Restore Purchases',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: const Color(0xFF1E88E5),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),

                      // Cancel — only show if not free
                      if (_currentTier != 'free') ...[
                        Text(
                          '  ·  ',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: const Color(0xFFAAAAAA),
                          ),
                        ),
                        GestureDetector(
                          onTap: _isPurchasing ? null : _handleCancel,
                          child: Text(
                            'Cancel Subscription',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.redAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),

                  SizedBox(height: 8.h),
                  Text(
                    'Cancel anytime. Billed monthly.',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xFFAAAAAA),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8.h),
                ],
              ),
            ),
    );
  }

  Widget _buildPlanCard({
    required String tier,
    required String label,
    required String price,
    required String period,
    required Color color,
    required Color borderColor,
    required Color labelColor,
    required List<String> features,
    required List<String> disabledFeatures,
    bool isHighlighted = false,
  }) {
    final isCurrentTier = _currentTier == tier;
    final isProcessing = _purchasingPlan == tier && _isPurchasing;
    final isDowngrade = _isDowngrade(tier);
    final isFree = tier == 'free';
    final isDisabled = isCurrentTier || isProcessing || isDowngrade || isFree;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: isCurrentTier ? borderColor : const Color(0xFFEDEDED),
          width: isCurrentTier ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isHighlighted
                ? const Color(0xFF1E88E5).withOpacity(0.10)
                : Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Card Header ────────────────────────────
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
            decoration: BoxDecoration(
              color: isDowngrade ? color.withOpacity(0.4) : color,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.r),
                topRight: Radius.circular(20.r),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w800,
                    color: isDowngrade
                        ? labelColor.withOpacity(0.4)
                        : labelColor,
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      price,
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w900,
                        color: isDowngrade
                            ? labelColor.withOpacity(0.4)
                            : labelColor,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(bottom: 2.h, left: 2.w),
                      child: Text(
                        period,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: isDowngrade
                              ? labelColor.withOpacity(0.3)
                              : labelColor.withOpacity(0.8),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Features + Button ──────────────────────
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                ...features.map((f) => _featureRow(f, enabled: true)),
                ...disabledFeatures.map((f) => _featureRow(f, enabled: false)),
                SizedBox(height: 16.h),

                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: ElevatedButton(
                    onPressed: isDisabled ? null : () => _handlePurchase(tier),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDisabled
                          ? const Color(0xFFEEEEEE)
                          : color == const Color(0xFFEEEEEE)
                          ? const Color(0xFF444444)
                          : color,
                      foregroundColor: isDisabled
                          ? const Color(0xFF888888)
                          : labelColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: isProcessing
                        ? SizedBox(
                            height: 20.h,
                            width: 20.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            isCurrentTier
                                ? '✓ Current Plan'
                                : isDowngrade
                                ? '🔒 Current Plan Active'
                                : isFree
                                ? '✓ Always Free'
                                : 'Upgrade to ${tier[0].toUpperCase()}${tier.substring(1)}',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _featureRow(String text, {required bool enabled}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        children: [
          Icon(
            enabled ? Icons.check_circle : Icons.cancel_outlined,
            size: 18.sp,
            color: enabled ? const Color(0xFF1E88E5) : const Color(0xFFCCCCCC),
          ),
          SizedBox(width: 10.w),
          Text(
            text,
            style: TextStyle(
              fontSize: 13.sp,
              color: enabled
                  ? const Color(0xFF333333)
                  : const Color(0xFFAAAAAA),
              decoration: enabled
                  ? TextDecoration.none
                  : TextDecoration.lineThrough,
            ),
          ),
        ],
      ),
    );
  }
}
