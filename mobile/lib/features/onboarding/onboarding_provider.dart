import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/app/route_guard.dart';
import 'package:mobile/features/profile/models/onboarding_profile.dart';
import 'package:mobile/features/profile/providers/profile_provider.dart';
import 'package:mobile/features/profile/repositories/profile_repository.dart';

// Não-autoDispose: o estado do onboarding precisa sobreviver aos detours
// externos (/learning-profile e /mic-test) e voltar íntegro ao OnboardingScreen.
final onboardingProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingState>((ref) {
      return OnboardingNotifier(ref.read(profileRepositoryProvider));
    });

class OnboardingNotifier extends StateNotifier<OnboardingState> {
  OnboardingNotifier(this._repository) : super(const OnboardingState());

  final ProfileRepository _repository;

  Future<void> load() async {
    if (state.isLoading || state.isLoaded) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final profile = await _repository.getOnboarding();
      final detected = await _detectContext();
      final country = _nonEmpty(profile.country) ?? detected.country;
      final timeZone = _nonEmpty(profile.timeZone) ?? detected.timeZone;
      if (_requiresDeviceContext && (country == null || timeZone == null)) {
        throw StateError('device-context-unavailable');
      }

      state = OnboardingState(
        isLoaded: true,
        nativeLanguage: profile.nativeLanguage,
        nativeVariant: profile.nativeVariant,
        targetLanguage: profile.targetLanguage,
        targetVariant: profile.targetVariant,
        objective: _objectiveFromGoal(profile.goal),
        availability: _availabilityFromMinutes(profile.dailyMinutes),
        level: profile.proficiencyLevel,
        interests: profile.interests,
        avatar: profile.avatarUrl,
        avatarBackgroundColor: _colorFromHex(profile.avatarBackgroundColor),
        country: country,
        timeZone: timeZone,
      );
    } catch (error) {
      final message =
          error is StateError && error.message == 'device-context-unavailable'
          ? 'Não foi possível detectar país e fuso horário do dispositivo.'
          : 'Não foi possível carregar seu perfil. Tente novamente.';
      state = state.copyWith(isLoading: false, error: message);
    }
  }

  bool get _requiresDeviceContext =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<_DetectedContext> _detectContext() async {
    final country = PlatformDispatcher.instance.locale.countryCode;
    String? timeZone;
    try {
      timeZone = (await FlutterTimezone.getLocalTimezone()).identifier;
    } catch (_) {
      timeZone = null;
    }
    return _DetectedContext(
      country: _nonEmpty(country),
      timeZone: _nonEmpty(timeZone),
    );
  }

  static String? _nonEmpty(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  Future<bool> submit() async {
    if (state.isSubmitting) return false;
    if (!state.isValid) {
      state = state.copyWith(
        error: 'Informe um país e um fuso horário válidos antes de concluir.',
      );
      return false;
    }
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      await _repository.saveOnboarding(
        OnboardingSubmission(
          nativeLanguage: state.nativeLanguage!,
          nativeVariant: state.nativeVariant,
          targetLanguage: state.targetLanguage!,
          targetVariant: state.targetVariant,
          goal: _goalFromObjective(state.objective!),
          dailyMinutes: _minutesFromAvailability(state.availability!),
          proficiencyLevel: state.level!,
          interests: state.interests,
          avatarUrl: state.avatar ?? 'avatar_f1.png',
          avatarBackgroundColor: _colorToHex(
            state.avatarBackgroundColor ?? Colors.blue,
          ),
          country: state.country!.trim(),
          timeZone: state.timeZone!.trim(),
        ),
      );
      state = state.copyWith(isSubmitting: false);
      routeGuard.setOnboardingCompleted(true);
      return true;
    } catch (_) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Não foi possível salvar seu perfil. Tente novamente.',
      );
      return false;
    }
  }

  void setObjective(String value) => state = state.copyWith(objective: value);
  void setLevel(String value) => state = state.copyWith(level: value);
  void setInterests(List<String> value) =>
      state = state.copyWith(interests: value);
  void setAvailability(String value) =>
      state = state.copyWith(availability: value);
  void setNativeLanguage(String value) =>
      state = state.copyWith(nativeLanguage: value);
  void setNativeVariant(String value) =>
      state = state.copyWith(nativeVariant: value);
  void setTargetLanguage(String value) =>
      state = state.copyWith(targetLanguage: value);
  void setTargetVariant(String value) =>
      state = state.copyWith(targetVariant: value);
  void setAvatar(String value) => state = state.copyWith(avatar: value);
  void setAvatarBackgroundColor(Color value) =>
      state = state.copyWith(avatarBackgroundColor: value);
  void setCountry(String value) => state = state.copyWith(country: value);
  void setTimeZone(String value) => state = state.copyWith(timeZone: value);

  static const _goalByObjective = {
    'Conversar com confiança no dia a dia': 'conversation',
    'Viajar e me comunicar em viagens': 'travel',
    'Avançar na carreira e no trabalho': 'business',
    'Estudar em outro país': 'exam',
    'Outros objetivos': 'culture',
  };

  static String _goalFromObjective(String objective) =>
      _goalByObjective[objective] ?? objective;

  static String? _objectiveFromGoal(String? goal) {
    if (goal == null) return null;
    for (final entry in _goalByObjective.entries) {
      if (entry.value == goal) return entry.key;
    }
    return goal;
  }

  static int _minutesFromAvailability(String value) => switch (value) {
    '5 a 10 minutos' => 10,
    '10 a 20 minutos' => 20,
    '20 a 30 minutos' => 30,
    '30 a 45 minutos' => 45,
    '45 a 60 minutos' => 60,
    'Mais de 60 minutos' => 90,
    _ => 10,
  };

  static String? _availabilityFromMinutes(int? minutes) {
    if (minutes == null) return null;
    if (minutes <= 10) return '5 a 10 minutos';
    if (minutes <= 20) return '10 a 20 minutos';
    if (minutes <= 30) return '20 a 30 minutos';
    if (minutes <= 45) return '30 a 45 minutos';
    if (minutes <= 60) return '45 a 60 minutos';
    return 'Mais de 60 minutos';
  }

  static Color? _colorFromHex(String? value) {
    if (value == null) return null;
    final parsed = int.tryParse(value.replaceFirst('#', ''), radix: 16);
    return parsed == null ? null : Color(parsed);
  }

  static String _colorToHex(Color color) =>
      '#${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';
}

class _DetectedContext {
  const _DetectedContext({this.country, this.timeZone});

  final String? country;
  final String? timeZone;
}

class OnboardingState {
  const OnboardingState({
    this.objective,
    this.level,
    this.interests = const [],
    this.availability,
    this.nativeLanguage,
    this.nativeVariant,
    this.targetLanguage,
    this.targetVariant,
    this.avatar,
    this.avatarBackgroundColor,
    this.country,
    this.timeZone,
    this.isLoading = false,
    this.isLoaded = false,
    this.isSubmitting = false,
    this.error,
  });

  final String? objective;
  final String? level;
  final List<String> interests;
  final String? availability;
  final String? nativeLanguage;
  final String? nativeVariant;
  final String? targetLanguage;
  final String? targetVariant;
  final String? avatar;
  final Color? avatarBackgroundColor;
  final String? country;
  final String? timeZone;
  final bool isLoading;
  final bool isLoaded;
  final bool isSubmitting;
  final String? error;

  bool get isValid =>
      _hasValue(nativeLanguage) &&
      _hasValue(nativeVariant) &&
      _hasValue(targetLanguage) &&
      _hasValue(targetVariant) &&
      _hasValue(objective) &&
      _hasValue(level) &&
      interests.isNotEmpty &&
      _hasValue(availability) &&
      _hasValue(country) &&
      _hasValue(timeZone);

  static bool _hasValue(String? value) =>
      value != null && value.trim().isNotEmpty;

  OnboardingState copyWith({
    String? objective,
    String? level,
    List<String>? interests,
    String? availability,
    String? nativeLanguage,
    String? nativeVariant,
    String? targetLanguage,
    String? targetVariant,
    String? avatar,
    Color? avatarBackgroundColor,
    String? country,
    String? timeZone,
    bool? isLoading,
    bool? isLoaded,
    bool? isSubmitting,
    String? error,
    bool clearError = false,
  }) {
    return OnboardingState(
      objective: objective ?? this.objective,
      level: level ?? this.level,
      interests: interests ?? this.interests,
      availability: availability ?? this.availability,
      nativeLanguage: nativeLanguage ?? this.nativeLanguage,
      nativeVariant: nativeVariant ?? this.nativeVariant,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      targetVariant: targetVariant ?? this.targetVariant,
      avatar: avatar ?? this.avatar,
      avatarBackgroundColor:
          avatarBackgroundColor ?? this.avatarBackgroundColor,
      country: country ?? this.country,
      timeZone: timeZone ?? this.timeZone,
      isLoading: isLoading ?? this.isLoading,
      isLoaded: isLoaded ?? this.isLoaded,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: clearError ? null : error ?? this.error,
    );
  }
}
