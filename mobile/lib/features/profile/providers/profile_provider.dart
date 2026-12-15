import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../models/profile.dart';
import '../repositories/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.read(apiClientProvider));
});

/// Legacy read provider kept for existing Home consumers.
final profileProvider = FutureProvider<ProfileModel>((ref) async {
  return ref.read(profileRepositoryProvider).getProfile();
});

final profileNotifierProvider =
    StateNotifierProvider<ProfileNotifier, ProfileState>(
      (ref) => ProfileNotifier(ref.read(profileRepositoryProvider)),
    );

enum ProfileStatus { idle, loading, loaded, updating, error }

class ProfileState {
  const ProfileState({this.status = ProfileStatus.idle, this.data, this.error});

  final ProfileModel? data;
  final ProfileStatus status;
  final Object? error;

  bool get isLoading => status == ProfileStatus.loading;
  bool get isUpdating => status == ProfileStatus.updating;
  bool get hasError => status == ProfileStatus.error;

  ProfileState copyWith({
    ProfileStatus? status,
    ProfileModel? data,
    Object? error,
    bool clearError = false,
  }) {
    return ProfileState(
      status: status ?? this.status,
      data: data ?? this.data,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  ProfileNotifier(this._repository) : super(const ProfileState());

  final ProfileRepository _repository;

  Future<void> load() async {
    if (state.isLoading || state.isUpdating) return;
    state = state.copyWith(status: ProfileStatus.loading, clearError: true);
    try {
      final profile = await _repository.getProfile();
      state = ProfileState(status: ProfileStatus.loaded, data: profile);
    } catch (error) {
      state = state.copyWith(status: ProfileStatus.error, error: error);
    }
  }

  Future<bool> update(ProfileUpdate update) async {
    if (state.isUpdating) return false;
    final previous = state.data;
    state = state.copyWith(status: ProfileStatus.updating, clearError: true);
    try {
      final profile = await _repository.updateProfile(update);
      state = ProfileState(status: ProfileStatus.loaded, data: profile);
      return true;
    } catch (error) {
      state = ProfileState(
        status: ProfileStatus.error,
        data: previous,
        error: error,
      );
      return false;
    }
  }
}
