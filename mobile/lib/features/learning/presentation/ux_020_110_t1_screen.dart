import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme_fix.dart';
import '../../../core/utils/learning_duration_formatter.dart';
import '../../progress/providers/progress_provider.dart';
import '../../profile/providers/profile_provider.dart';
import 'templates/congrats_stats_template.dart';
import 'templates/ux_components.dart';

/// UX-020-110 — Continue evoluindo.
///
/// Tela de continuidade exibida ao avançar na progressão. Consome dados reais
/// (nome do perfil + progresso) em vez de mock "Ana", e o CTA navega para o
/// Progresso real. Reutiliza o mesmo template/carroceria da UX-020-100
/// ([CongratsStatsTemplate]) — nenhuma estrutura nova é criada.
class Ux020110T1Screen extends ConsumerWidget {
  const Ux020110T1Screen({super.key});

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
      appBarTitle: 'Continue evoluindo',
      appBarAction: IconButton(
        icon: const Icon(Icons.ios_share),
        onPressed: () {},
      ),
      title: 'Excelente, $firstName! 🎉',
      subtitle: 'A consistência é o que te leva mais longe!',
      hero: SizedBox(
        height: 180,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const CircularProgressIndicator(value: 0.7, strokeWidth: 8),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.rocket, size: 40),
                Text(
                  '$streak dias\nde sequência',
                  textAlign: TextAlign.center,
                  style: AppTheme.titleLarge,
                ),
              ],
            ),
          ],
        ),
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
        message:
            'Você está no caminho certo!\n\nMantenha o ritmo e veja sua fluência decolar.',
      ),
      ctaLabel: 'Ver minha evolução',
      onCta: () => context.go('/progress'),
    );
  }
}