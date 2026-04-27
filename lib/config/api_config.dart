class ApiConfig {
  // Android Emulator  → http://10.0.2.2:8000
  // iOS Simulator     → http://localhost:8000
  // Physical Device   → http://192.168.1.5:8000
  static const String baseUrl = 'http://localhost:8000';
  static const String apiBase = '$baseUrl/api/v1';
}
