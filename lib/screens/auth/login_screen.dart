
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme.dart';
import '../../models/app_user.dart';
import '../../services/auth_service.dart';
import '../../services/seed_service.dart';
import 'otp_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  UserRole _selectedRole = UserRole.customer;
  bool _isLoading = false;
  bool _isSignUp = false;
  bool _isOTPLogin = true; // For login mode only
  File? _profileImage;

  @override
  void dispose() {
    _phoneController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _profileImage = File(picked.path));
  }

  Future<void> _handleSignUp() async {
    if (_phoneController.text.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter 10 digit mobile number')));
      return;
    }
    if (_nameController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields for registration')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref
          .read(authServiceProvider)
          .sendOTP(
            phone: _phoneController.text,
            onCodeSent: (verificationId) {
              if (!mounted) return;
              setState(() => _isLoading = false);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OTPScreen(
                    verificationId: verificationId,
                    phone: _phoneController.text,
                    name: _nameController.text,
                    role: _selectedRole,
                    email: _emailController.text,
                    password: _passwordController.text,
                    profileImage: _profileImage,
                  ),
                ),
              );
            },
            onFailed: (e) {
              if (!mounted) return;
              setState(() => _isLoading = false);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('OTP Failed: ${e.message}')));
            },
          );
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleLogin() async {
    if (_isOTPLogin) {
      if (_phoneController.text.length != 10) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter 10 digit mobile number')));
        return;
      }
    } else {
      if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter email and password')));
        return;
      }
    }

    setState(() => _isLoading = true);
    try {
      if (_isOTPLogin) {
        await ref
            .read(authServiceProvider)
            .sendOTP(
              phone: _phoneController.text,
              onCodeSent: (verificationId) {
                if (!mounted) return;
                setState(() => _isLoading = false);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        OTPScreen(verificationId: verificationId, phone: _phoneController.text, name: '', role: _selectedRole),
                  ),
                );
              },
              onFailed: (e) {
                if (!mounted) return;
                setState(() => _isLoading = false);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('OTP Failed: ${e.message}')));
              },
            );
      } else {
        await ref.read(authServiceProvider).signInWithEmail(email: _emailController.text, password: _passwordController.text);
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Auth Failed: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              children: [
                // Professional Header with Background
                Container(
                  width: double.infinity,
                  height: 260,
                  decoration: const BoxDecoration(
                    color: AppTheme.primaryTeal,
                    borderRadius: BorderRadius.only(bottomLeft: Radius.circular(60)),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                            child: const Icon(Icons.home_repair_service_rounded, color: AppTheme.primaryTeal, size: 32),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'SakhiCare',
                            style: Theme.of(
                              context,
                            ).textTheme.displayLarge?.copyWith(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text('Empowering women, simplifying lives.', style: TextStyle(color: Colors.white.withAlpha(200), fontSize: 15)),
                        ],
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 40, 28, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(color: AppTheme.surfaceFresh, borderRadius: BorderRadius.circular(20)),
                        child: Row(
                          children: [
                            _RoleButton(
                              label: 'Hire Help',
                              isSelected: _selectedRole == UserRole.customer,
                              onTap: () => setState(() {
                                _selectedRole = UserRole.customer;
                                _isSignUp = false; // Reset to login mode for customers
                              }),
                            ),
                            _RoleButton(
                              label: 'Work as Sakhi',
                              isSelected: _selectedRole == UserRole.maid,
                              onTap: () => setState(() => _selectedRole = UserRole.maid),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      if (!_isSignUp) ...[
                        // Auth Method Pill
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(color: AppTheme.surfaceFresh, borderRadius: BorderRadius.circular(30)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _TabButton(label: 'Mobile OTP', isSelected: _isOTPLogin, onTap: () => setState(() => _isOTPLogin = true)),
                                _TabButton(
                                  label: 'Email Login',
                                  isSelected: !_isOTPLogin,
                                  onTap: () => setState(() => _isOTPLogin = false),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],

                      if (_isSignUp) ...[
                        Text('Join SakhiCare', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 24),
                        Center(
                          child: GestureDetector(
                            onTap: _pickImage,
                            child: Stack(
                              children: [
                                CircleAvatar(
                                  radius: 55,
                                  backgroundColor: AppTheme.surfaceFresh,
                                  backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                                  child: _profileImage == null ? const Icon(Icons.person, size: 60, color: AppTheme.primaryTeal) : null,
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: const BoxDecoration(color: AppTheme.primaryTeal, shape: BoxShape.circle),
                                    child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        _buildTextField(_nameController, 'Full Name', Icons.person_outline),
                        const SizedBox(height: 16),
                        _buildTextField(_emailController, 'Email Address', Icons.email_outlined, keyboardType: TextInputType.emailAddress),
                        const SizedBox(height: 16),
                        _buildTextField(
                          _phoneController,
                          'Mobile Number',
                          Icons.phone_outlined,
                          prefix: '+91 ',
                          keyboardType: TextInputType.phone,
                          formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(_passwordController, 'Password', Icons.lock_outline, isPassword: true),
                        const SizedBox(height: 32),
                        _isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : ElevatedButton(
                                onPressed: _handleSignUp,
                                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 56)),
                                child: const Text('Register with OTP'),
                              ),
                        const SizedBox(height: 24),
                        Center(
                          child: GestureDetector(
                            onTap: () => setState(() => _isSignUp = false),
                            child: RichText(
                              text: const TextSpan(
                                style: TextStyle(color: AppTheme.inkSoft, fontSize: 14),
                                children: [
                                  TextSpan(text: 'Already a member? '),
                                  TextSpan(
                                    text: 'Sign In',
                                    style: TextStyle(color: AppTheme.primaryTeal, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ] else ...[
                        Text('Welcome Back', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 24),
                        if (_isOTPLogin)
                          _buildTextField(
                            _phoneController,
                            'Mobile Number',
                            Icons.phone_outlined,
                            prefix: '+91 ',
                            keyboardType: TextInputType.phone,
                            formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
                          )
                        else ...[
                          _buildTextField(
                            _emailController,
                            'Email Address',
                            Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(_passwordController, 'Password', Icons.lock_outline, isPassword: true),
                        ],
                        const SizedBox(height: 32),
                        _isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : ElevatedButton(
                                onPressed: _handleLogin,
                                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 56)),
                                child: Text(_isOTPLogin ? 'Send OTP Verification' : 'Login Account'),
                              ),
                        const SizedBox(height: 24),
                        Center(
                          child: GestureDetector(
                            onTap: () => setState(() => _isSignUp = true),
                            child: RichText(
                              text: const TextSpan(
                                style: TextStyle(color: AppTheme.inkSoft, fontSize: 14),
                                children: [
                                  TextSpan(text: 'New to SakhiCare? '),
                                  TextSpan(
                                    text: 'Register Now',
                                    style: TextStyle(color: AppTheme.primaryTeal, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 40),
                      // Admin Seed Button (Hidden/Small)
                      Center(
                        child: TextButton(
                          onPressed: () async {
                            await SeedService.seedDummyData();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Coupons & Data seeded successfully!')),
                              );
                            }
                          },
                          child: Text('Admin: Seed Data',
                              style: TextStyle(color: AppTheme.inkSoft.withAlpha(50), fontSize: 10)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
    String? prefix,
    bool isPassword = false,
    List<TextInputFormatter>? formatters,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: isPassword,
      inputFormatters: formatters,
      decoration: InputDecoration(
        labelText: label,
        prefixText: prefix,
        prefixIcon: Icon(icon, size: 20, color: AppTheme.primaryTeal),
        filled: true,
        fillColor: AppTheme.surfaceFresh.withAlpha(100),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppTheme.primaryTeal, width: 1.5),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
          boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4))] : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppTheme.primaryTeal : AppTheme.inkSoft,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _RoleButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleButton({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryTeal : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            boxShadow: isSelected
                ? [BoxShadow(color: AppTheme.primaryTeal.withAlpha(60), blurRadius: 8, offset: const Offset(0, 4))]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(color: isSelected ? Colors.white : AppTheme.inkSoft, fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ),
      ),
    );
  }
}
