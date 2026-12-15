import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../activity_selection/providers/activity_selection_provider.dart';
import '../../runtime/providers/runtime_provider.dart';
import 'ux_jornada_2_mockup_widgets.dart';

/// UX-020-040 Jornada 2, Screen 4 — "Preparar e iniciar".
///
/// Ponto de ENTRADA real da sessão da atividade selecionada (T2 → T3 → T4).
///
/// - CTA "Iniciar atividade": o ÚNICO ponto autorizado a criar ActivitySession,
///   usando o pipeline EXISTENTE (`ActivitySelectionNotifier.startActivity` →
///   `POST /activity-session` com o activityId exato; depois
///   `RuntimeNotifier.loadSession` → `GET /runtime/{sessionId}`).
/// - Se um sessionId real já existir (criado em T2), é preservado e apenas o
///   Runtime é carregado — NUNCA um segundo POST.
/// - O microfone é requisito de execução da atividade; a T4 não exige teste
///   manual. A disponibilidade é tratada pelo fluxo de áudio quando necessária.
/// - Nenhuma decisão pedagógica local: backend decide tópicos/XP/streak.
class Ux020040Jornada2Tela4 extends ConsumerWidget {
  const Ux020040Jornada2Tela4({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(activitySelectionProvider);
    final routeActivityId = GoRouterState.of(context).pathParameters['id'];

    // Navegação SOMENTE após Runtime real pronto (sessionId válido fora de
    // criação/erro): o Runtime load acontece via pipeline existente.
    ref.listen<RuntimeState>(runtimeProvider, (_, rstate) {
      if (rstate.sessionId != null &&
          rstate.sessionId!.isNotEmpty &&
          rstate.status != RuntimeStatus.creatingSession &&
          rstate.status != RuntimeStatus.error) {
        context.go('/runtime/${rstate.sessionId}');
      }
    });

    // Quando a sessão real é criada (POST ok), carrega o Runtime via pipeline
    // existente (GET /runtime/{sessionId}) — UMA chamada, sem duplicar POST.
    ref.listen<ActivitySelectionState>(activitySelectionProvider, (_, s) {
      if (s.status == ActivitySelectionStatus.sessionReady &&
          s.sessionId != null &&
          s.sessionId!.isNotEmpty) {
        ref.read(runtimeProvider.notifier).loadSession(s.sessionId!);
      }
    });

    return Scaffold(
      backgroundColor: AppColors.grey_100,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
                children: [
                  const UxJourneyHeader(title: 'Preparar e iniciar'),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: uxPurpleSoft,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Vamos começar! 🎯',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Algumas dicas para aproveitar\nmelhor esta atividade.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMedium,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text('🎯', style: TextStyle(fontSize: 57)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const UxSectionTitle('Dicas para um bom resultado'),
                  const SizedBox(height: 10),
                  const _Tip(
                    icon: Icons.forum_outlined,
                    text: 'Fale naturalmente, como em uma conversa real.',
                  ),
                  const _Tip(
                    icon: Icons.favorite,
                    text:
                        'Não se preocupe com erros. Estamos aqui para ajudar.',
                  ),
                  const _Tip(
                    icon: Icons.mic_none_rounded,
                    text: 'Use o microfone e fale em um lugar tranquilo.',
                  ),
                  const _Tip(
                    icon: Icons.auto_awesome,
                    text: 'Respostas mais completas geram melhores feedbacks.',
                  ),
                  const SizedBox(height: 18),
                  const UxPanel(
                    child: Row(
                      children: [
                        Icon(
                          Icons.mic_none_rounded,
                          color: uxPurple,
                          size: 25,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Microfone',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          'Pronto para a atividade',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  // CTA único de criação de sessão: desabilitado durante
                  // criação/loading (proteção contra duplo toque).
                  UxPrimaryButton(
                    label: 'Iniciar atividade',
                    onPressed: _canStart(selection, routeActivityId)
                        ? () => _startActivity(
                              ref,
                              selection,
                              routeActivityId,
                            )
                        : null,
                  ),
                ],
              ),
            ),
            const UxJourneyBottomNav(active: 'Learning'),
          ],
        ),
      ),
    );
  }

  bool _canStart(
    ActivitySelectionState selection,
    String? routeActivityId,
  ) {
    if (selection.isLoading) return false;

    // Uma sessão real já existente é suficiente para continuar a jornada.
    if (_hasSession(selection)) return true;

    // /start/:id é a fonte de verdade da atividade nesta jornada.
    // selectedActivity permanece apenas como fallback.
    final activityId = _resolveActivityId(selection, routeActivityId);
    return activityId != null && activityId.isNotEmpty;
  }

  bool _hasSession(ActivitySelectionState selection) =>
      selection.sessionId != null && selection.sessionId!.isNotEmpty;

  String? _resolveActivityId(
    ActivitySelectionState selection,
    String? routeActivityId,
  ) {
    final routeId = routeActivityId?.trim();
    if (routeId != null && routeId.isNotEmpty) return routeId;

    final selectedId = selection.selectedActivity?['id'] as String?;
    final normalizedSelectedId = selectedId?.trim();
    if (normalizedSelectedId != null && normalizedSelectedId.isNotEmpty) {
      return normalizedSelectedId;
    }

    return null;
  }

  void _startActivity(
    WidgetRef ref,
    ActivitySelectionState selection,
    String? routeActivityId,
  ) {
    if (_hasSession(selection)) {
      // Sessão já criada anteriormente: não criar outra. Apenas carregar
      // o Runtime existente.
      ref.read(runtimeProvider.notifier).loadSession(selection.sessionId!);
      return;
    }

    final activityId = _resolveActivityId(selection, routeActivityId);
    if (activityId == null || activityId.isEmpty) return;

    // A T4 é o ponto de criação quando ainda não existe uma sessão.
    // O POST /activity-session continua exclusivamente no pipeline existente.
    ref.read(activitySelectionProvider.notifier).startActivity(activityId);
  }
}

class _Tip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Tip({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: UxPanel(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: uxPurple, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textMedium,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
