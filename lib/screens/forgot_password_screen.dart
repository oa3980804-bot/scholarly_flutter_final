import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/auth_api.dart';
import '../models/models.dart';
import 'verification_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _isLoading = false;
  String? _errorMsg;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _sendReset() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _errorMsg = 'Please enter your email address.');
      return;
    }

    setState(() { _isLoading = true; _errorMsg = null; });

    try {
      await authApi.forgotPassword(email);
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (_) => VerificationScreen(email: email, purpose: 'password_reset'),
        ));
      }
    } on ApiException catch (e) {
      setState(() => _errorMsg = e.message);
    } catch (_) {
      setState(() => _errorMsg = 'Connection error. Is the server running?');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface, elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, color: AppColors.onSurface, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.lock_reset_rounded, color: AppColors.primary, size: 28),
              ),
              const SizedBox(height: 24),
              Text('Reset Password', style: TextStyle(
                fontFamily: 'Manrope', fontSize: 30, fontWeight: FontWeight.w800,
                color: AppColors.onSurface, letterSpacing: -0.8,
              )),
              const SizedBox(height: 8),
              Text("Enter your email and we'll send a 6-digit reset code.", style: TextStyle(
                fontFamily: 'PlusJakartaSans', fontSize: 15, color: AppColors.onSurfaceVariant,
              )),
              const SizedBox(height: 36),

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

              Text('EMAIL ADDRESS', style: TextStyle(
                fontFamily: 'PlusJakartaSans', fontSize: 11, fontWeight: FontWeight.w700,
                color: AppColors.onSurfaceVariant, letterSpacing: 1.2,
              )),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15, color: AppColors.onSurface),
                decoration: InputDecoration(
                  hintText: 'name@university.edu',
                  hintStyle: TextStyle(color: AppColors.onSurfaceVariant.withOpacity(0.5),
                      fontFamily: 'PlusJakartaSans', fontSize: 15),
                  prefixIcon: Icon(Icons.mail_outline_rounded,
                      color: AppColors.onSurfaceVariant.withOpacity(0.6), size: 20),
                  filled: true, fillColor: AppColors.surfaceContainer,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: AppColors.primary.withOpacity(0.4), width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                ),
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _sendReset,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary, foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? SizedBox(width: 22, height: 22,
                          child: CircularProgressIndicator(color: AppColors.onPrimary, strokeWidth: 2.5))
                      : Text('Send Reset Code', style: TextStyle(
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
}
