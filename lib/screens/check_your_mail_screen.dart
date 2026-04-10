import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../routes/app_routes.dart';
import '../services/supabase_service.dart';

class CheckYourMailPage extends StatefulWidget {
  const CheckYourMailPage({super.key});

  @override
  State<CheckYourMailPage> createState() => _CheckYourMailPageState();
}

class _CheckYourMailPageState extends State<CheckYourMailPage> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  bool _isLoading = false;
  late Map<String, dynamic> _args;
  bool _argsLoaded = false;

  String get _otp => _controllers.map((c) => c.text.toUpperCase()).join();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argsLoaded) {
      _args =
          (ModalRoute.of(context)?.settings.arguments
              as Map<String, dynamic>?) ??
          {};
      _argsLoaded = true;
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    for (final f in _focusNodes) f.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    if (_otp.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter all 6 characters')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final email = (_args['email'] ?? '').toString();
    final flow = (_args['flow'] ?? 'signup').toString();
    final password = (_args['password'] ?? '').toString();
    final name = (_args['name'] ?? '').toString();

    try {
      if (flow == 'signup') {
        final response = await Supabase.instance.client.auth.verifyOTP(
          email: email,
          token: _otp,
          type: OtpType.email,
        );

        if (response.user != null) {
          await Supabase.instance.client.auth.updateUser(
            UserAttributes(password: password),
          );
          await SupabaseService.createProfile(name, email);

          if (context.mounted) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.login,
              (route) => false,
            );
          }
        }
      } else if (flow == 'forgot') {
        final response = await Supabase.instance.client.auth.verifyOTP(
          email: email,
          token: _otp,
          type: OtpType.recovery,
        );

        if (response.user != null) {
          if (context.mounted) {
            Navigator.pushNamed(context, AppRoutes.setNewPassword);
          }
        }
      }
    } catch (e) {
      if (context.mounted) {
        String errorMsg = 'Invalid OTP. Please try again.';
        if (e.toString().contains('otp_expired')) {
          errorMsg = 'OTP has expired. Please request a new one.';
        } else if (e.toString().contains('otp_invalid')) {
          errorMsg = 'Invalid OTP. Please check and try again.';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg), backgroundColor: Colors.redAccent),
        );
      }
    }

    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _resendOtp() async {
    final email = (_args['email'] ?? '').toString();
    final flow = (_args['flow'] ?? 'signup').toString();

    try {
      if (flow == 'signup') {
        await SupabaseService.sendSignupOtp(email);
      } else {
        await SupabaseService.resetPassword(email);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTP resent! Check your email.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Resend failed: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = _argsLoaded ? (_args['email'] ?? '').toString() : '';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            children: [
              SizedBox(height: 20.h),
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: Icon(Icons.arrow_back, size: 22.sp),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              SizedBox(height: 20.h),

              Text(
                "Check Your Email",
                style: TextStyle(fontSize: 26.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8.h),
              Text(
                "We sent a 6-character code to\n$email",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14.sp, color: Colors.black54),
              ),
              SizedBox(height: 40.h),

              // 6 OTP boxes
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  6,
                  (index) => SizedBox(
                    width: 48.w,
                    child: TextField(
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.text,
                      textCapitalization: TextCapitalization.characters,
                      maxLength: 1,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                      onChanged: (value) {
                        if (value.isNotEmpty && index < 5) {
                          _focusNodes[index + 1].requestFocus();
                        } else if (value.isEmpty && index > 0) {
                          _focusNodes[index - 1].requestFocus();
                        }
                      },
                      decoration: InputDecoration(
                        counterText: '',
                        contentPadding: EdgeInsets.symmetric(vertical: 18.h),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: const BorderSide(
                            color: Color(0xFF1E7ED4),
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: const BorderSide(
                            color: Color(0xFF1E7ED4),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 40.h),

              SizedBox(
                width: double.infinity,
                height: 55.h,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E7ED4),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: _isLoading
                      ? SizedBox(
                          height: 20.h,
                          width: 20.w,
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          "Verify Code",
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              SizedBox(height: 20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Haven't got the email? ",
                    style: TextStyle(color: Colors.black54, fontSize: 14.sp),
                  ),
                  GestureDetector(
                    onTap: _resendOtp,
                    child: Text(
                      "Resend email",
                      style: TextStyle(
                        color: const Color(0xFF1E7ED4),
                        fontWeight: FontWeight.bold,
                        fontSize: 14.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
