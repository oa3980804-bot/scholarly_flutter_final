import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'services/storage_service.dart';
import 'services/api_client.dart';
import 'l10n/app_locale.dart';

final navigatorKey = GlobalKey<NavigatorState>();
final themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.light);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.instance.init();

  onSessionExpired = () {
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  };

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  runApp(const ScholarlyApp());
}

class ScholarlyApp extends StatelessWidget {
  const ScholarlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, mode, __) => ValueListenableBuilder<Locale>(
        valueListenable: localeNotifier,
        builder: (_, locale, __) => MaterialApp(
          title: 'Scholarly',
          debugShowCheckedModeBanner: false,
          navigatorKey: navigatorKey,
          themeMode: mode,
          locale: locale,
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF50662B),
              onPrimary: Color(0xFFF0FFCF),
              primaryContainer: Color(0xFFD2ECA2),
              onPrimaryContainer: Color(0xFF43581F),
              secondary: Color(0xFF4A6800),
              onSecondary: Color(0xFFF0FFCE),
              secondaryContainer: Color(0xFFC8F17A),
              onSecondaryContainer: Color(0xFF3F5A00),
              tertiary: Color(0xFF26686A),
              onTertiary: Color(0xFFE1FFFF),
              tertiaryContainer: Color(0xFFB6F7F8),
              surface: Color(0xFFFBF9F2),
              onSurface: Color(0xFF32332B),
              surfaceContainerLow: Color(0xFFF5F4EB),
              surfaceContainer: Color(0xFFEFEEE4),
              surfaceContainerHigh: Color(0xFFE9E9DE),
              error: Color(0xFFA73B21),
              outline: Color(0xFF7A7B72),
              outlineVariant: Color(0xFFB2B3A8),
            ),
            fontFamily: 'PlusJakartaSans',
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xFFFBF9F2),
          ),
          darkTheme: ThemeData(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF9ECA6A),
              onPrimary: Color(0xFF243A00),
              primaryContainer: Color(0xFF364F10),
              onPrimaryContainer: Color(0xFFBDE686),
              secondary: Color(0xFFAAD45A),
              onSecondary: Color(0xFF213600),
              secondaryContainer: Color(0xFF324E00),
              onSecondaryContainer: Color(0xFFC5F076),
              tertiary: Color(0xFF80D5D7),
              onTertiary: Color(0xFF003738),
              tertiaryContainer: Color(0xFF004F51),
              surface: Color(0xFF1A1C16),
              onSurface: Color(0xFFE3E4D7),
              surfaceContainerLow: Color(0xFF22241D),
              surfaceContainer: Color(0xFF262820),
              surfaceContainerHigh: Color(0xFF313328),
              error: Color(0xFFFFB4AB),
              outline: Color(0xFF8D9182),
              outlineVariant: Color(0xFF43483B),
            ),
            fontFamily: 'PlusJakartaSans',
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xFF1A1C16),
          ),
          home: const LoginScreen(),
        ),
      ),
    );
  }
}
