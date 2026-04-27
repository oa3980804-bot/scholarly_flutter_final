import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/auth_api.dart';
import '../models/models.dart';
import 'login_screen.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;
  final String code;

  const ResetPasswordScreen({super.key, required this.email, required this.code});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;
  bool _isLoading = false;
  String? _errorMsg;

  @override
  void dispose() {
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _reset() async {
    final pass = _passCtrl.text;
    final confirm = _confirmCtrl.text;

    if (pass.isEmpty || confirm.isEmpty) {
      setState(() => _errorMsg = 'Please fill in all fields.');
      return;
    }
    if (pass != confirm) {
      setState(() => _errorMsg = 'Passwords do not match.');
      return;
    }

    setState(() { _isLoading = true; _errorMsg = null; });

    try {
      await authApi.resetPassword(
        email: widget.email,
        code: widget.code,
        newPassword: pass,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password reset successfully. Please sign in.')));
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (r) => false,
        );
      }
    } on ApiException catch (e) {
      setState(() => _errorMsg = e.message);
    } catch (_) {
      setState(() => _errorMsg = 'Connection error.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(backgroundColor: AppColors.surface, elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, color: AppColors.onSurface, size: 20),
          onPressed: () => Navigator.pop(context),
        )),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('New Password', style: TextStyle(
                fontFamily: 'Manrope', fontSize: 30, fontWeight: FontWeight.w800,
                color: AppColors.onSurface, letterSpacing: -0.8,
              )),
              const SizedBox(height: 8),
              Text('Choose a strong password for your account.', style: TextStyle(
                fontFamily: 'PlusJakartaSans', fontSize: 15, color: AppColors.onSurfaceVariant,
              )),
              const SizedBox(height: 32),

              if (_errorMsg != null) ...[
                Container(
                  width: double.infinity, padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.error.withOpacity(0.3)),
                  ),
                  child: Text(_errorMsg!, style: TextStyle(
                    color: AppColors.error, fontSize: 13, fontFamily: 'PlusJakartaSans',
                  )),
                ),
                const SizedBox(height: 20),
              ],

              _label('New Password'),
              const SizedBox(height: 8),
              TextField(
                controller: _passCtrl, obscureText: _obscure,
                style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15, color: AppColors.onSurface),
                decoration: _dec('••••••••', Icons.lock_outline_rounded,
                  suffix: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        color: AppColors.onSurfaceVariant, size: 20),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  )),
              ),
              const SizedBox(height: 20),

              _label('Confirm Password'),
              const SizedBox(height: 8),
              TextField(
                controller: _confirmCtrl, obscureText: true,
                style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15, color: AppColors.onSurface),
                decoration: _dec('••••••••', Icons.lock_outline_rounded),
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _reset,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary, foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? SizedBox(width: 22, height: 22,
                          child: CircularProgressIndicator(color: AppColors.onPrimary, strokeWidth: 2.5))
                      : Text('Reset Password', style: TextStyle(
                          fontFamily: 'PlusJakartaSans', fontSize: 16,
                          fontWeight: FontWeight.w700, color: AppColors.onPrimary,
                        )),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String t) => Text(t.toUpperCase(), style: TextStyle(
    fontFamily: 'PlusJakartaSans', fontSize: 11, fontWeight: FontWeight.w700,
    color: AppColors.onSurfaceVariant, letterSpacing: 1.2,
  ));

  InputDecoration _dec(String hint, IconData icon, {Widget? suffix}) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: AppColors.onSurfaceVariant.withOpacity(0.5),
        fontFamily: 'PlusJakartaSans', fontSize: 15),
    prefixIcon: Icon(icon, color: AppColors.onSurfaceVariant.withOpacity(0.6), size: 20),
    suffixIcon: suffix,
    filled: true, fillColor: AppColors.surfaceContainer,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: AppColors.primary.withOpacity(0.4), width: 1.5),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
  );
}
