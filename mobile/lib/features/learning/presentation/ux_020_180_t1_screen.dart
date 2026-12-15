import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme_fix.dart';
import '../../achievements/models/achievement_model.dart';
import '../../achievements/providers/achievements_provider.dart';
import '../../profile/providers/profile_provider.dart';
import '../../progress/providers/progress_provider.dart';
import 'templates/congrats_stats_template.dart';
import 'templates/ux_components.dart';

/// UX-020-180 — Conquista Finalizada.
///
/// Celebração exibida ao finalizar uma conquista. Consome dados REAIS:
///   - conquista desbloqueada real do [achievementsProvider]
///     (`GET /achievements`, `isUnlocked == true` — determinística: a mais
///     recente);
///   - nome do perfil ([profileNotifierProvider]);
///   - nível / sequência / XP reais do [progressProvider].
/// Reutiliza o [CongratsStatsTemplate] (mesma carroceria 100/110/140).
/// Sem dados fabricados: se não houver conquista desbloqueada, estado vazio.
///
/// States: loading → spinner; error → mensagem + retry; loaded → celebração;
/// empty (sem conquista desbloqueada) → estado vazio coerente.
class Ux020180T1Screen extends ConsumerStatefulWidget {
  const Ux020180T1Screen({super.key});

  @override
  ConsumerState<Ux020180T1Screen> createState() => _Ux020180T1ScreenState();
}

class _Ux020180T1ScreenState extends ConsumerState<Ux020180T1Screen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(achievementsProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(achievementsProvider);

    return switch (state.status) {
      AchievementsStatus.loading => Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(title: const Text('Conquista finalizada')),
          body: const Center(child: CircularProgressIndicator()),
        ),
      AchievementsStatus.error => _buildError(context),
      AchievementsStatus.loaded => _buildContent(context, state.data),
    };
  }

  Widget _buildError(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Conquista finalizada')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 64),
              const SizedBox(height: 16),
              const Text('Não foi possível carregar suas conquistas.'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () =>
                    ref.read(achievementsProvider.notifier).load(),
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      ),
    );
  }
Widget _buildContent(BuildContext context, List<AchievementModel> data) {
    // Conquistas realmente desbloqueadas; escolha determinística = a primeira
    // (mais recente retornada pelo backend). Nada é fabricado.
    final unlocked = data.where((a) => a.isUnlocked).toList(growable: false);
    final achievement = unlocked.isNotEmpty ? unlocked.first : null;

    if (achievement == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(title: const Text('Conquista finalizada')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.emoji_events_outlined,
                  size: 72,
                  color: Colors.grey,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Você ainda não desbloqueou conquistas.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.go('/achievements'),
                  child: const Text('Ver conquistas'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final profileAsync = ref.watch(profileNotifierProvider);
    final progressState = ref.watch(progressProvider);
    final firstName = profileAsync.data?.firstName ?? 'estudante';

    return CongratsStatsTemplate(
      bodyPadding: const EdgeInsets.all(16),
      appBarTitle: 'Conquista finalizada',
      title: 'Parabéns, $firstName! 🥳',
      subtitle: 'Nova conquista desbloqueada: ${achievement.title}',
      hero: UxHeroCircle(
        size: 120,
        background: AppColors.primaryLight,
        icon: _iconFor(achievement.icon),
        iconSize: 64,
        iconColor: Colors.amber,
      ),
      stats: [
        UxStatTileData(
          label: 'Sequência',
          value: '${progressState.streak} 🔥',
          icon: Icons.local_fire_department,
          iconColor: Colors.indigo,
        ),
        UxStatTileData(
          label: 'Nível atual',
          value: progressState.level,
          icon: Icons.star,
          iconColor: Colors.indigo,
        ),
        UxStatTileData(
          label: 'XP total',
          value: '${progressState.xp} XP',
          icon: Icons.timer,
          iconColor: Colors.indigo,
        ),
      ],
      motivationalCard: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      achievement.description,
                      style: AppTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Continue praticando para desbloquear novas conquistas!',
                      style: AppTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.diamond, size: 50, color: Colors.blue),
            ],
          ),
        ),
      ),
      ctaLabel: 'Ver meu progresso',
      ctaIcon: Icons.arrow_forward,
      onCta: () => context.go('/progress'),
    );
  }

  /// Mapeamento real de ícones (mesmo da tela /achievements).
  IconData _iconFor(String? icon) {
    switch (icon) {
      case 'star':
        return Icons.star;
      case 'whatshot':
        return Icons.whatshot;
      case 'local_fire_department':
        return Icons.local_fire_department;
      case 'bolt':
        return Icons.bolt;
      case 'rocket':
        return Icons.rocket;
      case 'emoji_events':
        return Icons.emoji_events;
      default:
        return Icons.stars;
    }
  }
}