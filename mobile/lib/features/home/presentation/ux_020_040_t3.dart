import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../activity_selection/providers/activity_selection_provider.dart';
import 'ux_jornada_2_mockup_widgets.dart';

/// UX-020-040 Jornada 2, Screen 3 — "Detalhes da atividade".
///
/// Tela de contexto da atividade REAL selecionada em T2 (source of truth = o
/// `activityId` escolhido, preservado no [activitySelectionProvider]).
///
/// - Nunca cria ActivitySession (sem `POST /activity-session`) — o sessionId,
///   se existir, é apenas preservado para as próximas telas.
/// - XP/streak/competências/capacidades: NÃO são fabricados; os painéis
///   aprovados ficam preservados e os valores são preenchidos apenas se o
///   backend prover. Caso contrário, GAP é reportado no sprint.
class Ux020040Jornada2Tela3 extends ConsumerWidget {
  const Ux020040Jornada2Tela3({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(activitySelectionProvider);
    final activity = state.selectedActivity;

    return Scaffold(
      backgroundColor: AppColors.grey_100,
      body: SafeArea(
        child: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : state.status == ActivitySelectionStatus.error
            ? _ErrorState(
                onRetry: () =>
                    ref.read(activitySelectionProvider.notifier).load(),
              )
            : _buildBody(context, activity),
      ),
    );
  }

  Widget _buildBody(BuildContext context, Map<String, dynamic>? activity) {
    final title = (activity?['title'] as String?) ?? '';
    final description = (activity?['description'] as String?) ?? '';

    if (activity == null) {
      return const _EmptyContext();
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
      children: [
        UxJourneyHeader(
          title: 'Detalhes da atividade',
          onBack: () => context.go('/ux-020-040-jornada-2-tela-2'),
        ),
        const SizedBox(height: 12),
        UxGradientHero(
          title: title,
          subtitle: description,
          buttonLabel: '',
          onPressed: () {},
          compact: true,
        ),
        const SizedBox(height: 10),
        UxPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const UxSectionTitle('Sobre esta atividade'),
              const SizedBox(height: 10),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMedium,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // "Você vai praticar": estrutura aprovada preservada. Backend não
        // expõe competências por atividade no contrato atual — GAP (sem
        // valores fabricados).
        const UxPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UxSectionTitle('Você vai praticar'),
              SizedBox(height: 10),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // "Inclui": estrutura aprovada preservada. Backend não expõe
        // capacidades no contrato atual — GAP (sem valores fabricados).
        const UxPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [UxSectionTitle('Inclui'), SizedBox(height: 12)],
          ),
        ),
        const SizedBox(height: 10),
        // Recompensas: XP/streak não são hardcoded — GAP (sem metadados reais).
        const UxPanel(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recompensas',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // CTA aprovado: preserva activityId/sessionId do provider e navega
        // para T4. NÃO inicia ActivitySession aqui.
        UxPrimaryButton(
          label: 'Preparar e iniciar',
          onPressed: () => context.go('/ux-020-040-jornada-2-tela-4'),
        ),
      ],
    );
  }
}

class _EmptyContext extends StatelessWidget {
  const _EmptyContext();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
    children: const [
      UxJourneyHeader(title: 'Detalhes da atividade'),
      SizedBox(height: 24),
      Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Contexto de atividade ausente. Volte e selecione uma atividade.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: AppColors.textMedium),
        ),
      ),
      
      UxJourneyBottomNav(active: 'Learning'),
    ],
  );
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 56,
            color: AppColors.textMedium,
          ),
          const SizedBox(height: 14),
          const Text(
            'Não foi possível carregar os detalhes da atividade.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.textHigh),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Tentar novamente'),
          ),
        ],
      ),
    ),
  );
}
