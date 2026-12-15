import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme_fix.dart';
import '../../../core/utils/learning_duration_formatter.dart';
import '../../progress/providers/progress_provider.dart';
import '../../profile/providers/profile_provider.dart';
import 'templates/congrats_stats_template.dart';
import 'templates/ux_components.dart';

/// UX-020-100 — Conclusão de Jornada.
///
/// Tela de celebração exibida ao finalizar uma jornada/prática completa.
/// Consome dados reais (nome do perfil + progresso) em vez de mock
/// "Ana", e o CTA navega para o Progresso real. Reutiliza o template
/// [CongratsStatsTemplate] e os componentes compartilhados do dialeto
/// Jornada — nenhum componente novo é criado aqui.
class Ux020100T1Screen extends ConsumerWidget {
  const Ux020100T1Screen({super.key});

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
      appBarTitle: 'Jornada concluída',
      appBarAction: IconButton(
        icon: const Icon(Icons.ios_share),
        onPressed: () {},
      ),
      title: 'Parabéns, $firstName! 🎉',
      subtitle: 'Você completou sua Jornada com excelência!',
      hero: UxHeroCircle(
        size: 150,
        background: AppColors.primaryLight,
        icon: Icons.emoji_events,
        iconSize: 80,
        iconColor: AppColors.primary,
      ),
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
        message: 'Continue praticando — a consistência constrói os resultados.',
      ),
      ctaLabel: 'Ver meu progresso',
      onCta: () => context.go('/progress'),
    );
  }
}