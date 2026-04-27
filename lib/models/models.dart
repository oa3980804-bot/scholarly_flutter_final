// ─────────────────────────────────────────────
//  User
// ─────────────────────────────────────────────

class UserModel {
  final String id;
  final String email;
  final String fullName;
  final bool isActive;
  final bool isVerified;
  final String? avatarUrl;
  final double dailyGoalHours;
  final List<String> subjects;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.isActive,
    required this.isVerified,
    this.avatarUrl,
    required this.dailyGoalHours,
    required this.subjects,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id: j['id'] as String,
        email: j['email'] as String,
        fullName: j['full_name'] as String,
        isActive: j['is_active'] as bool,
        isVerified: j['is_verified'] as bool,
        avatarUrl: j['avatar_url'] as String?,
        dailyGoalHours: (j['daily_goal_hours'] as num).toDouble(),
        subjects: (j['subjects'] as List<dynamic>? ?? []).cast<String>(),
        createdAt: DateTime.parse(j['created_at'] as String),
      );
}

// ─────────────────────────────────────────────
//  Auth
// ─────────────────────────────────────────────

class TokenModel {
  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresIn;

  const TokenModel({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
  });

  factory TokenModel.fromJson(Map<String, dynamic> j) => TokenModel(
        accessToken: j['access_token'] as String,
        refreshToken: j['refresh_token'] as String,
        tokenType: j['token_type'] as String,
        expiresIn: j['expires_in'] as int,
      );
}

// ─────────────────────────────────────────────
//  Dashboard
// ─────────────────────────────────────────────

class DailyStats {
  final String date;
  final double hours;

  const DailyStats({required this.date, required this.hours});

  factory DailyStats.fromJson(Map<String, dynamic> j) => DailyStats(
        date: j['date'] as String,
        hours: (j['hours'] as num).toDouble(),
      );
}

class DashboardStats {
  final double totalHoursThisWeek;
  final double totalHoursToday;
  final int streakDays;
  final int completedTasks;
  final int totalTasks;
  final double goalProgressPercent;
  final List<DailyStats> weeklyChart;
  final List<Map<String, dynamic>> recentSessions;

  const DashboardStats({
    required this.totalHoursThisWeek,
    required this.totalHoursToday,
    required this.streakDays,
    required this.completedTasks,
    required this.totalTasks,
    required this.goalProgressPercent,
    required this.weeklyChart,
    required this.recentSessions,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> j) => DashboardStats(
        totalHoursThisWeek: (j['total_hours_this_week'] as num).toDouble(),
        totalHoursToday: (j['total_hours_today'] as num).toDouble(),
        streakDays: j['streak_days'] as int,
        completedTasks: j['completed_tasks'] as int,
        totalTasks: j['total_tasks'] as int,
        goalProgressPercent: (j['goal_progress_percent'] as num).toDouble(),
        weeklyChart: (j['weekly_chart'] as List<dynamic>)
            .map((e) => DailyStats.fromJson(e as Map<String, dynamic>))
            .toList(),
        recentSessions:
            (j['recent_sessions'] as List<dynamic>).cast<Map<String, dynamic>>(),
      );
}

// ─────────────────────────────────────────────
//  Chat
// ─────────────────────────────────────────────

class ChatSession {
  final String id;
  final String title;
  final bool isActive;
  final DateTime createdAt;

  const ChatSession({
    required this.id,
    required this.title,
    required this.isActive,
    required this.createdAt,
  });

  factory ChatSession.fromJson(Map<String, dynamic> j) => ChatSession(
        id: j['id'] as String,
        title: j['title'] as String,
        isActive: j['is_active'] as bool,
        createdAt: DateTime.parse(j['created_at'] as String),
      );
}

class ChatMessage {
  final String id;
  final String role;
  final String content;
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        id: j['id'] as String,
        role: j['role'] as String,
        content: j['content'] as String,
        createdAt: DateTime.parse(j['created_at'] as String),
      );

  bool get isUser => role == 'user';
}

// ─────────────────────────────────────────────
//  Study Planner
// ─────────────────────────────────────────────

class StudyPlan {
  final String id;
  final String subject;
  final String task;
  final DateTime scheduledDate;
  final int durationMinutes;
  final String priority;
  final bool isCompleted;
  final String? notes;
  final DateTime createdAt;

  const StudyPlan({
    required this.id,
    required this.subject,
    required this.task,
    required this.scheduledDate,
    required this.durationMinutes,
    required this.priority,
    required this.isCompleted,
    this.notes,
    required this.createdAt,
  });

  factory StudyPlan.fromJson(Map<String, dynamic> j) => StudyPlan(
        id: j['id'] as String,
        subject: j['subject'] as String,
        task: j['task'] as String,
        scheduledDate: DateTime.parse(j['scheduled_date'] as String),
        durationMinutes: j['duration_minutes'] as int,
        priority: j['priority'] as String,
        isCompleted: j['is_completed'] as bool,
        notes: j['notes'] as String?,
        createdAt: DateTime.parse(j['created_at'] as String),
      );
}

// ─────────────────────────────────────────────
//  Library
// ─────────────────────────────────────────────

class LibraryItem {
  final String id;
  final String title;
  final String itemType;
  final String? subject;
  final String? fileUrl;
  final String? content;
  final bool isFavorite;
  final int? sizeBytes;
  final DateTime createdAt;

  const LibraryItem({
    required this.id,
    required this.title,
    required this.itemType,
    this.subject,
    this.fileUrl,
    this.content,
    required this.isFavorite,
    this.sizeBytes,
    required this.createdAt,
  });

  factory LibraryItem.fromJson(Map<String, dynamic> j) => LibraryItem(
        id: j['id'] as String,
        title: j['title'] as String,
        itemType: j['item_type'] as String,
        subject: j['subject'] as String?,
        fileUrl: j['file_url'] as String?,
        content: j['content'] as String?,
        isFavorite: j['is_favorite'] as bool,
        sizeBytes: j['size_bytes'] as int?,
        createdAt: DateTime.parse(j['created_at'] as String),
      );
}

// ─────────────────────────────────────────────
//  Notification
// ─────────────────────────────────────────────

class NotificationModel {
  final String id;
  final String type;
  final String title;
  final String body;
  final bool isRead;
  final Map<String, dynamic>? meta;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.isRead,
    this.meta,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> j) =>
      NotificationModel(
        id: j['id'] as String,
        type: j['type'] as String,
        title: j['title'] as String,
        body: j['body'] as String,
        isRead: j['is_read'] as bool,
        meta: j['meta'] as Map<String, dynamic>?,
        createdAt: DateTime.parse(j['created_at'] as String),
      );
}

// ─────────────────────────────────────────────
//  Settings
// ─────────────────────────────────────────────

class UserSettings {
  final bool darkMode;
  final bool studyReminders;
  final bool aiSuggestions;
  final bool weeklyReport;
  final bool soundEffects;
  final String language;
  final String aiLearningStyle;
  final String responseLanguage;
  final double dailyGoalHours;

  const UserSettings({
    required this.darkMode,
    required this.studyReminders,
    required this.aiSuggestions,
    required this.weeklyReport,
    required this.soundEffects,
    required this.language,
    required this.aiLearningStyle,
    required this.responseLanguage,
    required this.dailyGoalHours,
  });

  factory UserSettings.fromJson(Map<String, dynamic> j) => UserSettings(
        darkMode: j['dark_mode'] as bool,
        studyReminders: j['study_reminders'] as bool,
        aiSuggestions: j['ai_suggestions'] as bool,
        weeklyReport: j['weekly_report'] as bool,
        soundEffects: j['sound_effects'] as bool,
        language: j['language'] as String,
        aiLearningStyle: j['ai_learning_style'] as String,
        responseLanguage: j['response_language'] as String,
        dailyGoalHours: (j['daily_goal_hours'] as num).toDouble(),
      );

  UserSettings copyWith({
    bool? darkMode,
    bool? studyReminders,
    bool? aiSuggestions,
    bool? weeklyReport,
    bool? soundEffects,
    String? language,
    String? aiLearningStyle,
    String? responseLanguage,
    double? dailyGoalHours,
  }) =>
      UserSettings(
        darkMode: darkMode ?? this.darkMode,
        studyReminders: studyReminders ?? this.studyReminders,
        aiSuggestions: aiSuggestions ?? this.aiSuggestions,
        weeklyReport: weeklyReport ?? this.weeklyReport,
        soundEffects: soundEffects ?? this.soundEffects,
        language: language ?? this.language,
        aiLearningStyle: aiLearningStyle ?? this.aiLearningStyle,
        responseLanguage: responseLanguage ?? this.responseLanguage,
        dailyGoalHours: dailyGoalHours ?? this.dailyGoalHours,
      );
}

// ─────────────────────────────────────────────
//  API Response wrapper
// ─────────────────────────────────────────────

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
