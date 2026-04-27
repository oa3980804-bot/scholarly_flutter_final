import '../models/models.dart';
import 'api_client.dart';

class PlannerApi {
  static PlannerApi? _instance;
  static PlannerApi get instance => _instance ??= PlannerApi._();
  PlannerApi._();

  Future<List<StudyPlan>> getPlans({DateTime? weekStart}) async {
    final data = await api.get('/planner/plans', params: {
      if (weekStart != null) 'week_start': weekStart.toIso8601String(),
    });
    return (data as List<dynamic>)
        .map((e) => StudyPlan.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<StudyPlan> createPlan({
    required String subject,
    required String task,
    required DateTime scheduledDate,
    int durationMinutes = 60,
    String priority = 'normal',
    String? notes,
  }) async {
    final data = await api.post('/planner/plans', body: {
      'subject': subject,
      'task': task,
      'scheduled_date': scheduledDate.toIso8601String(),
      'duration_minutes': durationMinutes,
      'priority': priority,
      if (notes != null) 'notes': notes,
    });
    return StudyPlan.fromJson(data as Map<String, dynamic>);
  }

  Future<StudyPlan> toggleComplete(String planId) async {
    final data = await api.post('/planner/plans/$planId/toggle');
    return StudyPlan.fromJson(data as Map<String, dynamic>);
  }

  Future<StudyPlan> updatePlan(String planId, Map<String, dynamic> updates) async {
    final data = await api.patch('/planner/plans/$planId', body: updates);
    return StudyPlan.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deletePlan(String planId) async {
    await api.delete('/planner/plans/$planId');
  }

  Future<List<String>> getAiSuggestions() async {
    final data = await api.get('/planner/suggestions');
    return (data as List<dynamic>).cast<String>();
  }
}

final plannerApi = PlannerApi.instance;
