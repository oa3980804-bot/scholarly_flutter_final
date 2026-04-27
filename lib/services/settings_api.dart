import '../models/models.dart';
import 'api_client.dart';

class SettingsApi {
  static SettingsApi? _instance;
  static SettingsApi get instance => _instance ??= SettingsApi._();
  SettingsApi._();

  Future<UserSettings> getSettings() async {
    final data = await api.get('/settings');
    return UserSettings.fromJson(data as Map<String, dynamic>);
  }

  Future<UserSettings> updateSettings(Map<String, dynamic> updates) async {
    final data = await api.patch('/settings', body: updates);
    return UserSettings.fromJson(data as Map<String, dynamic>);
  }
}

final settingsApi = SettingsApi.instance;
