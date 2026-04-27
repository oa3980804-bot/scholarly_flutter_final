import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../services/auth_api.dart';
import '../models/models.dart';
import 'create_profile_screen.dart';
import 'reset_password_screen.dart';

class VerificationScreen extends StatefulWidget {
  final String email;
  final String purpose; // 'email_verify' | 'password_reset'

  const VerificationScreen({
    super.key,
    required this.email,
    this.purpose = 'email_verify',
  });

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final List<TextEditingController> _ctrls = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _nodes = List.generate(6, (_) => FocusNode());
  bool _isLoading = false;
  bool _isResending = false;
  String? _errorMsg;

  @override
  void dispose() {
    for (var c in _ctrls) c.dispose();
    for (var f in _nodes) f.dispose();
    super.dispose();
  }

  String get _code => _ctrls.map((c) => c.text).join();

  void _verify() async {
    final code = _code;
    if (code.length != 6) {
      setState(() => _errorMsg = 'Please enter all 6 digits.');
      return;
    }

    setState(() { _isLoading = true; _errorMsg = null; });

    try {
      if (widget.purpose == 'email_verify') {
        await authApi.verifyEmail(email: widget.email, code: code);
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => CreateProfileScreen(email: widget.email),
              transitionsBuilder: (_, anim, __, child) =>
                  FadeTransition(opacity: anim, child: child),
              transitionDuration: const Duration(milliseconds: 400),
            ),
            (route) => false,
          );
        }
      } else {
        // password_reset — go to reset password screen
        if (mounted) {
          Navigator.pushReplacement(context, MaterialPageRoute(
            builder: (_) => ResetPasswordScreen(email: widget.email, code: code),
          ));
        }
      }
    } on ApiException catch (e) {
      setState(() => _errorMsg = e.message);
      // clear boxes on error
      for (var c in _ctrls) c.clear();
      _nodes[0].requestFocus();
    } catch (_) {
      setState(() => _errorMsg = 'Connection error.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _resend() async {
    setState(() { _isResending = true; _errorMsg = null; });
    try {
      if (widget.purpose == 'email_verify') {
        // No token yet — use public endpoint
        await authApi.resendVerification(widget.email);
      } else {
        await authApi.forgotPassword(widget.email);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('A new code has been sent to your email.')));
      }
    } on ApiException catch (e) {
      setState(() => _errorMsg = e.message);
    } catch (_) {
      setState(() => _errorMsg = 'Failed to resend. Please try again.');
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isVerify = widget.purpose == 'email_verify';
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
        child: Padding(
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
                child: Icon(Icons.mark_email_read_outlined, color: AppColors.primary, size: 28),
              ),
              const SizedBox(height: 24),
              Text(isVerify ? 'Verify Your Email' : 'Enter Reset Code', style: TextStyle(
                fontFamily: 'Manrope', fontSize: 30, fontWeight: FontWeight.w800,
                color: AppColors.onSurface, letterSpacing: -0.8,
              )),
              const SizedBox(height: 8),
              RichText(
                text: TextSpan(children: [
                  TextSpan(text: "We sent a 6-digit code to\n", style: TextStyle(
                    fontFamily: 'PlusJakartaSans', fontSize: 15, color: AppColors.onSurfaceVariant,
                  )),
                  TextSpan(text: widget.email, style: TextStyle(
                    fontFamily: 'PlusJakartaSans', fontSize: 15,
                    fontWeight: FontWeight.w700, color: AppColors.onSurface,
                  )),
                ]),
              ),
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

              // OTP boxes
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (i) {
                  return SizedBox(
                    width: 48, height: 56,
                    child: TextField(
                      controller: _ctrls[i],
                      focusNode: _nodes[i],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 1,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w700,
                        color: AppColors.onSurface, fontFamily: 'Manrope',
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        filled: true, fillColor: AppColors.surfaceContainer,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: AppColors.primary, width: 2),
                        ),
                      ),
                      onChanged: (v) {
                        if (v.length == 1 && i < 5) _nodes[i + 1].requestFocus();
                        if (v.isEmpty && i > 0) _nodes[i - 1].requestFocus();
                        if (_code.length == 6) _verify();
                      },
                    ),
                  );
                }),
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _verify,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary, foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? SizedBox(width: 22, height: 22,
                          child: CircularProgressIndicator(color: AppColors.onPrimary, strokeWidth: 2.5))
                      : Text('Verify', style: TextStyle(
                          fontFamily: 'PlusJakartaSans', fontSize: 16,
                          fontWeight: FontWeight.w700, color: AppColors.onPrimary,
                        )),
                ),
              ),
              const SizedBox(height: 20),

              Center(
                child: TextButton(
                  onPressed: _isResending ? null : _resend,
                  child: _isResending
                      ? SizedBox(width: 16, height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
                      : Text("Didn't receive a code? Resend", style: TextStyle(
                          fontFamily: 'PlusJakartaSans', fontSize: 14,
                          fontWeight: FontWeight.w600, color: AppColors.primary,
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
