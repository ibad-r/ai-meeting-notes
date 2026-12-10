import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ai_meeting_app/core/network/api_client.dart';
import 'package:ai_meeting_app/models/meeting_model.dart';
import 'package:ai_meeting_app/repositories/meetings_repository.dart';

class MeetingsState {
  final bool isLoading;
  final List<MeetingModel> meetings;
  final DashboardStatsModel stats;
  final String searchQuery;
  final String filter; // all | ai | pending
  final String sort; // date | title
  final ApiException? error;

  const MeetingsState({
    this.isLoading = false,
    this.meetings = const [],
    this.stats = const DashboardStatsModel(),
    this.searchQuery = '',
    this.filter = 'all',
    this.sort = 'date',
    this.error,
  });

  List<MeetingModel> get filteredMeetings {
    final q = searchQuery.trim().toLowerCase();
    final list = meetings.where((m) {
      final matchesSearch = q.isEmpty ||
          m.title.toLowerCase().contains(q) ||
          (m.aiSummary ?? '').toLowerCase().contains(q) ||
          m.rawNotes.toLowerCase().contains(q);
      final matchesFilter = filter == 'all' ||
          (filter == 'ai' && m.hasAi) ||
          (filter == 'pending' && m.pendingTasksCount > 0);
      return matchesSearch && matchesFilter;
    }).toList();

    if (sort == 'title') {
      list.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    }
    return list;
  }

  MeetingsState copyWith({
    bool? isLoading,
    List<MeetingModel>? meetings,
    DashboardStatsModel? stats,
    String? searchQuery,
    String? filter,
    String? sort,
    ApiException? error,
    bool clearError = false,
  }) {
    return MeetingsState(
      isLoading: isLoading ?? this.isLoading,
      meetings: meetings ?? this.meetings,
      stats: stats ?? this.stats,
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
      sort: sort ?? this.sort,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class MeetingsCubit extends Cubit<MeetingsState> {
  final MeetingsRepository _repo;

  MeetingsCubit({MeetingsRepository? repository})
      : _repo = repository ?? MeetingsRepository(),
        super(const MeetingsState());

  Future<void> loadDashboard() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final results = await Future.wait([
        _repo.listMeetings(),
        _repo.getStats(),
      ]);
      emit(
        state.copyWith(
          isLoading: false,
          meetings: results[0] as List<MeetingModel>,
          stats: results[1] as DashboardStatsModel,
          clearError: true,
        ),
      );
    } on ApiException catch (e) {
      emit(state.copyWith(isLoading: false, error: e));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: ApiClient.mapDioError(e)));
    }
  }

  void setSearch(String query) => emit(state.copyWith(searchQuery: query));
  void setFilter(String filter) => emit(state.copyWith(filter: filter));
  void toggleSort() =>
      emit(state.copyWith(sort: state.sort == 'date' ? 'title' : 'date'));
  void clearFilters() => emit(state.copyWith(searchQuery: '', filter: 'all'));

  Future<MeetingModel> createDraft({
    required String title,
    required String meetingDate,
    String? duration,
    required List<String> participants,
    required String rawNotes,
  }) async {
    final created = await _repo.createMeeting(
      title: title,
      meetingDate: meetingDate,
      duration: duration,
      participants: participants,
      rawNotes: rawNotes,
    );
    await loadDashboard();
    return created;
  }

  Future<MeetingModel> generateAi(int meetingId) async {
    final updated = await _repo.generateAiSummary(meetingId);
    final nextList = [
      updated,
      ...state.meetings.where((m) => m.id != updated.id),
    ];
    emit(state.copyWith(meetings: nextList));
    _refreshStatsSilently();
    return updated;
  }

  Future<MeetingModel> updateMeeting(
    int id, {
    String? title,
    String? meetingDate,
    String? duration,
    List<String>? participants,
    String? rawNotes,
  }) async {
    final updated = await _repo.updateMeeting(
      id,
      title: title,
      meetingDate: meetingDate,
      duration: duration,
      participants: participants,
      rawNotes: rawNotes,
    );
    final nextList =
        state.meetings.map((m) => m.id == updated.id ? updated : m).toList();
    emit(state.copyWith(meetings: nextList));
    return updated;
  }

  Future<void> deleteMeeting(int id) async {
    await _repo.deleteMeeting(id);
    final nextList = state.meetings.where((m) => m.id != id).toList();
    emit(state.copyWith(meetings: nextList));
    _refreshStatsSilently();
  }

  Future<void> toggleTask(int meetingId, int taskId, bool isDone) async {
    // Optimistic update
    final optimistic = state.meetings.map((m) {
      if (m.id != meetingId) return m;
      return m.copyWith(
        actionItems: m.actionItems
            .map((t) => t.id == taskId ? t.copyWith(isDone: isDone) : t)
            .toList(),
      );
    }).toList();
    emit(state.copyWith(meetings: optimistic));

    try {
      await _repo.toggleTask(meetingId: meetingId, taskId: taskId, isDone: isDone);
      _refreshStatsSilently();
    } catch (_) {
      await loadDashboard();
    }
  }

  Future<void> _refreshStatsSilently() async {
    try {
      final stats = await _repo.getStats();
      emit(state.copyWith(stats: stats));
    } catch (_) {}
  }

  void reset() => emit(const MeetingsState());
}
