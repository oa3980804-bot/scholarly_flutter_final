import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../services/auth_api.dart';
import '../services/dashboard_api.dart';
import '../services/storage_service.dart';
import '../services/user_api.dart';
import 'chat_screen.dart';
import 'knowledge_repository_screen.dart';
import 'study_planner_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const _HomeDashboard(),
    const KnowledgeRepositoryScreen(),
    const ChatScreen(),
    const StudyPlannerScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          border: Border(top: BorderSide(color: AppColors.outlineVariant.withOpacity(0.3))),
          boxShadow: [BoxShadow(color: AppColors.onSurface.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -4))],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home',
                    isActive: _selectedIndex == 0, onTap: () => setState(() => _selectedIndex = 0)),
                _NavItem(icon: Icons.library_books_outlined, activeIcon: Icons.library_books_rounded, label: 'Repository',
                    isActive: _selectedIndex == 1, onTap: () => setState(() => _selectedIndex = 1)),
                _NavItem(icon: Icons.auto_awesome_outlined, activeIcon: Icons.auto_awesome_rounded, label: 'AI Chat',
                    isActive: _selectedIndex == 2, onTap: () => setState(() => _selectedIndex = 2)),
                _NavItem(icon: Icons.calendar_today_outlined, activeIcon: Icons.calendar_today_rounded, label: 'Planner',
                    isActive: _selectedIndex == 3, onTap: () => setState(() => _selectedIndex = 3)),
                _NavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profile',
                    isActive: _selectedIndex == 4, onTap: () => setState(() => _selectedIndex = 4)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon, required this.activeIcon, required this.label,
    required this.isActive, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: isActive ? AppColors.primaryContainer : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(isActive ? activeIcon : icon,
                color: isActive ? AppColors.primary : AppColors.onSurfaceVariant, size: 22),
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(
            fontFamily: 'PlusJakartaSans', fontSize: 10, fontWeight: FontWeight.w600,
            color: isActive ? AppColors.primary : AppColors.onSurfaceVariant,
          )),
        ]),
      ),
    );
  }
}

// ── Dashboard ──────────────────────────────────────────────────────────────────

class _HomeDashboard extends StatefulWidget {
  const _HomeDashboard();
  @override
  State<_HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<_HomeDashboard> {
  DashboardStats? _stats;
  bool _isLoading = true;
  String? _error;
  String _userName = 'User';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final stats = await dashboardApi.getStats();
      final user = await userApi.getProfile();
      if (mounted) setState(() {
        _stats = stats;
        _userName = user.fullName.split(' ').first;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning,';
    if (h < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.primary,
        child: CustomScrollView(slivers: [
          SliverAppBar(
            backgroundColor: AppColors.surface.withOpacity(0.92),
            pinned: true, elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Container(
                width: 40, height: 40,
                decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.surfaceContainerHigh),
                child: ClipOval(child: Icon(Icons.person_rounded, color: AppColors.onSurfaceVariant, size: 22)),
              ),
            ),
            title: Text('Scholarly', style: TextStyle(
              fontFamily: 'Manrope', fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.primary,
            )),
            actions: [
              IconButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const NotificationsScreen())),
                icon: Icon(Icons.notifications_outlined, color: AppColors.onSurface),
              ),
              const SizedBox(width: 8),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(delegate: SliverChildListDelegate([
              const SizedBox(height: 8),
              Text(_greeting, style: TextStyle(
                fontFamily: 'PlusJakartaSans', fontSize: 15,
                color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w500,
              )),
              const SizedBox(height: 4),
              Text('Hello, $_userName 👋', style: TextStyle(
                fontFamily: 'Manrope', fontSize: 32, fontWeight: FontWeight.w800,
                color: AppColors.onSurface, letterSpacing: -0.5,
              )),
              const SizedBox(height: 24),

              if (_isLoading)
                const Center(child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: CircularProgressIndicator(),
                ))
              else if (_error != null)
                Center(child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(children: [
                    Icon(Icons.wifi_off_rounded, color: AppColors.outlineVariant, size: 48),
                    const SizedBox(height: 12),
                    Text('Could not load data', style: TextStyle(
                      fontFamily: 'PlusJakartaSans', fontSize: 15, color: AppColors.onSurfaceVariant,
                    )),
                    const SizedBox(height: 4),
                    Text(_error!, style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 12,
                        color: AppColors.onSurfaceVariant), textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(onPressed: _load, child: const Text('Retry')),
                  ]),
                ))
              else ...[
                // Stats cards
                Row(children: [
                  Expanded(child: _StatCard(
                    title: 'Daily Goal',
                    subtitle: '${_stats!.goalProgressPercent.toStringAsFixed(0)}% complete',
                    badge: 'Today',
                    content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: (_stats!.goalProgressPercent / 100).clamp(0.0, 1.0),
                          minHeight: 10,
                          backgroundColor: AppColors.surfaceContainer,
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text('${_stats!.totalHoursToday} hrs', style: TextStyle(
                          fontFamily: 'PlusJakartaSans', fontSize: 12,
                          fontWeight: FontWeight.w700, color: AppColors.primary,
                        )),
                        Text('${_stats!.totalHoursThisWeek} wk', style: TextStyle(
                          fontFamily: 'PlusJakartaSans', fontSize: 12, color: AppColors.onSurfaceVariant,
                        )),
                      ]),
                    ]),
                  )),
                  const SizedBox(width: 14),
                  Expanded(child: _StatCard(
                    title: 'Streak',
                    subtitle: 'Keep it up!',
                    badge: '🔥',
                    content: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text('${_stats!.streakDays}', style: TextStyle(
                        fontFamily: 'Manrope', fontSize: 44, fontWeight: FontWeight.w800,
                        color: AppColors.primary, height: 1,
                      )),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8, left: 4),
                        child: Text('days', style: TextStyle(
                          fontFamily: 'PlusJakartaSans', fontSize: 13, color: AppColors.onSurfaceVariant,
                        )),
                      ),
                    ]),
                  )),
                ]),
                const SizedBox(height: 14),

                // Tasks card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.outlineVariant.withOpacity(0.4)),
                  ),
                  child: Row(children: [
                    Icon(Icons.task_alt_rounded, color: AppColors.primary, size: 22),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Tasks this week', style: TextStyle(
                        fontFamily: 'PlusJakartaSans', fontSize: 13, color: AppColors.onSurfaceVariant,
                      )),
                      Text('${_stats!.completedTasks} / ${_stats!.totalTasks} completed',
                        style: TextStyle(fontFamily: 'Manrope', fontSize: 16,
                            fontWeight: FontWeight.w700, color: AppColors.onSurface)),
                    ])),
                    if (_stats!.totalTasks > 0)
                      Text('${(_stats!.completedTasks / _stats!.totalTasks * 100).toStringAsFixed(0)}%',
                        style: TextStyle(fontFamily: 'Manrope', fontSize: 20,
                            fontWeight: FontWeight.w800, color: AppColors.primary)),
                  ]),
                ),
                const SizedBox(height: 20),

                // AI Chat card
                GestureDetector(
                  onTap: () {
                    final homeState = context.findAncestorStateOfType<_HomeScreenState>();
                    homeState?.setState(() => homeState._selectedIndex = 2);
                  },
                  child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                      colors: [Color(0xFF50662B), Color(0xFF3D5520)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(
                      color: AppColors.primary.withOpacity(0.25),
                      blurRadius: 20, offset: const Offset(0, 8),
                    )],
                  ),
                  child: Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Container(width: 6, height: 6,
                              decoration: const BoxDecoration(color: Color(0xFF9EFA5E), shape: BoxShape.circle)),
                          const SizedBox(width: 6),
                          const Text('AI Tutor Ready', style: TextStyle(
                            fontFamily: 'PlusJakartaSans', fontSize: 11,
                            fontWeight: FontWeight.w600, color: Colors.white,
                          )),
                        ]),
                      ),
                      const SizedBox(height: 12),
                      const Text('What would you\nlike to learn today?', style: TextStyle(
                        fontFamily: 'Manrope', fontSize: 22, fontWeight: FontWeight.w800,
                        color: Colors.white, height: 1.25,
                      )),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(0.2)),
                        ),
                        child: const Text('Ask me anything →', style: TextStyle(
                          fontFamily: 'PlusJakartaSans', fontSize: 13,
                          fontWeight: FontWeight.w600, color: Colors.white,
                        )),
                      ),
                    ])),
                    Container(
                      width: 64, height: 64,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 32),
                    ),
                  ]),
                ),
                ),
                const SizedBox(height: 32),
              ],
            ])),
          ),
        ]),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badge;
  final Widget content;

  const _StatCard({required this.title, required this.subtitle, required this.badge, required this.content});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(child: Text(title, style: TextStyle(
            fontFamily: 'PlusJakartaSans', fontSize: 12, fontWeight: FontWeight.w700,
            color: AppColors.onSurfaceVariant,
          ), maxLines: 1)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primaryContainer, borderRadius: BorderRadius.circular(10),
            ),
            child: Text(badge, style: TextStyle(
              fontFamily: 'PlusJakartaSans', fontSize: 10, fontWeight: FontWeight.w700,
              color: AppColors.primary,
            )),
          ),
        ]),
        const SizedBox(height: 12),
        content,
        const SizedBox(height: 8),
        Text(subtitle, style: TextStyle(
          fontFamily: 'PlusJakartaSans', fontSize: 11, color: AppColors.onSurfaceVariant,
        )),
      ]),
    );
  }
}
