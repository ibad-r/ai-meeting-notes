import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ai_meeting_app/models/settings_model.dart';
import 'package:ai_meeting_app/repositories/profile_settings_repository.dart';

class SettingsState {
  final bool isLoading;
  final UserProfileModel? profile;
  final UserSettingsModel settings;
  final String? error;

  const SettingsState({
    this.isLoading = false,
    this.profile,
    this.settings = const UserSettingsModel(),
    this.error,
  });

  SettingsState copyWith({
    bool? isLoading,
    UserProfileModel? profile,
    UserSettingsModel? settings,
    String? error,
    bool clearError = false,
  }) {
    return SettingsState(
      isLoading: isLoading ?? this.isLoading,
      profile: profile ?? this.profile,
      settings: settings ?? this.settings,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class SettingsCubit extends Cubit<SettingsState> {
  final ProfileSettingsRepository _repo;

  SettingsCubit({ProfileSettingsRepository? repository})
      : _repo = repository ?? ProfileSettingsRepository(),
        super(const SettingsState());

  Future<void> loadProfileAndSettings() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final results = await Future.wait([
        _repo.getProfile(),
        _repo.getSettings(),
      ]);
      emit(
        state.copyWith(
          isLoading: false,
          profile: results[0] as UserProfileModel,
          settings: results[1] as UserSettingsModel,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> updateSettings({
    String? theme,
    String? language,
    String? aiModel,
    String? summaryStyle,
    String? outputFormat,
    bool? notificationsEnabled,
  }) async {
    final optimistic = state.settings.copyWith(
      theme: theme,
      language: language,
      aiModel: aiModel,
      summaryStyle: summaryStyle,
      outputFormat: outputFormat,
      notificationsEnabled: notificationsEnabled,
    );
    emit(state.copyWith(settings: optimistic));

    try {
      final saved = await _repo.updateSettings(
        theme: theme,
        language: language,
        aiModel: aiModel,
        summaryStyle: summaryStyle,
        outputFormat: outputFormat,
        notificationsEnabled: notificationsEnabled,
      );
      emit(state.copyWith(settings: saved));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> updateProfileName(String name) async {
    await _repo.updateProfile(name: name);
    await loadProfileAndSettings();
  }

  Future<void> deleteAccount() async {
    await _repo.deleteAccount();
    reset();
  }

  void reset() => emit(const SettingsState());
}
