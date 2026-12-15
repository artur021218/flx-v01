import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import 'ux_jornada_2_mockup_widgets.dart';

class Ux020070Tela5 extends StatelessWidget {
  const Ux020070Tela5({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.grey_100,
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 20),
              children: [
                UxJourneyHeader(
                  title: 'Sua jornada',
                  onBack: () => context.go('/ux-020-070-tela-4'),
                ),
                const SizedBox(height: 20),
                const Center(child: Text('⭐', style: TextStyle(fontSize: 70))),
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    'Você está no caminho certo!',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 5),
                const Center(
                  child: Text(
                    'Cada prática te aproxima da fluência.',
                    style: TextStyle(fontSize: 10, color: AppColors.textMedium),
                  ),
                ),
                const SizedBox(height: 22),
                const UxPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Resumo da jornada',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 15),
                      _JourneyRow('Atividades concluídas', '4'),
                      _JourneyRow('Tempo total de prática', '1h 32 min'),
                      _JourneyRow('XP acumulado', '180 XP'),
                      _JourneyRow('Sequência atual', '3 dias 🔥'),
                      _JourneyRow('Nível atual', 'Intermediário 2'),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const UxPanel(
                  child: Center(
                    child: Text(
                      '“Pequenas práticas diárias,\ngrandes conquistas no futuro.”\n\n– FlyLang',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMedium,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                UxPrimaryButton(
                  label: 'Ir para a Home',
                  onPressed: () => context.go('/ux-020-080-tela-1'),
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

class _JourneyRow extends StatelessWidget {
  final String label;
  final String value;

  const _JourneyRow(this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 13),
    child: Row(
      children: [
        const Icon(Icons.check_box_outlined, color: uxPurple, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 10, color: AppColors.textMedium),
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}
