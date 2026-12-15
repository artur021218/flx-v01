import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../models/language.dart';
import '../repositories/languages_repository.dart';

final languagesRepositoryProvider = Provider<LanguagesRepository>((ref) {
  return LanguagesRepository(ref.read(apiClientProvider));
});

/// Catálogo de idiomas/variantes vindo do backend (fonte de verdade).
final languagesProvider = FutureProvider<List<LanguageModel>>((ref) {
  return ref.read(languagesRepositoryProvider).getLanguages();
});
