import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme_fix.dart';
import '../../achievements/models/achievement_model.dart';
import '../../achievements/providers/achievements_provider.dart';
import 'templates/rewards_template.dart';

/// UX-020-120 — Novas Conquistas.
///
/// Tela de conquistas recém-desbloqueadas exibida após uma prática concluída.
/// Consome dados REAIS do [achievementsProvider] (`GET /achievements`) e
/// reutiliza o [RewardsTemplate] existente — nenhuma nova estrutura visual é
/// criada. O CTA "Ver todas as conquistas" navega para a tela real de
/// Conquistas ([AchievementsScreen] em `/achievements`).
///
/// States:
///   - loading  → spinner neutral (same dialeto das telas 100/110);
///   - error    → mensagem + retry (sem dados fabricados);
///   - loaded   → RewardsTemplate com conquistas desbloqueadas.
class Ux020120T2Screen extends ConsumerStatefulWidget {
  const Ux020120T2Screen({super.key});

  @override
  ConsumerState<Ux020120T2Screen> createState() => _Ux020120T2ScreenState();
}

class _Ux020120T2ScreenState extends ConsumerState<Ux020120T2Screen> {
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
          appBar: AppBar(title: const Text('Novas conquistas')),
          body: const Center(child: CircularProgressIndicator()),
        ),
      AchievementsStatus.error => _buildError(context, ref),
      AchievementsStatus.loaded => _buildContent(context, state.data),
    };
  }

  Widget _buildError(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Novas conquistas')),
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
    // Apenas conquistas já desbloqueadas são "novas conquistas" nesta tela.
    final unlocked = data.where((a) => a.isUnlocked).toList(growable: false);

    return RewardsTemplate(
      appBarTitle: 'Novas conquistas',
      heading: 'Recompensas recentes',
      subtitle: unlocked.isEmpty
          ? 'Continue praticando para desbloquear suas primeiras conquistas.'
          : null,
      rewards: unlocked
          .map(
            (a) => UxRewardItem(
              icon: _iconFor(a.icon),
              color: AppColors.primary,
              title: a.title,
              subtitle: a.description,
            ),
          )
          .toList(growable: false),
      summary: _buildSummary(unlocked.length),
      ctaLabel: 'Ver todas as conquistas',
      ctaIcon: Icons.arrow_forward,
      onCta: () => context.go('/achievements'),
    );
  }

  Widget _buildSummary(int unlockedCount) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total desbloqueado', style: AppTheme.titleMedium),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.emoji_events, color: Colors.amber),
                const SizedBox(width: 8),
                Text(
                  unlockedCount == 1
                      ? '1 conquista'
                      : '$unlockedCount conquistas',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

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