import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:pinput/pinput.dart';
import 'package:email_otp/email_otp.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../utils/colors.dart';
import 'widgets/auth_text_field.dart';
import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isEmailVerified = false;
  bool _isPhoneVerified = false;
  bool _isLoading = false;
  bool _termsAccepted = false;
  bool _isCaptchaVerified = false;

  String _verificationId = '';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Email OTP logic (Corrected for email_otp 3.x)
  Future<void> _sendEmailOtp() async {
    if (_emailController.text.isEmpty || !_emailController.text.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Valid email enter karein')));
      return;
    }

    setState(() => _isLoading = true);
    
    EmailOTP.config(
        appEmail: "support@chattingcorner.com",
        appName: "ChattingCorner",
        otpLength: 6,
    );
    
    if (await EmailOTP.sendOTP(email: _emailController.text)) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      _showOtpDialog(type: 'email');
    } else {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email OTP bhejne mein problem hui')));
      }
    }
  }

  // Phone OTP logic (Firebase)
  Future<void> _sendPhoneOtp() async {
    if (_phoneController.text.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sahi phone number dalein')));
      return;
    }

    setState(() => _isLoading = true);
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: '+91${_phoneController.text}',
      verificationCompleted: (PhoneAuthCredential credential) async {
        await FirebaseAuth.instance.signInWithCredential(credential);
        setState(() {
          _isPhoneVerified = true;
          _isLoading = false;
        });
      },
      verificationFailed: (FirebaseAuthException e) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Verification failed: ${e.message}')));
        }
      },
      codeSent: (String vId, int? resendToken) {
        setState(() {
          _verificationId = vId;
          _isLoading = false;
        });
        if (!mounted) return;
        _showOtpDialog(type: 'phone');
      },
      codeAutoRetrievalTimeout: (String vId) {
        _verificationId = vId;
      },
    );
  }

  void _showOtpDialog({required String type}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            top: 24, left: 24, right: 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Verify ${type == 'email' ? 'Email' : 'Phone'}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text('OTP aapke ${type == 'email' ? 'email' : 'mobile'} par bhej diya gaya hai',
                textAlign: TextAlign.center),
            const SizedBox(height: 30),
            Pinput(
              length: 6,
              onCompleted: (pin) async {
                if (type == 'email') {
                  if (EmailOTP.verifyOTP(otp: pin)) {
                    setState(() => _isEmailVerified = true);
                    if (context.mounted) Navigator.pop(context);
                  } else {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Galat OTP!')));
                    }
                  }
                } else {
                  try {
                    PhoneAuthCredential credential = PhoneAuthProvider.credential(
                        verificationId: _verificationId, smsCode: pin);
                    await FirebaseAuth.instance.signInWithCredential(credential);
                    setState(() => _isPhoneVerified = true);
                    if (context.mounted) Navigator.pop(context);
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Verification failed')));
                    }
                  }
                }
              },
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                type == 'email' ? _sendEmailOtp() : _sendPhoneOtp();
              },
              child: const Text('Resend OTP', style: TextStyle(color: AppColors.primary)),
            ),
          ],
        ),
      ),
    );
  }

  void _showCaptcha() {
    // Simple logic for Captcha (as a demo for excellent UX)
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Security Check'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Are you human? Please enter the text below:'),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.grey.shade100,
              child: const Text('C H A T 1 2 3', 
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 4)),
            ),
            const SizedBox(height: 20),
            TextField(
              decoration: const InputDecoration(hintText: 'Enter captcha here'),
              onChanged: (v) {
                if (v.toUpperCase() == 'CHAT123') {
                  setState(() => _isCaptchaVerified = true);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Verify')),
        ],
      ),
    );
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isEmailVerified) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pehle Email verify karein')));
      return;
    }
    if (!_isCaptchaVerified) {
      _showCaptcha();
      return;
    }
    if (!_termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Terms & Conditions accept karein')));
      return;
    }
    
    // Final Signup logic...
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 40),
                const Icon(Icons.chat_bubble_rounded, size: 80, color: Colors.white),
                const Text('ChattingCorner', 
                  style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 30),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Sign Up', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 24),
                        AuthTextField(
                          controller: _nameController,
                          hint: 'Full Name',
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: AuthTextField(
                                controller: _emailController,
                                hint: 'Email ID',
                                icon: Icons.mail_outline,
                                enabled: !_isEmailVerified,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _isEmailVerified 
                              ? const Icon(Icons.check_circle, color: Colors.green)
                              : TextButton(
                                  onPressed: _isLoading ? null : _sendEmailOtp,
                                  child: const Text('Verify'),
                                ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: AuthTextField(
                                controller: _phoneController,
                                hint: 'Phone Number',
                                icon: Icons.phone_android,
                                keyboardType: TextInputType.phone,
                                enabled: !_isPhoneVerified,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _isPhoneVerified 
                              ? const Icon(Icons.check_circle, color: Colors.green)
                              : TextButton(
                                  onPressed: _isLoading ? null : _sendPhoneOtp,
                                  child: const Text('Verify'),
                                ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          controller: _passwordController,
                          hint: 'Password',
                          icon: Icons.lock_outline,
                          isPassword: true,
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          controller: _confirmPasswordController,
                          hint: 'Confirm Password',
                          icon: Icons.lock_reset,
                          isPassword: true,
                        ),
                        const SizedBox(height: 12),
                        // Captcha section
                        GestureDetector(
                          onTap: _showCaptcha,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Row(
                              children: [
                                Icon(_isCaptchaVerified ? Icons.check_circle : Icons.security, 
                                    color: _isCaptchaVerified ? Colors.green : Colors.grey),
                                const SizedBox(width: 12),
                                Text(_isCaptchaVerified ? 'Captcha Verified' : 'Verify Captcha'),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Checkbox(
                              value: _termsAccepted,
                              onChanged: (v) => setState(() => _termsAccepted = v!),
                              activeColor: AppColors.primary,
                            ),
                            const Expanded(child: Text('I agree to Terms & Conditions')),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed: _handleSignup,
                            child: _isLoading 
                              ? const SpinKitThreeBounce(color: Colors.white, size: 20)
                              : const Text('Proceed to Continue'),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Center(child: Text('Or Signup with')),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _socialBtn(Icons.g_mobiledata, Colors.red, () {}),
                            const SizedBox(width: 20),
                            _socialBtn(Icons.facebook, Colors.blue, () {}),
                            const SizedBox(width: 20),
                            _socialBtn(Icons.camera_alt, Colors.purple, () {}),
                          ],
                        ),
                        const SizedBox(height: 30),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Already have an account? '),
                            GestureDetector(
                              onTap: () => Navigator.pushReplacement(context, 
                                MaterialPageRoute(builder: (_) => const LoginScreen())),
                              child: const Text('Login', 
                                style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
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
          ),
        ),
      ),
    );
  }

  Widget _socialBtn(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Icon(icon, color: color, size: 30),
      ),
    );
  }
}
