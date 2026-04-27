import '../models/models.dart';
import 'api_client.dart';

class NotificationsApi {
  static NotificationsApi? _instance;
  static NotificationsApi get instance => _instance ??= NotificationsApi._();
  NotificationsApi._();

  Future<List<NotificationModel>> getNotifications({
    int page = 1,
    int perPage = 20,
    bool unreadOnly = false,
  }) async {
    final body = await api.getPaginated('/notifications', params: {
      'page': page.toString(),
      'per_page': perPage.toString(),
      if (unreadOnly) 'unread_only': 'true',
    });
    final data = body as Map<String, dynamic>;
    return (data['data'] as List<dynamic>)
        .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<int> getUnreadCount() async {
    final data = await api.get('/notifications/unread-count');
    return (data as Map<String, dynamic>)['unread_count'] as int;
  }

  Future<void> markRead(List<String> ids) async {
    await api.post('/notifications/mark-read', body: {
      'notification_ids': ids,
    });
  }

  Future<void> markAllRead() async {
    await api.post('/notifications/mark-all-read');
  }

  Future<void> deleteNotification(String id) async {
    await api.delete('/notifications/$id');
  }
}

final notificationsApi = NotificationsApi.instance;
