import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme_fix.dart';
import '../../achievements/models/achievement_model.dart';
import '../../achievements/providers/achievements_provider.dart';
import 'templates/rewards_template.dart';

/// UX-020-170 — Conquistas bloqueadas.
///
/// Exibe as conquistas ainda não desbloqueadas (`isUnlocked == false`) vindas
/// do backend real (`achievementsProvider`), com os dados reais de título,
/// descrição e progresso. Desbloqueadas são destacadas como badges quando
/// presentes. CTA navega para a tela `/achievements` (fluxo real de todas as
/// conquistas). Reutiliza o [RewardsTemplate] — nenhuma carroceria nova.
class Ux020170T1Screen extends ConsumerStatefulWidget {
  const Ux020170T1Screen({super.key});

  @override
  ConsumerState<Ux020170T1Screen> createState() => _Ux020170T1ScreenState();
}

class _Ux020170T1ScreenState extends ConsumerState<Ux020170T1Screen> {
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
          appBar: AppBar(title: const Text('Conquistas bloqueadas')),
          body: const Center(child: CircularProgressIndicator()),
        ),
      AchievementsStatus.error => _buildError(state.error),
      AchievementsStatus.loaded => _buildContent(state.data),
    };
  }

  Widget _buildError(String? error) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Conquistas bloqueadas')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 64),
              const SizedBox(height: 16),
              const Text('Não foi possível carregar as conquistas.'),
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

  Widget _buildContent(List<AchievementModel> achievements) {
    // Apenas conquistas realmente existentes e ainda não desbloqueadas.
    final locked = achievements
        .where((a) => !a.isUnlocked)
        .toList(growable: false);

    return RewardsTemplate(
      appBarTitle: 'Conquistas bloqueadas',
      heading: 'Próximos desafios',
      subtitle: locked.isEmpty
          ? 'Você desbloqueou todas as conquistas disponíveis! 👏'
          : 'Continue praticando para desbloquear estas conquistas.',
      rewards: locked.map(_rewardFrom).toList(growable: false),
      ctaLabel: 'Ver todas as conquistas',
      ctaIcon: Icons.emoji_events,
      onCta: () => context.go('/achievements'),
    );
  }

  /// Mapeia uma conquista real (bloqueada) para exibição no [RewardsTemplate].
  UxRewardItem _rewardFrom(AchievementModel a) {
    return UxRewardItem(
      icon: _iconFor(a.icon),
      color: a.isUnlocked ? AppColors.primary : Colors.grey,
      title: a.title,
      subtitle: a.description,
    );
  }

  /// Mesmo mapeamento usado na tela `/achievements` — reutilização de padrão.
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
