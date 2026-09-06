import 'dart:io';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../services/auth_service.dart';
import '../../models/app_user.dart';
import '../../core/theme.dart';

class OTPScreen extends ConsumerStatefulWidget {
  final String verificationId;
  final String phone;
  final String name;
  final UserRole role;
  final String? email;
  final String? password;
  final File? profileImage;

  const OTPScreen({
    super.key,
    required this.verificationId,
    required this.phone,
    required this.name,
    required this.role,
    this.email,
    this.password,
    this.profileImage,
  });

  @override
  ConsumerState<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends ConsumerState<OTPScreen> {
  final TextEditingController _otpController = TextEditingController();
  bool _isLoading = false;
  late String _currentVerificationId;
  
  // Timer related
  int _resendSeconds = 30;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _currentVerificationId = widget.verificationId;
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void _startTimer() {
    setState(() => _resendSeconds = 30);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds > 0) {
        setState(() => _resendSeconds--);
      } else {
        _timer?.cancel();
      }
    });
  }

  Future<void> _resendOTP() async {
    if (_resendSeconds > 0) return;
    
    setState(() => _isLoading = true);
    try {
      await ref.read(authServiceProvider).sendOTP(
        phone: widget.phone,
        onCodeSent: (verificationId) {
          if (!mounted) return;
          setState(() {
            _currentVerificationId = verificationId;
            _isLoading = false;
          });
          _startTimer();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('OTP sent again!')),
          );
        },
        onFailed: (e) {
          if (!mounted) return;
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to resend: ${e.message}')),
          );
        },
      );
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _verifyOTP() async {
    if (_otpController.text.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter 6-digit OTP')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      if (widget.email != null && widget.password != null) {
        await ref.read(authServiceProvider).signUpWithEmail(
              email: widget.email!,
              password: widget.password!,
              name: widget.name,
              phone: widget.phone,
              role: widget.role,
              profileImage: widget.profileImage,
            );
      } else {
        await ref.read(authServiceProvider).verifyOTP(
              verificationId: _currentVerificationId,
              smsCode: _otpController.text,
              name: widget.name,
              role: widget.role,
              isLogin: widget.name.isEmpty, // If name is empty, it's a login attempt
            );
      }
      
      if (!mounted) return;
      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Verification Failed: $e')),
      );
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundFresh,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: AppTheme.inkText),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primaryTeal.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.mark_email_unread_outlined, 
                size: 64, color: AppTheme.primaryTeal),
            ),
            const SizedBox(height: 32),
            Text('Verification Code', 
              style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            Text(
              'We have sent the code verification to\n+91 ${widget.phone}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.inkSoft, height: 1.5),
            ),
            const SizedBox(height: 48),
            PinCodeTextField(
              appContext: context,
              length: 6,
              controller: _otpController,
              keyboardType: TextInputType.number,
              animationType: AnimationType.fade,
              cursorColor: AppTheme.primaryTeal,
              pinTheme: PinTheme(
                shape: PinCodeFieldShape.box,
                borderRadius: BorderRadius.circular(12),
                fieldHeight: 56,
                fieldWidth: 46,
                activeColor: AppTheme.primaryTeal,
                selectedColor: AppTheme.primaryTeal,
                inactiveColor: AppTheme.borderDivider,
                activeFillColor: Colors.white,
                selectedFillColor: Colors.white,
                inactiveFillColor: Colors.white,
              ),
              enableActiveFill: true,
              onChanged: (value) {},
            ),
            const SizedBox(height: 32),
            if (_resendSeconds > 0)
              Text(
                'Resend code in 00:${_resendSeconds.toString().padLeft(2, '0')}',
                style: const TextStyle(color: AppTheme.inkSoft, fontWeight: FontWeight.w500),
              )
            else
              GestureDetector(
                onTap: _resendOTP,
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(color: AppTheme.inkText, fontSize: 14),
                    children: [
                      TextSpan(text: "Didn't receive the code? "),
                      TextSpan(
                        text: 'Resend',
                        style: TextStyle(
                          color: AppTheme.primaryTeal, 
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 48),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _verifyOTP,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Verify and continue'),
                  ),
          ],
        ),
      ),
    );
  }
}
