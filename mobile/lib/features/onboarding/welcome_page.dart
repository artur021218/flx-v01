import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mobile/features/profile/models/profile.dart';
import 'package:mobile/features/profile/providers/profile_provider.dart';

/// Tela Welcome contextual à entrada post-login / pós-registro.
///
/// Decide a partir do estado real persistido (fonte de verdade = backend,
/// `GET /profile/me` → `onboardingCompleted`), nunca por heurísticas como
/// "tem nome ⇒ usuário existente":
///
///   - Onboarding NÃO completo (conta nova / interrompido): CTA "Começar" →
///     retoma o onboarding no passo correto. NUNCA mostra "Pular onboarding".
///
///   - Onboarding COMPLETO (conta existente): CTA "Vamos aprender más!" →
///     "Revise suas escolhas" (summary), SEM reiniciar o onboarding.
class WelcomePage extends ConsumerStatefulWidget {
  const WelcomePage({super.key});

  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(profileNotifierProvider.notifier).load();
    });
  }

  /// Deriva o passo de retomada a partir dos campos já persistidos.
  ///
  /// Regra: avança à primeira etapa obrigatoria ainda vazia. Si todas já estão
  /// preenchidas (onboarding interrompido após guardar parte dos dados), leva
  /// à revisão (`summary`) em vez de reiniciar desde o início.
  String _resumeStep(ProfileModel profile) {
    if (profile.nativeLanguage == null ||
        profile.nativeLanguage!.trim().isEmpty ||
        profile.targetLanguage == null ||
        profile.targetLanguage!.trim().isEmpty) {
      return 'language';
    }
    if (profile.goal == null || profile.goal!.trim().isEmpty) {
      return 'objective';
    }
    if (profile.proficiencyLevel == null ||
        profile.proficiencyLevel!.trim().isEmpty) {
      return 'level';
    }
    if (profile.interests.isEmpty) return 'interests';
    if (profile.dailyMinutes == null) return 'availability';
    return 'summary';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profileState = ref.watch(profileNotifierProvider);
    final profile = profileState.data;
    final completed = profile?.onboardingCompleted == true;
    final showLoad =
        profileState.isLoading || (profile == null && !profileState.hasError);

    if (showLoad) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final resumeStep = profile != null ? _resumeStep(profile) : 'native';

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Placeholder for the logo
              const Icon(Icons.flutter_dash, size: 150),
              const SizedBox(height: 48),
              Text(
                'Bem-vindo ao FlyLang! 👋',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  completed
                      ? 'Podemos revisar o que você nos contou antes de seguir.'
                      : 'Vamos personalizar sua experiência para você aprender mais rápido e com más foco.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (profileState.hasError && profile == null) ...[
                const SizedBox(height: 8),
                Text(
                  profileState.error?.toString() ??
                      'Não foi possível determinar seu estado.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    ref.read(profileNotifierProvider.notifier).load();
                  },
                  child: const Text('Tentar novamente'),
                ),
              ],
              const SizedBox(height: 48),
              FilledButton(
                onPressed: () {
                  if (completed) {
                    // Conta existente → "Revise suas escolhas" (summary).
                    context.go('/onboarding?step=summary');
                  } else {
                    // Conta nova / onboarding incompleto → retoma o passo
                    // corrrespondente no onboarding (nunca duplica o fluxo).
                    context.go('/onboarding?step=$resumeStep');
                  }
                },
                child: Text(completed ? 'Vamos aprender mais!' : 'Começar'),
              ),
              // Regla definitiva: NUNCA existir a opção "Pular onboarding" na
              // entrada. Uma conta nova não pode contornar o onboarding.
            ],
          ),
        ),
      ),
    );
  }
}
