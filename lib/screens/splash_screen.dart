import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/storage_service.dart';
import '../services/auth_api.dart';
import 'onboarding_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _textController;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _textOpacity;
  late Animation<Offset> _textSlide;

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _textController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));

    _logoScale = Tween<double>(begin: 0.6, end: 1.0).animate(
        CurvedAnimation(parent: _logoController, curve: Curves.elasticOut));
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _logoController, curve: const Interval(0, 0.5)));
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _textController, curve: Curves.easeOut));
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
        CurvedAnimation(parent: _textController, curve: Curves.easeOut));

    _logoController.forward().then((_) => _textController.forward());
    Future.delayed(const Duration(milliseconds: 2200), _navigate);
  }

  Future<void> _navigate() async {
    if (!mounted) return;

    // Token exists → validate it by hitting /auth/me
    if (StorageService.instance.hasTokens) {
      try {
        final user = await authApi.getMe();
        await StorageService.instance.saveUserInfo(
          userId: user.id,
          email: user.email,
          name: user.fullName,
        );
        if (mounted) _goTo(const HomeScreen());
        return;
      } catch (_) {
        // Token invalid/expired — clear and go to onboarding
        await StorageService.instance.clearAll();
      }
    }
    if (mounted) _goTo(const OnboardingScreen());
  }

  void _goTo(Widget screen) {
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, __, ___) => screen,
      transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
      transitionDuration: const Duration(milliseconds: 500),
    ));
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _logoController,
              builder: (_, child) => Opacity(
                opacity: _logoOpacity.value,
                child: Transform.scale(scale: _logoScale.value, child: child),
              ),
              child: Container(
                width: 96, height: 96,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 24, offset: const Offset(0, 8),
                  )],
                ),
                child: const Center(child: Text('S', style: TextStyle(
                  fontFamily: 'Manrope', fontSize: 48,
                  fontWeight: FontWeight.w800, color: Colors.white,
                ))),
              ),
            ),
            const SizedBox(height: 24),
            AnimatedBuilder(
              animation: _textController,
              builder: (_, child) => Opacity(
                opacity: _textOpacity.value,
                child: SlideTransition(position: _textSlide, child: child),
              ),
              child: Column(children: [
                Text('Scholarly', style: TextStyle(
                  fontFamily: 'Manrope', fontSize: 32, fontWeight: FontWeight.w800,
                  color: AppColors.onSurface, letterSpacing: -0.8,
                )),
                const SizedBox(height: 6),
                Text('Your AI Study Assistant', style: TextStyle(
                  fontFamily: 'PlusJakartaSans', fontSize: 14,
                  color: AppColors.onSurfaceVariant,
                )),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
