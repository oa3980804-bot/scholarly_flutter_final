import '../models/models.dart';
import 'api_client.dart';

class ChatApi {
  static ChatApi? _instance;
  static ChatApi get instance => _instance ??= ChatApi._();
  ChatApi._();

  Future<List<ChatSession>> getSessions() async {
    final data = await api.get('/chat/sessions');
    return (data as List<dynamic>)
        .map((e) => ChatSession.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> getSession(String sessionId) async {
    final data = await api.get('/chat/sessions/$sessionId');
    return data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> sendMessage({
    required String message,
    String? sessionId,
  }) async {
    final data = await api.post('/chat/send', body: {
      'message': message,
      if (sessionId != null) 'session_id': sessionId,
    });
    return data as Map<String, dynamic>;
  }

  Future<void> deleteSession(String sessionId) async {
    await api.delete('/chat/sessions/$sessionId');
  }
}

final chatApi = ChatApi.instance;
