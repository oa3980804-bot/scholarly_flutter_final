import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/user_api.dart';
import '../services/storage_service.dart';
import '../models/models.dart';
import 'academic_goals_screen.dart';

class CreateProfileScreen extends StatefulWidget {
  final String email;
  const CreateProfileScreen({super.key, required this.email});

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final _nameCtrl = TextEditingController();
  String _selectedYear = '1st Year';
  String _selectedField = 'Computer Science';
  bool _isLoading = false;
  String? _error;

  static const _years = ['1st Year', '2nd Year', '3rd Year', '4th Year', 'Masters', 'PhD'];
  static const _fields = [
    'Computer Science', 'Engineering', 'Medicine', 'Law', 'Business',
    'Arts & Humanities', 'Natural Sciences', 'Social Sciences', 'Other',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _continue() async {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Please enter your name.');
      return;
    }

    setState(() { _isLoading = true; _error = null; });
    try {
      await userApi.updateProfile(
        fullName: _nameCtrl.text.trim(),
        subjects: [_selectedField],
      );
      await StorageService.instance.saveUserInfo(
        userId: StorageService.instance.userId ?? '',
        email: widget.email,
        name: _nameCtrl.text.trim(),
      );
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const AcademicGoalsScreen()));
      }
    } catch (_) {
      // even if API fails, continue
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const AcademicGoalsScreen()));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
                Text('Set Up Your\nScholar Profile', style: TextStyle(
                  fontFamily: 'Manrope', fontSize: 36, fontWeight: FontWeight.w800,
                  color: AppColors.onSurface, letterSpacing: -0.8, height: 1.1,
                )),
                const SizedBox(height: 8),
                Text("Let's personalize your academic journey to curate the perfect thinking space.",
                  style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15,
                      color: AppColors.onSurfaceVariant)),
                const SizedBox(height: 32),

                // Avatar placeholder
                Center(
                  child: Stack(children: [
                    Container(
                      width: 100, height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primaryContainer,
                        border: Border.all(color: AppColors.primary.withOpacity(0.2), width: 2),
                      ),
                      child: Icon(Icons.person_rounded, color: AppColors.primary, size: 48),
                    ),
                    Positioned(
                      bottom: 0, right: 0,
                      child: Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.surface, width: 2),
                        ),
                        child: Icon(Icons.camera_alt_rounded, color: AppColors.onPrimary, size: 16),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text('Scholar Portrait', style: TextStyle(
                    fontFamily: 'Manrope', fontSize: 14, fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  )),
                ),
                const SizedBox(height: 32),

                if (_error != null) ...[
                  Container(
                    width: double.infinity, padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.error.withOpacity(0.3)),
                    ),
                    child: Text(_error!, style: TextStyle(
                      color: AppColors.error, fontSize: 13, fontFamily: 'PlusJakartaSans',
                    )),
                  ),
                  const SizedBox(height: 20),
                ],

                // Full Name
                _label('Full Name'),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameCtrl,
                  style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15, color: AppColors.onSurface),
                  decoration: _dec('Enter your scholarly name', Icons.person_outline_rounded),
                ),
                const SizedBox(height: 20),

                // Field of Study
                _label('Field of Study'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedField,
                  decoration: _dec('Select field', Icons.school_outlined).copyWith(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  ),
                  items: _fields.map((f) => DropdownMenuItem(value: f,
                      child: Text(f, style: const TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15)))).toList(),
                  onChanged: (v) => setState(() => _selectedField = v!),
                ),
                const SizedBox(height: 20),

                // Academic Year
                _label('Academic Year'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: _years.map((year) {
                    final isSelected = _selectedYear == year;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedYear = year),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : AppColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(year, style: TextStyle(
                          fontFamily: 'PlusJakartaSans', fontSize: 13, fontWeight: FontWeight.w600,
                          color: isSelected ? AppColors.onPrimary : AppColors.onSurface,
                        )),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 40),
              ]),
            ),
          ),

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
                        Text('Continue', style: TextStyle(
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

  Widget _label(String t) => Text(t.toUpperCase(), style: TextStyle(
    fontFamily: 'PlusJakartaSans', fontSize: 10, fontWeight: FontWeight.w700,
    color: AppColors.onSurfaceVariant, letterSpacing: 1.5,
  ));

  InputDecoration _dec(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: AppColors.onSurfaceVariant.withOpacity(0.5),
        fontFamily: 'PlusJakartaSans', fontSize: 15),
    prefixIcon: Icon(icon, color: AppColors.onSurfaceVariant.withOpacity(0.6), size: 20),
    filled: true, fillColor: AppColors.surfaceContainerLow,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: AppColors.primary.withOpacity(0.3), width: 1.5),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
  );
}
