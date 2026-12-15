import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import 'ux_jornada_2_mockup_widgets.dart';

class Ux020060Jornada2Tela6 extends StatelessWidget {
  const Ux020060Jornada2Tela6({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.grey_100,
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
              children: [
                UxJourneyHeader(
                  title: 'Finalizando atividade',
                  rightLabel: 'Sair',
                  onBack: () => context.go('/ux-020-060-jornada-2-tela-5'),
                ),
                const SizedBox(height: 18),
                const Center(child: Text('✅', style: TextStyle(fontSize: 76))),
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    'Tudo pronto para seguir!',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 6),
                const Center(
                  child: Text(
                    'Seu progresso foi salvo e agora\nvamos para o resumo da atividade.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.textMedium,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const UxPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      UxSectionTitle('O que acontece agora'),
                      SizedBox(height: 12),
                      _NextStepRow(
                        icon: Icons.insights_outlined,
                        title: 'Resumo do desempenho',
                        subtitle: 'Veja suas métricas e evolução.',
                      ),
                      SizedBox(height: 10),
                      _NextStepRow(
                        icon: Icons.workspace_premium_outlined,
                        title: 'Conquistas da jornada',
                        subtitle: 'Badges, XP e próximos passos.',
                      ),
                      SizedBox(height: 10),
                      _NextStepRow(
                        icon: Icons.lightbulb_outline,
                        title: 'Recomendações da IA',
                        subtitle: 'Sugestões alinhadas ao seu progresso.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                UxPrimaryButton(
                  label: 'Ver meu resumo',
                  onPressed: () => context.go('/ux-020-070-tela-1'),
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

class _NextStepRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _NextStepRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: uxPurple, size: 20),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 9,
                color: AppColors.textMedium,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
