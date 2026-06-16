import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class ResetPassScreen extends StatefulWidget {
  const ResetPassScreen({super.key});
  @override
  State<ResetPassScreen> createState() => _ResetPassScreenState();
}

class _ResetPassScreenState extends State<ResetPassScreen> {
  // Bước hiện tại: 1=nhập email, 2=nhập OTP, 3=nhập pass mới
  int _step = 1;
  bool _isLoading = false;
  bool _obscureText = true;

  final _emailController    = TextEditingController();
  final _otpController      = TextEditingController();
  final _newPassController  = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _newPassController.dispose();
    super.dispose();
  }

  // ── Bước 1: Gửi OTP ──────────────────────────────────
  Future<void> _sendOtp() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) { _showError('Vui lòng nhập email'); return; }

    setState(() => _isLoading = true);
    final result = await ApiService.sendOtp(email);
    setState(() => _isLoading = false);

    if (!mounted) return;
    if (result['success']) {
      setState(() => _step = 2);
      _showSuccess('OTP đã được gửi đến $email');
    } else {
      _showError(result['message']);
    }
  }

  // ── Bước 2: Verify OTP ───────────────────────────────
  Future<void> _verifyOtp() async {
    final otp = _otpController.text.trim();
    if (otp.length != 6) { _showError('OTP gồm 6 chữ số'); return; }

    setState(() => _isLoading = true);
    final result = await ApiService.verifyOtp(_emailController.text.trim(), otp);
    setState(() => _isLoading = false);

    if (!mounted) return;
    if (result['success']) {
      setState(() => _step = 3);
    } else {
      _showError(result['message']);
    }
  }

  // ── Bước 3: Đổi mật khẩu ────────────────────────────
  Future<void> _resetPassword() async {
    final newPass = _newPassController.text.trim();
    if (newPass.length < 6) { _showError('Mật khẩu phải có ít nhất 6 ký tự'); return; }

    setState(() => _isLoading = true);
    final result = await ApiService.resetPassword(_emailController.text.trim(), newPass);
    setState(() => _isLoading = false);

    if (!mounted) return;
    if (result['success']) {
      _showSuccess('Đặt lại mật khẩu thành công!');
      await Future.delayed(const Duration(seconds: 1));
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
            (_) => false,
      );
    } else {
      _showError(result['message']);
    }
  }

  void _showError(String msg) => ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red[400],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))));

  void _showSuccess(String msg) => ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.green[400],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFFF37021)),
          onPressed: () => _step > 1
              ? setState(() => _step--)
              : Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              // Step indicator
              _buildStepIndicator(),
              const SizedBox(height: 32),

              // Icon
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  color: const Color(0xFFF37021),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  _step == 1 ? Icons.email_outlined
                      : _step == 2 ? Icons.sms_outlined
                      : Icons.lock_reset,
                  color: Colors.white, size: 34,
                ),
              ),
              const SizedBox(height: 20),

              Text(
                _step == 1 ? 'Quên mật khẩu'
                    : _step == 2 ? 'Nhập mã OTP'
                    : 'Mật khẩu mới',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold,
                    color: Color(0xFFF37021)),
              ),
              const SizedBox(height: 8),
              Text(
                _step == 1 ? 'Nhập email để nhận mã OTP'
                    : _step == 2 ? 'Mã OTP đã gửi đến\n${_emailController.text}'
                    : 'Nhập mật khẩu mới của bạn',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              ),
              const SizedBox(height: 32),

              // Card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06),
                      blurRadius: 16, offset: const Offset(0, 4))],
                ),
                child: Column(
                  children: [
                    if (_step == 1) _buildEmailStep(),
                    if (_step == 2) _buildOtpStep(),
                    if (_step == 3) _buildNewPasswordStep(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        final active = i + 1 <= _step;
        return Row(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: active ? 32 : 24, height: 24,
            decoration: BoxDecoration(
              color: active ? const Color(0xFFF37021) : Colors.grey[300],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text('${i + 1}',
                  style: TextStyle(color: active ? Colors.white : Colors.grey[500],
                      fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ),
          if (i < 2)
            Container(width: 32, height: 2,
                color: i + 1 < _step ? const Color(0xFFF37021) : Colors.grey[300]),
        ]);
      }),
    );
  }

  Widget _buildEmailStep() => Column(children: [
    _label('Email Address'),
    const SizedBox(height: 8),
    TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      decoration: _inputDecoration('you@example.com', Icons.email_outlined),
    ),
    const SizedBox(height: 24),
    _submitButton('Gửi OTP', _sendOtp),
  ]);

  Widget _buildOtpStep() => Column(children: [
    _label('Mã OTP (6 chữ số)'),
    const SizedBox(height: 8),
    TextFormField(
      controller: _otpController,
      keyboardType: TextInputType.number,
      maxLength: 6,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold,
          letterSpacing: 12, color: Color(0xFFF37021)),
      decoration: _inputDecoration('• • • • • •', Icons.sms_outlined)
          .copyWith(counterText: ''),
    ),
    const SizedBox(height: 8),
    // Gửi lại OTP
    TextButton(
      onPressed: _isLoading ? null : _sendOtp,
      child: const Text('Gửi lại OTP',
          style: TextStyle(color: Color(0xFFF37021))),
    ),
    const SizedBox(height: 16),
    _submitButton('Xác nhận OTP', _verifyOtp),
  ]);

  Widget _buildNewPasswordStep() => Column(children: [
    _label('Mật khẩu mới'),
    const SizedBox(height: 8),
    TextFormField(
      controller: _newPassController,
      obscureText: _obscureText,
      decoration: _inputDecoration('Ít nhất 6 ký tự', Icons.lock_outline)
          .copyWith(
        suffixIcon: IconButton(
          onPressed: () => setState(() => _obscureText = !_obscureText),
          icon: Icon(_obscureText ? Icons.visibility_outlined
              : Icons.visibility_off_outlined, color: Colors.grey[400]),
        ),
      ),
    ),
    const SizedBox(height: 24),
    _submitButton('Đặt lại mật khẩu', _resetPassword),
  ]);

  Widget _label(String text) => Align(
    alignment: Alignment.centerLeft,
    child: Text(text, style: const TextStyle(fontSize: 14,
        fontWeight: FontWeight.w600, color: Color(0xFFF37021))),
  );

  InputDecoration _inputDecoration(String hint, IconData icon) => InputDecoration(
    hintText: hint, hintStyle: TextStyle(color: Colors.grey[400]),
    prefixIcon: Icon(icon, color: Colors.grey[400]),
    filled: true, fillColor: const Color(0xFFF2F2F7),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none),
  );

  Widget _submitButton(String label, VoidCallback onTap) => SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      onPressed: _isLoading ? null : onTap,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        backgroundColor: const Color(0xFFF37021),
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFFF37021).withOpacity(0.6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 0,
      ),
      child: _isLoading
          ? const SizedBox(height: 20, width: 20,
          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : Text(label, style: const TextStyle(fontSize: 16,
          fontWeight: FontWeight.w600)),
    ),
  );
}