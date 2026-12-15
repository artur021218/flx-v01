import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../models/onboarding_profile.dart';
import '../models/profile.dart';

class ProfileRepository {
  ProfileRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<ProfileModel> getProfile() async {
    final Response response = await _apiClient.get('/profile/me');
    return ProfileModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<ProfileModel> getMe() => getProfile();

  Future<ProfileModel> updateProfile(ProfileUpdate update) async {
    final Response response = await _apiClient.put(
      '/profile/me',
      data: update.toJson(),
    );
    return ProfileModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<OnboardingProfile> getOnboarding() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '/profile/onboarding',
    );
    return OnboardingProfile.fromJson(response.data!);
  }

  Future<void> saveOnboarding(OnboardingSubmission submission) async {
    await _apiClient.patch<Map<String, dynamic>>(
      '/profile/onboarding',
      data: submission.toJson(),
    );
  }
}
