import 'package:flutter/material.dart';

class UserSettingsModel {
  final String theme;
  final String language;
  final String aiModel;
  final String summaryStyle;
  final String outputFormat;
  final bool notificationsEnabled;

  const UserSettingsModel({
    this.theme = 'light',
    this.language = 'English',
    this.aiModel = 'gemini-3.5-flash-lite',
    this.summaryStyle = 'concise',
    this.outputFormat = 'structured',
    this.notificationsEnabled = true,
  });

  ThemeMode get themeMode {
    switch (theme) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      default:
        return ThemeMode.system;
    }
  }

  factory UserSettingsModel.fromJson(Map<String, dynamic> json) {
    return UserSettingsModel(
      theme: (json['theme'] as String?) ?? 'system',
      language: (json['language'] as String?) ?? 'English',
      aiModel: (json['aiModel'] as String?) ?? 'gemini-3.5-flash-lite',
      summaryStyle: (json['summaryStyle'] as String?) ?? 'concise',
      outputFormat: (json['outputFormat'] as String?) ?? 'structured',
      notificationsEnabled: (json['notificationsEnabled'] as bool?) ?? true,
    );
  }

  UserSettingsModel copyWith({
    String? theme,
    String? language,
    String? aiModel,
    String? summaryStyle,
    String? outputFormat,
    bool? notificationsEnabled,
  }) {
    return UserSettingsModel(
      theme: theme ?? this.theme,
      language: language ?? this.language,
      aiModel: aiModel ?? this.aiModel,
      summaryStyle: summaryStyle ?? this.summaryStyle,
      outputFormat: outputFormat ?? this.outputFormat,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}

class UserProfileStats {
  final int totalMeetings;
  final int aiSummaries;
  final int tasksDone;

  const UserProfileStats({
    this.totalMeetings = 0,
    this.aiSummaries = 0,
    this.tasksDone = 0,
  });

  factory UserProfileStats.fromJson(Map<String, dynamic> json) {
    return UserProfileStats(
      totalMeetings: (json['totalMeetings'] as num? ?? 0).toInt(),
      aiSummaries: (json['aiSummaries'] as num? ?? 0).toInt(),
      tasksDone: (json['tasksDone'] as num? ?? 0).toInt(),
    );
  }
}

class UserProfileModel {
  final int id;
  final String email;
  final String name;
  final String? photoUrl;
  final String plan;
  final bool isVerified;
  final UserProfileStats stats;

  const UserProfileModel({
    required this.id,
    required this.email,
    required this.name,
    this.photoUrl,
    this.plan = 'free',
    this.isVerified = true,
    this.stats = const UserProfileStats(),
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final user = (json['user'] as Map<String, dynamic>?) ?? json;
    final stats = json['stats'] is Map<String, dynamic>
        ? UserProfileStats.fromJson(json['stats'] as Map<String, dynamic>)
        : const UserProfileStats();

    return UserProfileModel(
      id: (user['id'] as num? ?? 0).toInt(),
      email: (user['email'] as String?) ?? '',
      name: (user['name'] as String?) ?? 'User',
      photoUrl: user['photoUrl'] as String?,
      plan: (user['plan'] as String?) ?? 'free',
      isVerified: (user['isVerified'] as bool?) ?? true,
      stats: stats,
    );
  }
}
