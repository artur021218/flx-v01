import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme_fix.dart';
import '../../../core/utils/learning_duration_formatter.dart';
import '../../progress/providers/progress_provider.dart';
import '../../profile/providers/profile_provider.dart';
import 'templates/congrats_stats_template.dart';
import 'templates/ux_components.dart';

/// UX-020-140 — Próxima Etapa.
///
/// Tela de transição exibida ao completar uma etapa, celebrando o progresso
/// e convidando a seguir. Consome dados REAIS (nome do perfil + progresso)
/// em vez de mock "Ana", e o CTA navega para o Progresso real. Reutiliza o
/// mesmo template/carroceria das UX-020-100/110 ([CongratsStatsTemplate]) —
/// nenhuma estrutura nova é criada.
class Ux020140T1Screen extends ConsumerWidget {
  const Ux020140T1Screen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileNotifierProvider);
    final progressState = ref.watch(progressProvider);

    final firstName = profileAsync.data?.firstName ?? 'estudante';
    final xp = progressState.xp;
    final streak = progressState.streak;
    final level = progressState.level;
    final exerciseSeconds = progressState.exerciseSecondsToday;

    return CongratsStatsTemplate(
      bodyPadding: const EdgeInsets.all(16),
      appBarTitle: 'Próximo passo',
      title: 'Excelente, $firstName!',
      subtitle: 'Você completou mais uma etapa com muita consistência!',
      hero: const Icon(Icons.signpost, size: 100, color: AppColors.primary),
      stats: [
        UxStatTileData(label: 'Sequência', value: '$streak 🔥'),
        UxStatTileData(
          label: 'Tempo de hoje',
          value: formatLearningDuration(exerciseSeconds),
        ),
        UxStatTileData(label: 'XP total', value: '$xp XP'),
      ],
      motivationalCard: UxAiCard(
        title: level,
        message:
            'Você está no caminho certo! Cada passo te aproxima da fluência que você sonha. Continue assim!',
      ),
      ctaLabel: 'Ver meu progresso geral',
      ctaIcon: Icons.arrow_forward,
      onCta: () => context.go('/progress'),
    );
  }
}