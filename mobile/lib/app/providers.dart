import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers/core_providers.dart';
import '../features/auth/data/auth_repository.dart';

// ===============================
// Theme
// ===============================

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

// ===============================
// Storage
// ===============================

// ===============================
// API
// ===============================

// ===============================
// Repository
// ===============================

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    apiClient: ref.read(apiClientProvider),
    tokenStorage: ref.read(tokenStorageProvider),
  );
});
