import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../services/settings_api.dart';
import '../services/auth_api.dart';
import 'login_screen.dart';
import '../main.dart' show themeNotifier;
import '../l10n/app_locale.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  UserSettings? _settings;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final s = await settingsApi.getSettings();
      if (mounted)
        setState(() {
          _settings = s;
          _isLoading = false;
        });
    } catch (_) {
      if (mounted)
        setState(() {
          _settings = const UserSettings(
            darkMode: false,
            studyReminders: true,
            aiSuggestions: true,
            weeklyReport: true,
            soundEffects: false,
            language: 'en',
            aiLearningStyle: 'balanced',
            responseLanguage: 'en',
            dailyGoalHours: 6,
          );
          _isLoading = false;
        });
    }
  }

  Future<void> _update(Map<String, dynamic> patch) async {
    setState(() => _isSaving = true);
    try {
      final updated = await settingsApi.updateSettings(patch);
      if (mounted) setState(() => _settings = updated);
    } catch (_) {}
    if (mounted) setState(() => _isSaving = false);
  }

  void _logout() async {
    await authApi.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.arrow_back_ios_rounded,
                    color: AppColors.onSurface, size: 16),
              )),
        ),
        title: Text('Settings',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.onSurface,
            )),
        actions: [
          if (_isSaving)
            Padding(
                padding: const EdgeInsets.only(right: 16),
                child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.primary))),
        ],
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                  color: AppColors.primary, strokeWidth: 2.5))
          : _settings == null
              ? const SizedBox()
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _SectionHeader('Appearance'),
                    _ToggleTile(
                      icon: Icons.dark_mode_rounded,
                      title: 'Dark Mode',
                      subtitle: 'Switch to dark theme',
                      value: _settings!.darkMode,
                      onChanged: (v) {
                        setState(
                            () => _settings = _settings!.copyWith(darkMode: v));
                        _update({'dark_mode': v});
                        themeNotifier.value =
                            v ? ThemeMode.dark : ThemeMode.light;
                      },
                    ),
                    const SizedBox(height: 8),
                    _LanguageTile(
                      currentLang: localeNotifier.value.languageCode,
                      onChanged: (lang) {
                        localeNotifier.value = Locale(lang);
                        _update({'language': lang});
                      },
                    ),
                    const SizedBox(height: 20),
                    _SectionHeader('Notifications'),
                    _ToggleTile(
                      icon: Icons.alarm_rounded,
                      title: 'Study Reminders',
                      subtitle: 'Get reminded before study sessions',
                      value: _settings!.studyReminders,
                      onChanged: (v) {
                        setState(() =>
                            _settings = _settings!.copyWith(studyReminders: v));
                        _update({'study_reminders': v});
                      },
                    ),
                    const SizedBox(height: 8),
                    _ToggleTile(
                      icon: Icons.bar_chart_rounded,
                      title: 'Weekly Report',
                      subtitle: 'Receive a weekly performance summary',
                      value: _settings!.weeklyReport,
                      onChanged: (v) {
                        setState(() =>
                            _settings = _settings!.copyWith(weeklyReport: v));
                        _update({'weekly_report': v});
                      },
                    ),
                    const SizedBox(height: 20),
                    _SectionHeader('AI Preferences'),
                    _ToggleTile(
                      icon: Icons.auto_awesome_rounded,
                      title: 'AI Suggestions',
                      subtitle: 'Get smart study recommendations',
                      value: _settings!.aiSuggestions,
                      onChanged: (v) {
                        setState(() =>
                            _settings = _settings!.copyWith(aiSuggestions: v));
                        _update({'ai_suggestions': v});
                      },
                    ),
                    const SizedBox(height: 20),
                    _SectionHeader('Audio'),
                    _ToggleTile(
                      icon: Icons.volume_up_rounded,
                      title: 'Sound Effects',
                      subtitle: 'Play sounds for actions',
                      value: _settings!.soundEffects,
                      onChanged: (v) {
                        setState(() =>
                            _settings = _settings!.copyWith(soundEffects: v));
                        _update({'sound_effects': v});
                      },
                    ),
                    const SizedBox(height: 20),
                    _SectionHeader('Study Goal'),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: AppColors.outlineVariant.withOpacity(0.2)),
                      ),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Icon(Icons.flag_rounded,
                                  color: AppColors.primary, size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                    Text('Daily Goal',
                                        style: TextStyle(
                                          fontFamily: 'PlusJakartaSans',
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.onSurface,
                                        )),
                                    Text(
                                        '${_settings!.dailyGoalHours.toStringAsFixed(1)} hours per day',
                                        style: TextStyle(
                                          fontFamily: 'PlusJakartaSans',
                                          fontSize: 13,
                                          color: AppColors.onSurfaceVariant,
                                        )),
                                  ])),
                            ]),
                            Slider(
                              value: _settings!.dailyGoalHours,
                              min: 0.5,
                              max: 12,
                              divisions: 23,
                              activeColor: AppColors.primary,
                              onChanged: (v) => setState(() => _settings =
                                  _settings!.copyWith(dailyGoalHours: v)),
                              onChangeEnd: (v) =>
                                  _update({'daily_goal_hours': v}),
                            ),
                          ]),
                    ),
                    const SizedBox(height: 36),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _logout,
                        icon: const Icon(Icons.logout_rounded, size: 18),
                        label: const Text('Sign Out'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: BorderSide(
                              color: AppColors.error.withOpacity(0.4)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          textStyle: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 15,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(title.toUpperCase(),
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurfaceVariant,
              letterSpacing: 1.2,
            )),
      );
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.outlineVariant.withOpacity(0.2)),
        ),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
                color: AppColors.primaryContainer.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    )),
                Text(subtitle,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 12,
                      color: AppColors.onSurfaceVariant,
                    )),
              ])),
          Switch(
              value: value,
              onChanged: onChanged,
              activeColor: AppColors.primary),
        ]),
      );
}

class _LanguageTile extends StatelessWidget {
  final String currentLang;
  final Function(String) onChanged;

  const _LanguageTile({required this.currentLang, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.2)),
      ),
      child: Row(children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
              color: AppColors.primaryContainer.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12)),
          child:
              Icon(Icons.language_rounded, color: AppColors.primary, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Language',
              style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface)),
          Text(currentLang == 'ar' ? 'العربية' : 'English',
              style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  color: AppColors.onSurfaceVariant)),
        ])),
        Row(children: [
          GestureDetector(
            onTap: () => onChanged('en'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: currentLang == 'en'
                    ? AppColors.primary
                    : AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('EN',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: currentLang == 'en'
                        ? AppColors.onPrimary
                        : AppColors.onSurfaceVariant,
                  )),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => onChanged('ar'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: currentLang == 'ar'
                    ? AppColors.primary
                    : AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('عربي',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: currentLang == 'ar'
                        ? AppColors.onPrimary
                        : AppColors.onSurfaceVariant,
                  )),
            ),
          ),
        ]),
      ]),
    );
  }
}
