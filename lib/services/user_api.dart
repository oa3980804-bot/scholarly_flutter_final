import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/models.dart';
import 'api_client.dart';
import 'storage_service.dart';

class UserApi {
  static UserApi? _instance;
  static UserApi get instance => _instance ??= UserApi._();
  UserApi._();

  Future<UserModel> getProfile() async {
    final data = await api.get('/users/me');
    return UserModel.fromJson(data as Map<String, dynamic>);
  }

  Future<UserModel> updateProfile({
    String? fullName,
    double? dailyGoalHours,
    List<String>? subjects,
  }) async {
    final body = <String, dynamic>{};
    if (fullName != null) body['full_name'] = fullName;
    if (dailyGoalHours != null) body['daily_goal_hours'] = dailyGoalHours;
    if (subjects != null) body['subjects'] = subjects;
    final data = await api.patch('/users/me', body: body);
    return UserModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> uploadAvatar(Uint8List bytes, String filename) async {
    final uri = Uri.parse('${ApiConfig.apiBase}/users/avatar');
    final req = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer ${StorageService.instance.accessToken ?? ""}'
      ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: filename));
    await req.send();
  }
}

final userApi = UserApi.instance;
