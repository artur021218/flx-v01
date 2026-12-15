import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme_fix.dart';
import '../../progress/providers/progress_provider.dart';
import 'templates/next_level_template.dart';
import 'templates/ux_components.dart';

/// UX-020-130 — Um Grande Passo (resumo geral de desempenho).
///
/// Tela de celebração exibida ao abrir/avançar o resumo geral após concluir
/// uma jornada. Consome dados REAIS do [progressProvider] (`GET /progress`) e
/// reutiliza o [NextLevelTemplate] — nenhuma carroceria nova é criada.
/// As competências são renderizadas com o mesmo padrão de skill bars das
/// telas de Progresso/Competências existentes. Sem dados fabricados.
///
/// States:
///   - loading → spinner (mesmo dialeto das telas 100/110);
///   - error   → mensagem + retry;
///   - loaded  → NextLevelTemplate com nível/sequência reais e as
///               competências retornadas pelo backend (id/score).
class Ux020130T2Screen extends ConsumerStatefulWidget {
  const Ux020130T2Screen({super.key});

  @override
  ConsumerState<Ux020130T2Screen> createState() => _Ux020130T2ScreenState();
}

class _Ux020130T2ScreenState extends ConsumerState<Ux020130T2Screen> {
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
          appBar: AppBar(title: const Text('Seu resumo geral')),
          body: const Center(child: CircularProgressIndicator()),
        ),
      ProgressStatus.error => _buildError(context),
      ProgressStatus.loaded => _buildContent(context, state),
    };
  }

  Widget _buildError(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Seu resumo geral')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text('Não foi possível carregar seu resumo.'),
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
    // Competências reais: `id`/`score`. Nunca fabricamos valores quando a
    // lista vem vazia — a tela apenas não renderiza o bloco de habilidades.
    final competencies = state.competencies;

    return NextLevelTemplate(
      appBarTitle: 'Seu resumo geral',
      title: 'Um grande passo!',
      subtitle:
          'Você está no nível ${state.level} com ${state.streak} dia(s) de '
          'sequência. Continue assim!',
      hero: UxHeroCircle(
        size: 132,
        background: AppColors.primaryLight,
        icon: Icons.emoji_events,
        iconSize: 64,
        iconColor: AppColors.primary,
      ),
      contentCard: _buildSkillsCard(context, competencies),
      primaryCtaLabel: 'Ver detalhes',
      primaryCtaIcon: Icons.arrow_forward,
      onPrimaryCta: () => context.go('/progress'),
      secondaryCtaLabel: 'Voltar ao início',
      onSecondaryCta: () => context.go('/home'),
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
                                (c['name'] as String?) ?? (c['id'] as String? ?? ''),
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
