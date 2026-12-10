import 'package:ai_meeting_app/core/network/api_client.dart';
import 'package:ai_meeting_app/models/meeting_model.dart';

class MeetingsRepository {
  final _dio = ApiClient.instance.dio;

  Future<List<MeetingModel>> listMeetings({
    String? search,
    String filter = 'all',
    String sort = 'date',
  }) async {
    try {
      final response = await _dio.get(
        '/api/meetings',
        queryParameters: {
          if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
          'filter': filter,
          'sort': sort,
        },
      );
      final list = response.data['data'] as List<dynamic>? ?? const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(MeetingModel.fromJson)
          .toList();
    } catch (e) {
      throw ApiClient.mapDioError(e);
    }
  }

  Future<DashboardStatsModel> getStats() async {
    try {
      final response = await _dio.get('/api/meetings/stats');
      final data = response.data['data'] as Map<String, dynamic>? ?? const {};
      return DashboardStatsModel.fromJson(data);
    } catch (e) {
      throw ApiClient.mapDioError(e);
    }
  }

  Future<MeetingModel> getMeeting(int id) async {
    try {
      final response = await _dio.get('/api/meetings/$id');
      return MeetingModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw ApiClient.mapDioError(e);
    }
  }

  Future<MeetingModel> createMeeting({
    required String title,
    required String meetingDate,
    String? duration,
    required List<String> participants,
    required String rawNotes,
  }) async {
    try {
      final response = await _dio.post(
        '/api/meetings',
        data: {
          'title': title,
          'meetingDate': meetingDate,
          if (duration != null && duration.trim().isNotEmpty)
            'duration': duration.trim(),
          'participants': participants,
          'rawNotes': rawNotes,
        },
      );
      return MeetingModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw ApiClient.mapDioError(e);
    }
  }

  Future<MeetingModel> updateMeeting(
    int id, {
    String? title,
    String? meetingDate,
    String? duration,
    List<String>? participants,
    String? rawNotes,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/meetings/$id',
        data: {
          if (title != null) 'title': title,
          if (meetingDate != null) 'meetingDate': meetingDate,
          if (duration != null) 'duration': duration,
          if (participants != null) 'participants': participants,
          if (rawNotes != null) 'rawNotes': rawNotes,
        },
      );
      return MeetingModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw ApiClient.mapDioError(e);
    }
  }

  Future<void> deleteMeeting(int id) async {
    try {
      await _dio.delete('/api/meetings/$id');
    } catch (e) {
      throw ApiClient.mapDioError(e);
    }
  }

  Future<MeetingModel> generateAiSummary(int meetingId) async {
    try {
      final response = await _dio.post('/api/meetings/$meetingId/generate-ai');
      return MeetingModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw ApiClient.mapDioError(e);
    }
  }

  Future<ActionItemModel> toggleTask({
    required int meetingId,
    required int taskId,
    required bool isDone,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/meetings/$meetingId/tasks/$taskId',
        data: {'isDone': isDone},
      );
      return ActionItemModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw ApiClient.mapDioError(e);
    }
  }
}
