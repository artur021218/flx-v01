import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../activity_selection/providers/activity_selection_provider.dart';
import '../../runtime/providers/runtime_provider.dart';
import 'ux_jornada_2_mockup_widgets.dart';

/// UX-020-040 Jornada 2, Screen 2 — "Escolher atividade".
///
/// Consumes the real backend catalog (`GET /activities`) + recommendation
/// (`GET /recommendation/current`) through the existing
/// [activitySelectionProvider]. Selection é um input explícito do estudante: o
/// `activityId` real é enviado a `POST /activity-session` via
/// [ActivitySelectionNotifier.startActivity]; a navegação ao Runtime acontece
/// somente após o backend devolver o sessionId do Runtime.
class Ux020040Jornada2Tela2 extends ConsumerWidget {
  const Ux020040Jornada2Tela2({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(activitySelectionProvider);

    // Navegação determinada pelo backend: navega ao Runtime somente quando o
    // sessionId real é criado (POST /activity-session ok).
    ref.listen<RuntimeState>(runtimeProvider, (_, rstate) {
      if (rstate.sessionId != null &&
          rstate.status != RuntimeStatus.creatingSession &&
          rstate.status != RuntimeStatus.error) {
        context.go('/runtime/${rstate.sessionId}');
      }
    });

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
            : _buildList(context, ref, state),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    WidgetRef ref,
    ActivitySelectionState state,
  ) {
    final catalog = state.catalog;

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
      children: [
        const UxJourneyHeader(title: 'Escolher atividade'),
        const SizedBox(height: 16),
        const UxSectionTitle('Atividades recomendadas para você'),
        const SizedBox(height: 10),
        if (catalog.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Text(
              'Nenhuma atividade disponível no momento.',
              style: TextStyle(color: AppColors.textMedium),
            ),
          )
        else
          for (final a in catalog) ...[
            _Activity(
              title: (a['title'] as String?) ?? '',
              category: _label((a['category'] as String?) ?? ''),
              level: _label((a['difficulty'] as String?) ?? ''),
              time: _minutes((a['estimatedMinutes'] as num?)?.toInt()),
              icon: _iconFor((a['category'] as String?) ?? ''),
              featured: state.recommended?['activityId'] == a['id'],
              onTap: () => ref
                  .read(activitySelectionProvider.notifier)
                  .startActivity((a['id'] as String?) ?? ''),
            ),
            const SizedBox(height: 10),
          ],
        Column(
          children: [
            // "Ver mais atividades": rota de catálogo ainda não existe — visual
            // aprovado, sem navegação falsa.
            const OutlinedButton(
              onPressed: null,
              child: Text('Ver mais atividades'),
            ),
            // "Próxima tela": navegação real backend-owned (Runtime); inerte aqui.
            
          ],
        ),
        const UxJourneyBottomNav(active: 'Learning'),
      ],
    );
  }

  String _label(String v) {
    switch (v.toLowerCase()) {
      case 'easy':
        return 'Básico';
      case 'medium':
        return 'Intermediário';
      case 'hard':
        return 'Avançado';
      default:
        return v;
    }
  }

  // Corrigido: remoção de chaves desnecessárias (${minutes} -> $minutes)
  String _minutes(int? minutes) => minutes == null ? '' : '$minutes min';

  IconData _iconFor(String category) {
    switch (category.toLowerCase()) {
      case 'speaking':
        return Icons.forum_outlined;
      case 'simulation':
        return Icons.alarm_rounded;
      case 'reading':
        return Icons.menu_book_outlined;
      case 'vocabulary':
        return Icons.airplanemode_active;
      case 'pronunciation':
        return Icons.mic_none_rounded;
      default:
        return Icons.play_circle_outline;
    }
  }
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
            'Não foi possível carregar as atividades.',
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

class _Activity extends StatelessWidget {
  final String title, category, level, time;
  final IconData icon;
  final bool featured;
  final VoidCallback? onTap;
  const _Activity({
    required this.title,
    required this.category,
    required this.level,
    required this.time,
    required this.icon,
    this.featured = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      height: 101,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: featured ? uxPurple : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: featured ? uxPurple : AppColors.grey_200),
      ),
      child: Row(
        children: [
          Icon(icon, color: featured ? Colors.white : uxPurple, size: 27),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: featured ? Colors.white : AppColors.textHigh,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  '$category  •  $level  •  $time',
                  style: TextStyle(
                    color: featured ? Colors.white : AppColors.textMedium,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.luggage_outlined,
            color: featured ? Colors.white : uxPurple,
            size: 38,
          ),
        ],
      ),
    ),
  );
}
