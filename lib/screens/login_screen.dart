import 'package:flutter/material.dart';
import 'package:wellcomeapp/screens/admin_screen.dart';
import 'package:wellcomeapp/screens/teacher_screen.dart';
import 'home_screen.dart';
import 'register_screen.dart';
import 'reset_pass_screen.dart';
import '../services/api_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscureText = true;
  bool _isLoading   = false;

  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final phone    = _phoneController.text.trim();
    final password = _passwordController.text.trim();

    if (phone .isEmpty || password.isEmpty) {
      _showMessage('Vui lòng nhập đầy đủ phone và mật khẩu', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    final result = await ApiService.login(phone , password);
    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result['success']) {
      final data    = result['data'];
      final session = ApiService.currentUser!;

      Widget destination;
      switch (session.primaryRole) {
        case 'Admin':
          destination = AdminScreen(
            name: session.name,
          );
          break;
        case 'Teacher':
          destination = TeacherScreen(
            teacherId: session.studentId,
            name: session.name,
          );
          break;
        case 'Student':
        default:
          destination = HomeScreen(
            studentId: session.studentId,
            name: session.name,
          );
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => destination),
      );
    } else {
      _showMessage(result['message'] ?? 'Đăng nhập thất bại', isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red[400] : Colors.green[400],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 32),

              // Lock icon
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  color: const Color(0xFFF37021),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.lock_outline, color: Colors.white, size: 34),
              ),
              const SizedBox(height: 20),

              const Text('Welcome Back',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold,
                      color: Color(0xFFF37021))),
              const SizedBox(height: 6),
              Text('Enter your credentials to continue',
                  style: TextStyle(fontSize: 15, color: Colors.grey[500])),
              const SizedBox(height: 32),

              // Card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 16, offset: const Offset(0, 4),
                  )],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // phone
                    const Text('Phone Number',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                            color: Color(0xFFF37021))),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        hintText: '0912 345 678',
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        prefixIcon: Icon(Icons.phone_android_outlined, color: Colors.grey[400]),
                        filled: true, fillColor: const Color(0xFFF2F2F7),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Password row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Password',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                                color: Color(0xFFF37021))),
                        GestureDetector(
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const ResetPassScreen())),
                          child: const Text('Forgot?',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500,
                                  color: Colors.grey)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _passwordController,      // ✅
                      obscureText: _obscureText,
                      decoration: InputDecoration(
                        hintText: 'Enter your password',
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        prefixIcon: Icon(Icons.lock_outline, color: Colors.grey[400]),
                        filled: true, fillColor: const Color(0xFFF2F2F7),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _obscureText = !_obscureText),
                          icon: Icon(
                            _obscureText ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: Colors.grey[400],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Sign In button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin, // ✅
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: const Color(0xFFF37021),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: const Color(0xFFF37021).withOpacity(0.6),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        child: _isLoading                             // ✅
                            ? const SizedBox(
                          height: 20, width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                            : const Text('Sign In',
                            style: TextStyle(fontSize: 16,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(height: 20),

                    const Divider(color: Color(0xFFE5E5EA), thickness: 1),
                    const SizedBox(height: 16),

                    // Center(
                    //   child: GestureDetector(
                    //     onTap: () => Navigator.push(context,
                    //         MaterialPageRoute(builder: (_) => const RegisterScreen())),
                    //     child: RichText(
                    //       text: const TextSpan(
                    //         text: 'New here? ',
                    //         style: TextStyle(color: Colors.grey, fontSize: 14),
                    //         children: [
                    //           TextSpan(
                    //             text: 'Create an account',
                    //             style: TextStyle(color: Color(0xFFF37021),
                    //                 fontWeight: FontWeight.bold, fontSize: 14),
                    //           ),
                    //         ],
                    //       ),
                    //     ),
                    //   ),
                    // ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}