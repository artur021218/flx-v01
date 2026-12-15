import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/learning_profile/learning_profile_labels.dart';
import 'package:mobile/features/learning_profile/learning_profile_provider.dart';
import 'package:mobile/features/onboarding/onboarding_provider.dart';
import 'package:mobile/features/profile/models/language.dart';
import 'package:mobile/features/profile/providers/languages_provider.dart';

class SummaryStep extends ConsumerStatefulWidget {
  const SummaryStep({super.key});

  @override
  ConsumerState<SummaryStep> createState() => _SummaryStepState();
}

class _SummaryStepState extends ConsumerState<SummaryStep> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(learningProfileProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onboardingState = ref.watch(onboardingProvider);
    final learningProfile = ref.watch(learningProfileProvider);
    final languages =
        ref.watch(languagesProvider).value ?? const <LanguageModel>[];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 100,
            color: Colors.green,
          ),
          const SizedBox(height: 32),
          Text(
            'Revise suas escolhas',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'Confira os dados coletados antes de concluir.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          _buildSummaryCard(
            context,
            ref,
            onboardingState,
            learningProfile,
            languages,
          ),
          const SizedBox(height: 16),
          // "Alterar escolhas": NÃO cria nova conta nem reinicia Learning State.
          // Leva à PRIMEIRA etapa do onboarding para revisar/escolhas e, ao
          // concluir, reenviar as atualizações (PATCH /profile/onboarding).
          Align(
            alignment: Alignment.center,
            child: TextButton(
              onPressed: () => context.go('/onboarding?step=language'),
              child: const Text('Alterar escolhas'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    WidgetRef ref,
    OnboardingState state,
    LearningProfileState learningProfile,
    List<LanguageModel> languages,
  ) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: state.avatarBackgroundColor ?? Colors.blue,
                  ),
                  child: Icon(
                    _avatarIcon(state.avatar),
                    size: 42,
                    color: theme.colorScheme.onPrimary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Seu resumo',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSummaryItem(
              theme,
              icon: Icons.track_changes_outlined,
              label: 'Objetivo',
              value: state.objective,
            ),
            const SizedBox(height: 16),
            _buildSummaryItem(
              theme,
              icon: Icons.language_outlined,
              label: 'Idioma Nativo',
              value: _langLabel(languages, state.nativeLanguage),
            ),
            const SizedBox(height: 16),
            _buildSummaryItem(
              theme,
              icon: Icons.language_outlined,
              label: 'Variante Nativa',
              value: _variantLabel(
                languages,
                state.nativeLanguage,
                state.nativeVariant,
              ),
            ),
            const SizedBox(height: 16),
            _buildSummaryItem(
              theme,
              icon: Icons.flag_outlined,
              label: 'Idioma Alvo',
              value: _langLabel(languages, state.targetLanguage),
            ),
            const SizedBox(height: 16),
            _buildSummaryItem(
              theme,
              icon: Icons.flag_outlined,
              label: 'Variante Alvo',
              value: _variantLabel(
                languages,
                state.targetLanguage,
                state.targetVariant,
              ),
            ),
            const SizedBox(height: 16),
            _buildSummaryItem(
              theme,
              icon: Icons.track_changes_outlined,
              label: 'Objetivo',
              value: state.objective,
            ),
            const SizedBox(height: 16),
            _buildSummaryItem(
              theme,
              icon: Icons.bar_chart_outlined,
              label: 'Nível',
              value: state.level,
            ),
            const SizedBox(height: 16),
            _buildSummaryItem(
              theme,
              icon: Icons.interests_outlined,
              label: 'Interesses',
              value: state.interests.join(', '),
            ),
            const SizedBox(height: 16),
            _buildSummaryItem(
              theme,
              icon: Icons.menu_book_outlined,
              label: 'Estilo de aprendizado',
              value: learningProfile.learningStyle == null
                  ? null
                  : learningStyleLabel(learningProfile.learningStyle!),
            ),
            const SizedBox(height: 16),
            _buildSummaryItem(
              theme,
              icon: Icons.record_voice_over_outlined,
              label: 'Como prefere interagir',
              value: learningProfile.interactionStyle == null
                  ? null
                  : interactionStyleLabel(learningProfile.interactionStyle!),
            ),
            const SizedBox(height: 16),
            _buildSummaryItem(
              theme,
              icon: Icons.forum_outlined,
              label: 'Formato de prática',
              value: learningProfile.communicationStyle == null
                  ? null
                  : communicationStyleLabel(
                      learningProfile.communicationStyle!,
                    ),
            ),
            const SizedBox(height: 16),
            _buildSummaryItem(
              theme,
              icon: Icons.face_outlined,
              label: 'Avatar',
              value: state.avatar ?? 'avatar_f1.png',
            ),
            const SizedBox(height: 16),
            _buildSummaryItem(
              theme,
              icon: Icons.timer_outlined,
              label: 'Tempo diário',
              value: state.availability,
            ),
            const SizedBox(height: 16),
            _buildContextField(
              context,
              ref,
              label: 'Country',
              value: state.country,
              icon: Icons.public_outlined,
              onChanged: ref.read(onboardingProvider.notifier).setCountry,
            ),
            const SizedBox(height: 16),
            _buildContextField(
              context,
              ref,
              label: 'Time zone',
              value: state.timeZone,
              icon: Icons.schedule_outlined,
              onChanged: ref.read(onboardingProvider.notifier).setTimeZone,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContextField(
    BuildContext context,
    WidgetRef ref, {
    required String label,
    required String? value,
    required IconData icon,
    required ValueChanged<String> onChanged,
  }) {
    final readOnly =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 16),
        Expanded(
          child: TextFormField(
            initialValue: value ?? '',
            readOnly: readOnly,
            onChanged: readOnly ? null : onChanged,
            decoration: InputDecoration(
              labelText: label,
              hintText: readOnly ? 'Não detectado' : 'Informe $label',
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }

  IconData _avatarIcon(String? avatar) {
    return switch (avatar) {
      'avatar_f2.png' => Icons.sentiment_satisfied,
      'avatar_m1.png' => Icons.person,
      'avatar_m2.png' => Icons.account_circle,
      _ => Icons.face,
    };
  }

  Widget _buildSummaryItem(
    ThemeData theme, {
    required IconData icon,
    required String label,
    String? value,
  }) {
    return Row(
      children: [
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(width: 16),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: '$label: ',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              children: [
                TextSpan(
                  text: value ?? 'Não definido',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _langLabel(List<LanguageModel> languages, String? value) {
    if (value == null) return 'Não definido';
    for (final language in languages) {
      if (language.matches(value)) {
        return language.nativeName.isNotEmpty
            ? language.nativeName
            : language.name;
      }
    }
    return value;
  }

  static String _variantLabel(
    List<LanguageModel> languages,
    String? languageCode,
    String? variantCode,
  ) {
    if (languageCode == null || variantCode == null) return 'Não definido';
    for (final language in languages) {
      if (language.code != languageCode) continue;
      for (final variant in language.variants) {
        if (variant.code == variantCode) {
          return variant.nativeName.isNotEmpty
              ? variant.nativeName
              : variant.name;
        }
      }
    }
    return variantCode;
  }
}
