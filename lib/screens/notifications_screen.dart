import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../services/notifications_api.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotificationModel> _notifications = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final items = await notificationsApi.getNotifications();
      if (mounted) setState(() { _notifications = items; _isLoading = false; });
    } on ApiException catch (e) {
      if (mounted) setState(() { _error = e.message; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Connection error.'; _isLoading = false; });
    }
  }

  Future<void> _markAllRead() async {
    try {
      await notificationsApi.markAllRead();
      setState(() {
        _notifications = _notifications.map((n) =>
          NotificationModel(id: n.id, type: n.type, title: n.title, body: n.body,
              isRead: true, meta: n.meta, createdAt: n.createdAt)
        ).toList();
      });
    } catch (_) {}
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'study_reminder': return Icons.alarm_rounded;
      case 'ai_summary': return Icons.auto_awesome_rounded;
      case 'streak': return Icons.local_fire_department_rounded;
      case 'goal': return Icons.flag_rounded;
      case 'document': return Icons.description_rounded;
      case 'report': return Icons.bar_chart_rounded;
      default: return Icons.notifications_rounded;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'study_reminder': return AppColors.primaryContainer;
      case 'ai_summary': return AppColors.secondaryContainer;
      case 'streak': return const Color(0xFFFFE0B2);
      default: return AppColors.tertiaryContainer;
    }
  }

  Color _iconColorForType(String type) {
    switch (type) {
      case 'study_reminder': return AppColors.primary;
      case 'ai_summary': return AppColors.secondary;
      case 'streak': return const Color(0xFFE65100);
      default: return AppColors.tertiary;
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface, elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, color: AppColors.onSurface, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Notifications', style: TextStyle(
          fontFamily: 'Manrope', fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.onSurface,
        )),
        actions: [
          TextButton(
            onPressed: _markAllRead,
            child: Text('Mark all read', style: TextStyle(
              fontFamily: 'PlusJakartaSans', fontSize: 13,
              fontWeight: FontWeight.w600, color: AppColors.primary,
            )),
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2.5))
          : _error != null
              ? Center(child: Text(_error!, style: TextStyle(color: AppColors.error, fontFamily: 'PlusJakartaSans')))
              : _notifications.isEmpty
                  ? Center(child: Text('No notifications yet.', style: TextStyle(
                      fontFamily: 'PlusJakartaSans', color: AppColors.onSurfaceVariant)))
                  : RefreshIndicator(
                      onRefresh: _load,
                      color: AppColors.primary,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: _notifications.length,
                        itemBuilder: (_, i) {
                          final n = _notifications[i];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: n.isRead ? AppColors.surfaceContainerLow : AppColors.primaryContainer.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.outlineVariant.withOpacity(0.2)),
                            ),
                            child: Row(children: [
                              Container(
                                width: 44, height: 44,
                                decoration: BoxDecoration(
                                  color: _colorForType(n.type),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(_iconForType(n.type), color: _iconColorForType(n.type), size: 22),
                              ),
                              const SizedBox(width: 14),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Row(children: [
                                  Expanded(child: Text(n.title, style: TextStyle(
                                    fontFamily: 'PlusJakartaSans', fontSize: 14,
                                    fontWeight: FontWeight.w700, color: AppColors.onSurface,
                                  ))),
                                  if (!n.isRead)
                                    Container(width: 8, height: 8,
                                        decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
                                ]),
                                const SizedBox(height: 4),
                                Text(n.body, style: TextStyle(
                                  fontFamily: 'PlusJakartaSans', fontSize: 13, color: AppColors.onSurfaceVariant,
                                ), maxLines: 2, overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 6),
                                Text(_timeAgo(n.createdAt), style: TextStyle(
                                  fontFamily: 'PlusJakartaSans', fontSize: 11,
                                  color: AppColors.onSurfaceVariant.withOpacity(0.7),
                                )),
                              ])),
                            ]),
                          );
                        },
                      ),
                    ),
    );
  }
}
