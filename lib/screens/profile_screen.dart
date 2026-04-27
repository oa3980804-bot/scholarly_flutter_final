import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../services/auth_api.dart';
import '../services/dashboard_api.dart';
import '../services/storage_service.dart';
import '../services/user_api.dart';
import 'settings_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserModel? _user;
  DashboardStats? _stats;
  bool _isLoading = true;
  Uint8List? _avatarBytes;
  bool _isUploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final user = await authApi.getMe();
      final stats = await dashboardApi.getStats();
      if (mounted) {
        await StorageService.instance.saveUserInfo(
            userId: user.id, email: user.email, name: user.fullName);
        setState(() { _user = user; _stats = stats; _isLoading = false; });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _pickAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, maxWidth: 512, maxHeight: 512, imageQuality: 85);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    setState(() { _avatarBytes = bytes; _isUploadingAvatar = true; });
    try {
      await userApi.uploadAvatar(bytes, picked.name);
    } catch (_) {}
    if (mounted) setState(() => _isUploadingAvatar = false);
  }

  void _editProfile() {
    final nameCtrl = TextEditingController(text: _user?.fullName ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Edit Profile', style: TextStyle(
          fontFamily: 'Manrope', fontWeight: FontWeight.w800, color: AppColors.onSurface)),
        content: TextField(
          controller: nameCtrl,
          style: TextStyle(fontFamily: 'PlusJakartaSans', color: AppColors.onSurface),
          decoration: InputDecoration(
            labelText: 'Full Name',
            filled: true, fillColor: AppColors.surfaceContainer,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel', style: TextStyle(color: AppColors.onSurfaceVariant))),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                final updated = await userApi.updateProfile(fullName: nameCtrl.text.trim());
                setState(() => _user = updated);
              } catch (_) {}
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary, foregroundColor: AppColors.onPrimary),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _addSubject() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Add Subject', style: TextStyle(
          fontFamily: 'Manrope', fontWeight: FontWeight.w800, color: AppColors.onSurface)),
        content: TextField(
          controller: ctrl,
          style: TextStyle(fontFamily: 'PlusJakartaSans', color: AppColors.onSurface),
          decoration: InputDecoration(
            labelText: 'Subject name',
            filled: true, fillColor: AppColors.surfaceContainer,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel', style: TextStyle(color: AppColors.onSurfaceVariant))),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              if (ctrl.text.trim().isEmpty) return;
              try {
                final current = _user?.subjects ?? [];
                final updated = await userApi.updateProfile(
                    subjects: [...current, ctrl.text.trim()]);
                setState(() => _user = updated);
              } catch (_) {}
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary, foregroundColor: AppColors.onPrimary),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _signOut() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Sign Out', style: TextStyle(
          fontFamily: 'Manrope', fontWeight: FontWeight.w800, color: AppColors.onSurface)),
        content: Text('Are you sure you want to sign out?',
          style: TextStyle(fontFamily: 'PlusJakartaSans', color: AppColors.onSurfaceVariant)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel', style: TextStyle(color: AppColors.onSurfaceVariant))),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await authApi.logout();
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error, foregroundColor: Colors.white),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = _user?.fullName ?? StorageService.instance.userName ?? 'Student';
    final email = _user?.email ?? StorageService.instance.userEmail ?? '';
    final subjects = _user?.subjects ?? [];

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220, pinned: true,
            backgroundColor: AppColors.surface, elevation: 0,
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen())),
                icon: Icon(Icons.settings_outlined, color: AppColors.onSurface),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Color(0xFFD2ECA2), Color(0xFFFBF9F2)],
                  ),
                ),
                child: SafeArea(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const SizedBox(height: 32),
                    GestureDetector(
                      onTap: _pickAvatar,
                      child: Stack(children: [
                        Container(
                          width: 88, height: 88,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.surfaceContainerHigh,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: ClipOval(
                            child: _avatarBytes != null
                                ? Image.memory(_avatarBytes!, fit: BoxFit.cover)
                                : Icon(Icons.person_rounded, color: AppColors.onSurfaceVariant, size: 44),
                          ),
                        ),
                        Positioned(right: 0, bottom: 0,
                          child: Container(
                            width: 28, height: 28,
                            decoration: BoxDecoration(
                              color: _isUploadingAvatar ? AppColors.onSurfaceVariant : AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: _isUploadingAvatar
                                ? const Padding(
                                    padding: EdgeInsets.all(6),
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 14),
                          )),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    Text(name, style: TextStyle(
                      fontFamily: 'Manrope', fontSize: 22, fontWeight: FontWeight.w800,
                      color: AppColors.onSurface,
                    )),
                    Text(email, style: TextStyle(
                      fontFamily: 'PlusJakartaSans', fontSize: 13, color: AppColors.onSurfaceVariant,
                    )),
                  ]),
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Stats
                Row(children: [
                  _StatTile(label: 'Study Hours',
                    value: _stats != null ? '${_stats!.totalHoursThisWeek}h' : '--',
                    icon: Icons.schedule_rounded),
                  const SizedBox(width: 10),
                  _StatTile(label: 'Day Streak',
                    value: _stats != null ? '${_stats!.streakDays} 🔥' : '--',
                    icon: Icons.local_fire_department_rounded),
                  const SizedBox(width: 10),
                  _StatTile(label: 'Tasks Done',
                    value: _stats != null ? '${_stats!.completedTasks}' : '--',
                    icon: Icons.check_circle_outline_rounded),
                ]),
                const SizedBox(height: 24),

                // Subjects
                _SectionTitle(title: 'My Subjects'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: [
                    ...subjects.asMap().entries.map((e) {
                      final colors = [AppColors.primaryContainer, AppColors.secondaryContainer,
                          AppColors.tertiaryContainer, const Color(0xFFFFE0B2)];
                      return _SubjectChip(label: e.value as String, color: colors[e.key % colors.length]);
                    }),
                    GestureDetector(
                      onTap: _addSubject,
                      child: const _SubjectChip(label: '+ Add Subject', isAdd: true),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Account
                _SectionTitle(title: 'Account'),
                const SizedBox(height: 12),
                _MenuGroup(items: [
                  _MenuItem(icon: Icons.person_outline_rounded, label: 'Edit Profile', onTap: _editProfile),
                  _MenuItem(icon: Icons.school_outlined, label: 'Academic Settings',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
                  _MenuItem(icon: Icons.notifications_outlined, label: 'Notification Preferences', onTap: () {}),
                ]),
                const SizedBox(height: 16),

                // Preferences
                _SectionTitle(title: 'Preferences'),
                const SizedBox(height: 12),
                _MenuGroup(items: [
                  _MenuItem(icon: Icons.settings_outlined, label: 'App Settings',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
                  _MenuItem(icon: Icons.language_rounded, label: 'Language',
                    trailing: Text('English', style: TextStyle(fontFamily: 'PlusJakartaSans',
                        fontSize: 13, color: AppColors.onSurfaceVariant)),
                    onTap: () {}),
                ]),
                const SizedBox(height: 16),

                // Support
                _SectionTitle(title: 'Support'),
                const SizedBox(height: 12),
                _MenuGroup(items: [
                  _MenuItem(icon: Icons.help_outline_rounded, label: 'Help & FAQ', onTap: () {}),
                  _MenuItem(icon: Icons.privacy_tip_outlined, label: 'Privacy Policy', onTap: () {}),
                  _MenuItem(icon: Icons.star_outline_rounded, label: 'Rate the App', onTap: () {}),
                ]),
                const SizedBox(height: 16),

                // Sign Out
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _signOut,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.error.withOpacity(0.4)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      backgroundColor: AppColors.error.withOpacity(0.04),
                    ),
                    icon: Icon(Icons.logout_rounded, color: AppColors.error, size: 18),
                    label: Text('Sign Out', style: TextStyle(
                      fontFamily: 'PlusJakartaSans', fontSize: 15,
                      fontWeight: FontWeight.w700, color: AppColors.error,
                    )),
                  ),
                ),
                const SizedBox(height: 80),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _StatTile({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow, borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(fontFamily: 'Manrope', fontSize: 20,
            fontWeight: FontWeight.w800, color: AppColors.onSurface)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 10,
            color: AppColors.onSurfaceVariant)),
      ]),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});
  @override
  Widget build(BuildContext context) => Text(title, style: TextStyle(
    fontFamily: 'Manrope', fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.onSurface));
}

class _SubjectChip extends StatelessWidget {
  final String label;
  final Color? color;
  final bool isAdd;
  const _SubjectChip({required this.label, this.color, this.isAdd = false});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: isAdd ? Colors.transparent : (color ?? AppColors.primaryContainer).withOpacity(0.6),
      borderRadius: BorderRadius.circular(20),
      border: isAdd ? Border.all(color: AppColors.outlineVariant) : null,
    ),
    child: Text(label, style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 13,
        fontWeight: FontWeight.w600, color: isAdd ? AppColors.onSurfaceVariant : AppColors.primary)),
  );
}

class _MenuGroup extends StatelessWidget {
  final List<_MenuItem> items;
  const _MenuGroup({required this.items});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.2))),
    child: Column(children: items.asMap().entries.map((entry) => Column(children: [
      entry.value,
      if (entry.key < items.length - 1)
        Divider(height: 1, indent: 56, color: AppColors.outlineVariant.withOpacity(0.2)),
    ])).toList()),
  );
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback onTap;
  const _MenuItem({required this.icon, required this.label, this.trailing, required this.onTap});

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    leading: Container(
      width: 36, height: 36,
      decoration: BoxDecoration(color: AppColors.surfaceContainer, borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, size: 18, color: AppColors.onSurfaceVariant),
    ),
    title: Text(label, style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 14,
        fontWeight: FontWeight.w600, color: AppColors.onSurface)),
    trailing: trailing ?? Icon(Icons.chevron_right_rounded, color: AppColors.outlineVariant, size: 20),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
  );
}
