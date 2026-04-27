import '../models/models.dart';
import 'api_client.dart';

class DashboardApi {
  static DashboardApi? _instance;
  static DashboardApi get instance => _instance ??= DashboardApi._();
  DashboardApi._();

  Future<DashboardStats> getStats() async {
    final data = await api.get('/dashboard/stats');
    return DashboardStats.fromJson(data as Map<String, dynamic>);
  }

  Future<void> logStudySession({
    required int durationMinutes,
    String? subject,
  }) async {
    await api.post('/dashboard/log-session', body: {
      'duration_minutes': durationMinutes,
      if (subject != null) 'subject': subject,
    });
  }
}

final dashboardApi = DashboardApi.instance;
