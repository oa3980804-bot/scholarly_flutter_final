import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/auth_api.dart';
import '../models/models.dart';
import 'verification_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMsg;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _register() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    if (name.isEmpty || email.isEmpty || password.isEmpty || confirm.isEmpty) {
      setState(() => _errorMsg = 'Please fill in all fields.');
      return;
    }
    if (password != confirm) {
      setState(() => _errorMsg = 'Passwords do not match.');
      return;
    }
    if (password.length < 8) {
      setState(() => _errorMsg = 'Password must be at least 8 characters.');
      return;
    }

    setState(() { _isLoading = true; _errorMsg = null; });

    try {
      await authApi.register(email: email, fullName: name, password: password);
      if (mounted) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => VerificationScreen(
            email: email,
            purpose: 'email_verify',
          ),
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
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, color: AppColors.onSurface, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Create Account', style: TextStyle(
                fontFamily: 'Manrope', fontSize: 32, fontWeight: FontWeight.w800,
                color: AppColors.onSurface, letterSpacing: -0.8,
              )),
              const SizedBox(height: 8),
              Text('Join thousands of students using Scholarly.', style: TextStyle(
                fontFamily: 'PlusJakartaSans', fontSize: 15,
                color: AppColors.onSurfaceVariant,
              )),
              const SizedBox(height: 32),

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
                    color: AppColors.error, fontSize: 13, fontFamily: 'PlusJakartaSans',
                  )),
                ),
                const SizedBox(height: 20),
              ],

              _label('Full Name'),
              const SizedBox(height: 8),
              _field(_nameController, 'Your full name', Icons.person_outline_rounded),
              const SizedBox(height: 20),

              _label('Email Address'),
              const SizedBox(height: 8),
              _field(_emailController, 'name@university.edu', Icons.mail_outline_rounded,
                  type: TextInputType.emailAddress),
              const SizedBox(height: 20),

              _label('Password'),
              const SizedBox(height: 8),
              _field(_passwordController, '••••••••', Icons.lock_outline_rounded,
                  obscure: _obscurePassword,
                  suffix: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: AppColors.onSurfaceVariant, size: 20,
                    ),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  )),
              const SizedBox(height: 8),
              Text('Min 8 chars, 1 uppercase, 1 number', style: TextStyle(
                fontSize: 11, color: AppColors.onSurfaceVariant,
                fontFamily: 'PlusJakartaSans',
              )),
              const SizedBox(height: 20),

              _label('Confirm Password'),
              const SizedBox(height: 8),
              _field(_confirmController, '••••••••', Icons.lock_outline_rounded, obscure: true),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _register,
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
                      : Text('Create Account', style: TextStyle(
                          fontFamily: 'PlusJakartaSans', fontSize: 16,
                          fontWeight: FontWeight.w700, color: AppColors.onPrimary,
                        )),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: RichText(
                    text: TextSpan(children: [
                      TextSpan(text: 'Already have an account? ',
                        style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 14,
                            color: AppColors.onSurfaceVariant)),
                      TextSpan(text: 'Sign in',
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

  Widget _label(String text) => Text(text.toUpperCase(), style: TextStyle(
    fontFamily: 'PlusJakartaSans', fontSize: 11, fontWeight: FontWeight.w700,
    color: AppColors.onSurfaceVariant, letterSpacing: 1.2,
  ));

  Widget _field(
    TextEditingController ctrl, String hint, IconData icon, {
    TextInputType? type, bool obscure = false, Widget? suffix,
  }) {
    return TextField(
      controller: ctrl, obscureText: obscure, keyboardType: type,
      style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15, color: AppColors.onSurface),
      decoration: InputDecoration(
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
      ),
    );
  }
}
