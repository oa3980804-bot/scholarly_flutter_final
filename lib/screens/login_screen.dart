import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/auth_api.dart';
import '../models/models.dart';
import 'forgot_password_screen.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMsg;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() => _errorMsg = 'Please fill in all fields.');
      return;
    }

    setState(() { _isLoading = true; _errorMsg = null; });

    try {
      await authApi.login(email: email, password: password);
      if (mounted) {
        Navigator.of(context).pushReplacement(PageRouteBuilder(
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 400),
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text('Scholarly', style: TextStyle(
                fontFamily: 'Manrope', fontSize: 20, fontWeight: FontWeight.w800,
                color: AppColors.primary, letterSpacing: -0.5,
              )),
              const SizedBox(height: 48),
              Text('Welcome back', style: TextStyle(
                fontFamily: 'Manrope', fontSize: 34, fontWeight: FontWeight.w800,
                color: AppColors.onSurface, letterSpacing: -0.8,
              )),
              const SizedBox(height: 8),
              Text('Please enter your details to continue.', style: TextStyle(
                fontFamily: 'PlusJakartaSans', fontSize: 15,
                color: AppColors.onSurfaceVariant,
              )),
              const SizedBox(height: 40),

              // Error banner
              if (_errorMsg != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.error.withOpacity(0.3)),
                  ),
                  child: Text(_errorMsg!, style: TextStyle(
                    color: AppColors.error, fontSize: 13,
                    fontFamily: 'PlusJakartaSans',
                  )),
                ),
                const SizedBox(height: 20),
              ],

              _FieldLabel(label: 'Email Address'),
              const SizedBox(height: 8),
              _InputField(
                controller: _emailController,
                hint: 'name@university.edu',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.mail_outline_rounded,
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _FieldLabel(label: 'Password'),
                  TextButton(
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
                    style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                    child: Text('Forgot password?', style: TextStyle(
                      fontFamily: 'PlusJakartaSans', fontSize: 12,
                      fontWeight: FontWeight.w600, color: AppColors.primary,
                    )),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _InputField(
                controller: _passwordController,
                hint: '••••••••',
                obscureText: _obscurePassword,
                prefixIcon: Icons.lock_outline_rounded,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: AppColors.onSurfaceVariant, size: 20,
                  ),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? SizedBox(width: 22, height: 22,
                          child: CircularProgressIndicator(color: AppColors.onPrimary, strokeWidth: 2.5))
                      : Text('Sign In', style: TextStyle(
                          fontFamily: 'PlusJakartaSans', fontSize: 16,
                          fontWeight: FontWeight.w700, color: AppColors.onPrimary,
                        )),
                ),
              ),
              const SizedBox(height: 40),

              Center(
                child: GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const RegisterScreen())),
                  child: RichText(
                    text: TextSpan(children: [
                      TextSpan(text: "Don't have an account? ",
                        style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 14,
                            color: AppColors.onSurfaceVariant)),
                      TextSpan(text: 'Sign up',
                        style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 14,
                            fontWeight: FontWeight.w700, color: AppColors.primary)),
                    ]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel({required this.label});
  @override
  Widget build(BuildContext context) => Text(label.toUpperCase(), style: TextStyle(
    fontFamily: 'PlusJakartaSans', fontSize: 11, fontWeight: FontWeight.w700,
    color: AppColors.onSurfaceVariant, letterSpacing: 1.2,
  ));
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool obscureText;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;
  final Widget? suffixIcon;

  const _InputField({
    required this.controller, required this.hint,
    this.obscureText = false, this.keyboardType,
    this.prefixIcon, this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller, obscureText: obscureText, keyboardType: keyboardType,
      style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15, color: AppColors.onSurface),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: AppColors.onSurfaceVariant.withOpacity(0.5),
            fontFamily: 'PlusJakartaSans', fontSize: 15),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: AppColors.onSurfaceVariant.withOpacity(0.6), size: 20)
            : null,
        suffixIcon: suffixIcon,
        filled: true, fillColor: AppColors.surfaceContainer,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.primary.withOpacity(0.4), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      ),
    );
  }
}
