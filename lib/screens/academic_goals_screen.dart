import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/user_api.dart';
import '../models/models.dart';
import 'home_screen.dart';

class AcademicGoalsScreen extends StatefulWidget {
  const AcademicGoalsScreen({super.key});

  @override
  State<AcademicGoalsScreen> createState() => _AcademicGoalsScreenState();
}

class _AcademicGoalsScreenState extends State<AcademicGoalsScreen> {
  final Set<String> _selectedGoals = {};
  final Set<String> _selectedSubjects = {};
  final TextEditingController _targetCtrl = TextEditingController();
  bool _isLoading = false;

  static const _goals = [
    {'icon': Icons.emoji_events_rounded, 'title': 'Improve GPA', 'desc': 'Focus on consistent academic excellence.', 'color': 'primary'},
    {'icon': Icons.auto_stories_rounded, 'title': 'Research Excellence', 'desc': 'Elevate your methodology and publications.', 'color': 'tertiary'},
    {'icon': Icons.timer_rounded, 'title': 'Exam Preparation', 'desc': 'Structured revision and mastery strategies.', 'color': 'secondary'},
    {'icon': Icons.psychology_rounded, 'title': 'Deep Learning', 'desc': 'Go beyond the curriculum for mastery.', 'color': 'primary'},
  ];

  static const _subjects = [
    'Mathematics', 'Physics', 'Chemistry', 'Biology',
    'Computer Science', 'Economics', 'Philosophy', 'History',
    'Literature', 'Psychology', 'Engineering', 'Medicine',
  ];

  Color _iconColor(String c) {
    if (c == 'tertiary') return AppColors.tertiary;
    if (c == 'secondary') return AppColors.secondary;
    return AppColors.primary;
  }

  Color _iconBg(String c) {
    if (c == 'tertiary') return AppColors.tertiaryContainer;
    if (c == 'secondary') return AppColors.secondaryContainer;
    return AppColors.primaryContainer;
  }

  void _continue() async {
    if (_selectedGoals.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one goal.')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      await userApi.updateProfile(subjects: _selectedSubjects.toList());
    } catch (_) {}

    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
        (r) => false,
      );
    }
  }

  @override
  void dispose() {
    _targetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Row(children: [
              Text('Scholarly', style: TextStyle(
                fontFamily: 'Manrope', fontSize: 18, fontWeight: FontWeight.w800,
                color: AppColors.primary,
              )),
            ]),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Set Your\nAcademic Goals', style: TextStyle(
                  fontFamily: 'Manrope', fontSize: 36, fontWeight: FontWeight.w800,
                  color: AppColors.onSurface, letterSpacing: -0.8, height: 1.1,
                )),
                const SizedBox(height: 8),
                Text("Let's personalize your journey to build the perfect thinking space.",
                  style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15,
                      color: AppColors.onSurfaceVariant)),
                const SizedBox(height: 32),

                // Goals grid
                Text('WHAT ARE YOU AIMING FOR?', style: TextStyle(
                  fontFamily: 'PlusJakartaSans', fontSize: 10, fontWeight: FontWeight.w700,
                  color: AppColors.onSurfaceVariant, letterSpacing: 1.5,
                )),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.1,
                  children: _goals.map((goal) {
                    final isSelected = _selectedGoals.contains(goal['title'] as String);
                    return GestureDetector(
                      onTap: () => setState(() {
                        if (isSelected) _selectedGoals.remove(goal['title']);
                        else _selectedGoals.add(goal['title'] as String);
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primaryContainer : AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? AppColors.primary.withOpacity(0.4) : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Container(
                            width: 44, height: 44,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary.withOpacity(0.15)
                                  : _iconBg(goal['color'] as String),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(goal['icon'] as IconData,
                                color: isSelected ? AppColors.primary : _iconColor(goal['color'] as String),
                                size: 22),
                          ),
                          const SizedBox(height: 12),
                          Text(goal['title'] as String, style: TextStyle(
                            fontFamily: 'Manrope', fontSize: 14, fontWeight: FontWeight.w800,
                            color: AppColors.onSurface,
                          )),
                          const SizedBox(height: 4),
                          Text(goal['desc'] as String, style: TextStyle(
                            fontFamily: 'PlusJakartaSans', fontSize: 11,
                            color: AppColors.onSurfaceVariant,
                          ), maxLines: 2, overflow: TextOverflow.ellipsis),
                        ]),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 28),

                // Subjects
                Text('YOUR SUBJECTS', style: TextStyle(
                  fontFamily: 'PlusJakartaSans', fontSize: 10, fontWeight: FontWeight.w700,
                  color: AppColors.onSurfaceVariant, letterSpacing: 1.5,
                )),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: _subjects.map((subject) {
                    final isSelected = _selectedSubjects.contains(subject);
                    return GestureDetector(
                      onTap: () => setState(() {
                        if (isSelected) _selectedSubjects.remove(subject);
                        else _selectedSubjects.add(subject);
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : AppColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(subject, style: TextStyle(
                          fontFamily: 'PlusJakartaSans', fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? AppColors.onPrimary : AppColors.onSurface,
                        )),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 28),

                // Specific target
                Text('SET A SPECIFIC TARGET', style: TextStyle(
                  fontFamily: 'PlusJakartaSans', fontSize: 10, fontWeight: FontWeight.w700,
                  color: AppColors.onSurfaceVariant, letterSpacing: 1.5,
                )),
                const SizedBox(height: 12),
                TextField(
                  controller: _targetCtrl,
                  style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15, color: AppColors.onSurface),
                  decoration: InputDecoration(
                    hintText: 'e.g., Finish Thesis by December',
                    hintStyle: TextStyle(color: AppColors.onSurfaceVariant.withOpacity(0.5),
                        fontFamily: 'PlusJakartaSans', fontSize: 15),
                    filled: true, fillColor: AppColors.surfaceContainerLow,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: AppColors.primary.withOpacity(0.3), width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  ),
                ),
                const SizedBox(height: 40),
              ]),
            ),
          ),

          // Continue button
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _continue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary, foregroundColor: AppColors.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 0,
                ),
                child: _isLoading
                    ? SizedBox(width: 22, height: 22,
                        child: CircularProgressIndicator(color: AppColors.onPrimary, strokeWidth: 2.5))
                    : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('Enter The Atrium', style: TextStyle(
                          fontFamily: 'PlusJakartaSans', fontSize: 16, fontWeight: FontWeight.w700,
                          color: AppColors.onPrimary,
                        )),
                        const SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, color: AppColors.onPrimary, size: 20),
                      ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
