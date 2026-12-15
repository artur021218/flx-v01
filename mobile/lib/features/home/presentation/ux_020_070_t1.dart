import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import 'ux_jornada_2_mockup_widgets.dart';

class Ux020070Tela1 extends StatelessWidget {
  const Ux020070Tela1({super.key});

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
                  title: 'Resumo da atividade',
                  onBack: () => context.go('/ux-020-060-jornada-2-tela-6'),
                ),
                const SizedBox(height: 17),
                const Text(
                  'Parabéns, Ana! 🎉',
                  style: TextStyle(
                    fontSize: 19,
                    color: uxPurple,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Você concluiu a atividade com sucesso.',
                  style: TextStyle(fontSize: 10, color: AppColors.textMedium),
                ),
                const SizedBox(height: 18),
                const Center(
                  child: SizedBox(
                    width: 138,
                    height: 138,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 128,
                          height: 128,
                          child: CircularProgressIndicator(
                            value: .85,
                            strokeWidth: 9,
                            color: uxPurple,
                            backgroundColor: uxPurpleSoft,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '85%',
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Desempenho geral',
                              style: TextStyle(fontSize: 8),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const Row(
                  children: [
                    _Stat('Fluência', '90'),
                    SizedBox(width: 8),
                    _Stat('Vocabulário', '82'),
                    SizedBox(width: 8),
                    _Stat('Gramática', '78'),
                    SizedBox(width: 8),
                    _Stat('Pronúncia', '88'),
                  ],
                ),
                const SizedBox(height: 18),
                const _Info(
                  label: 'Tempo de prática',
                  value: '28 min',
                  icon: Icons.alarm_outlined,
                ),
                const _Info(
                  label: 'XP conquistado',
                  value: '+20 XP',
                  icon: Icons.star_border_rounded,
                ),
                const _Info(
                  label: 'Sequência atual',
                  value: '3 dias 🔥',
                  icon: Icons.check_circle_outline,
                ),
                const SizedBox(height: 18),
                UxPrimaryButton(
                  label: 'Ver o que você praticou',
                  onPressed: () => context.go('/ux-020-070-tela-2'),
                ),
              ],
            ),
          ),
          const UxJourneyBottomNav(active: 'Home'),
        ],
      ),
    ),
  );
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat(this.label, this.value);

  @override
  Widget build(BuildContext context) => Expanded(
    child: UxPanel(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 8)),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.success,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

class _Info extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _Info({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: UxPanel(
      child: Row(
        children: [
          Icon(icon, color: uxPurple),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.textMedium),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}
