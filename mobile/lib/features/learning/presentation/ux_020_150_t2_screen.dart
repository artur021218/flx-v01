import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme_fix.dart';
import '../../progress/providers/progress_provider.dart';
import 'templates/next_level_template.dart';

/// UX-020-150 — Próximos Desafios (Seu desempenho).
///
/// Tela de desempenho exibida após concluir uma etapa, resumindo o progresso
/// atual e convidando aos próximos desafios. Consome dados REAIS do
/// [progressProvider] (`GET /progress`) e reutiliza o [NextLevelTemplate]
/// (mesma carroceria da UX-020-130) — nenhuma estrutura nova é criada.
/// Sem dados fabricados (nenhum percentual é inventado quando o backend não
/// o envia).
///
/// States:
///   - loading → spinner; error → mensagem + retry;
///   - loaded  → NextLevelTemplate com nível/sequência/XP reais +
///               competências reais do progresso.
class Ux020150T2Screen extends ConsumerStatefulWidget {
  const Ux020150T2Screen({super.key});

  @override
  ConsumerState<Ux020150T2Screen> createState() => _Ux020150T2ScreenState();
}

class _Ux020150T2ScreenState extends ConsumerState<Ux020150T2Screen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(progressProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(progressProvider);

    return switch (state.status) {
      ProgressStatus.loading => Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(title: const Text('Seu desempenho')),
          body: const Center(child: CircularProgressIndicator()),
        ),
      ProgressStatus.error => _buildError(context),
      ProgressStatus.loaded => _buildContent(context, state),
    };
  }

  Widget _buildError(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Seu desempenho')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text('Não foi possível carregar seu desempenho.'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => ref.read(progressProvider.notifier).load(),
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, ProgressState state) {
    // Nível atual vai ao centro do círculo (dado real — nada de "82%" mock).
    // As competências reais preenchem as skill bars. O círculo usa a média
    // das competências REAIS (derivada do que o backend já envia) — quando
    // não há competências, permanece vazio (0) sem animação infinita.
    final competencies = state.competencies;
    final double overall = competencies.isEmpty
        ? 0
        : (competencies
                    .map((c) => (c['score'] as num?)?.toDouble() ?? 0)
                    .fold(0.0, (a, b) => a + b) /
                competencies.length)
            .clamp(0, 100) /
            100;

    return NextLevelTemplate(
      bodyPadding: const EdgeInsets.all(16),
      appBarTitle: 'Seu desempenho',
      title: 'Continue assim!',
      subtitle:
          '${state.level} • ${state.streak} dia(s) de sequência • '
          '${state.xp} XP',
      hero: SizedBox(
        height: 160,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: overall,
              strokeWidth: 10,
              color: AppColors.primary,
              backgroundColor: AppColors.primaryLight,
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.emoji_events, size: 36, color: Colors.amber),
                const SizedBox(height: 4),
                Text(
                  state.level,
                  style: AppTheme.headlineSmall,
                ),
                Text('Nível atual', style: AppTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
      contentCard: _buildSkillsCard(context, competencies),
      primaryCtaLabel: 'Ver relatório completo',
      primaryCtaIcon: Icons.arrow_forward,
      onPrimaryCta: () => context.go('/progress'),
      secondaryCtaLabel: 'Próximos desafios',
      onSecondaryCta: () => context.go('/journey-choose'),
    );
  }

  Widget _buildSkillsCard(
    BuildContext context,
    List<Map<String, dynamic>> competencies,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Desempenho por habilidade', style: AppTheme.titleMedium),
            const SizedBox(height: 16),
            if (competencies.isEmpty)
              Text(
                'Continue praticando para ver seu desempenho por habilidade.',
                style: AppTheme.bodyMedium,
              )
            else
              ...competencies.take(5).map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                (c['name'] as String?) ??
                                    (c['id'] as String? ?? ''),
                                style: AppTheme.bodyMedium,
                              ),
                              Text(
                                '${(c['score'] as num?)?.toInt() ?? 0}%',
                                style: TextStyle(
                                  color: ((c['score'] as num?) ?? 0) >= 60
                                      ? AppColors.success
                                      : Colors.orange,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value:
                                ((c['score'] as num?)?.toDouble() ?? 0) / 100,
                          ),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
