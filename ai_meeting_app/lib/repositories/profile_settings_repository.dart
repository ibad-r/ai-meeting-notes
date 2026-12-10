import 'package:ai_meeting_app/core/network/api_client.dart';
import 'package:ai_meeting_app/models/settings_model.dart';

class ProfileSettingsRepository {
  final _dio = ApiClient.instance.dio;

  Future<UserProfileModel> getProfile() async {
    try {
      final response = await _dio.get('/api/profile');
      return UserProfileModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw ApiClient.mapDioError(e);
    }
  }

  Future<void> updateProfile({required String name}) async {
    try {
      await _dio.patch('/api/profile', data: {'name': name});
    } catch (e) {
      throw ApiClient.mapDioError(e);
    }
  }

  Future<void> deleteAccount() async {
    try {
      await _dio.delete('/api/profile');
    } catch (e) {
      throw ApiClient.mapDioError(e);
    }
  }

  Future<UserSettingsModel> getSettings() async {
    try {
      final response = await _dio.get('/api/settings');
      return UserSettingsModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw ApiClient.mapDioError(e);
    }
  }

  Future<UserSettingsModel> updateSettings({
    String? theme,
    String? language,
    String? aiModel,
    String? summaryStyle,
    String? outputFormat,
    bool? notificationsEnabled,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/settings',
        data: {
          if (theme != null) 'theme': theme,
          if (language != null) 'language': language,
          if (aiModel != null) 'aiModel': aiModel,
          if (summaryStyle != null) 'summaryStyle': summaryStyle,
          if (outputFormat != null) 'outputFormat': outputFormat,
          if (notificationsEnabled != null)
            'notificationsEnabled': notificationsEnabled,
        },
      );
      return UserSettingsModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw ApiClient.mapDioError(e);
    }
  }
}
