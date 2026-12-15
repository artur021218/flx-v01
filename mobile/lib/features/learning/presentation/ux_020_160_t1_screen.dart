import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../activity_selection/providers/activity_selection_provider.dart';
import 'templates/selection_template.dart';
import 'templates/ux_components.dart';

/// UX-020-160 — Escolha • Pratique • Conquiste.
///
/// Tela de escolha de atividade (catálogo + recomendação). Consome dados
/// REAIS do [activitySelectionProvider] (`GET /activities` +
/// `GET /recommendation/current`) e reutiliza o [SelectionTemplate] — a
/// mesma carroceria das UX-020-140_t3/150_t3. Tocar numa atividade inicia a
/// prática reutilizando o fluxo real (`startActivity` → POST /activity-session
/// → Runtime), e o CTA "Ver todas as atividades" leva à tela completa
/// `/activity-selection`. Sem dados fabricados.
class Ux020160T1Screen extends ConsumerStatefulWidget {
  const Ux020160T1Screen({super.key});

  @override
  ConsumerState<Ux020160T1Screen> createState() => _Ux020160T1ScreenState();
}

class _Ux020160T1ScreenState extends ConsumerState<Ux020160T1Screen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(activitySelectionProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(activitySelectionProvider);

    ref.listen<ActivitySelectionState>(activitySelectionProvider, (_, state) {
      if (state.status == ActivitySelectionStatus.sessionReady &&
          state.sessionId != null) {
        context.go('/runtime/${state.sessionId}');
      }
    });

    return switch (state.status) {
      ActivitySelectionStatus.error => _buildError(context),
      ActivitySelectionStatus.idle ||
      ActivitySelectionStatus.loadingRecommended ||
      ActivitySelectionStatus.loadingCatalog ||
      ActivitySelectionStatus.creatingSession ||
      ActivitySelectionStatus.sessionReady ||
      ActivitySelectionStatus.loaded =>
        _buildContent(context, state),
    };
  }

  Widget _buildError(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Escolher atividade')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text('Não foi possível carregar as atividades.'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () =>
                    ref.read(activitySelectionProvider.notifier).load(),
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ActivitySelectionState state,
  ) {
    // Recomendação real (quando o backend retorna) + primeiras atividades do
    // catálogo real. Nada é inventado quando a API não envia.
    final recommended = state.recommended;
    final items = <UxSelectionItem>[
      if (recommended != null && recommended['activityId'] is String)
        UxSelectionItem(
          icon: Icons.star,
          title: recommended['title'] as String? ?? 'Atividade recomendada',
          subtitle: 'Recomendado para você',
          trailing: const Icon(Icons.chevron_right),
          onTap: () => ref
              .read(activitySelectionProvider.notifier)
              .startActivity(recommended['activityId'] as String),
        ),
      ...state.catalog.take(5).map(
            (activity) => UxSelectionItem(
              icon: Icons.play_circle_outline,
              title: activity['title'] as String? ?? '',
              subtitle:
                  '${activity['category'] ?? ''} • ${activity['difficulty'] ?? ''}',
              trailing: Text(
                '${activity['estimatedMinutes'] ?? ''} min',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              onTap: () => ref
                  .read(activitySelectionProvider.notifier)
                  .startActivity(activity['id'] as String),
            ),
          ),
    ];

    return SelectionTemplate(
      appBarTitle: 'Escolher atividade',
      heading: 'Escolha • Pratique • Conquiste',
      items: items,
      footerNote: state.isLoading
          ? 'Carregando atividades…'
          : 'Você seleciona uma atividade e começa a praticar agora.',
      ctaLabel: 'Ver todas as atividades',
      ctaIcon: Icons.arrow_forward,
      outlinedCta: true,
      onCta: () => context.go('/activity-selection'),
    );
  }
}
