import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import 'ux_jornada_2_mockup_widgets.dart';

class Ux020060Jornada2Tela5 extends StatelessWidget {
  const Ux020060Jornada2Tela5({super.key});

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
                  title: 'Próximo passo',
                  rightLabel: 'Sair',
                  onBack: () => context.go('/ux-020-060-jornada-2-tela-4'),
                ),
                const SizedBox(height: 18),
                const Center(child: Text('🎯', style: TextStyle(fontSize: 75))),
                const SizedBox(height: 6),
                const Center(
                  child: Text(
                    'Excelente progresso! 🚀',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 5),
                const Center(
                  child: Text(
                    'Você concluiu este tópico com 85%\nde aproveitamento.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.textMedium,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const UxSectionTitle('Recomendado para você'),
                const SizedBox(height: 9),
                UxGradientHero(
                  title: 'Expandir vocabulário\nde viagens ✈️',
                  subtitle: 'Aprenda novas palavras e\naprimore suas ideias.',
                  buttonLabel: 'Iniciar atividade',
                  onPressed: _noop,
                  compact: false,
                ),
                const SizedBox(height: 18),
                const UxSectionTitle('Outras opções'),
                const SizedBox(height: 8),
                const _Option(
                  icon: Icons.forum_outlined,
                  title: 'Repetir este tópico',
                  subtitle: 'Praticar novamente',
                ),
                const _Option(
                  icon: Icons.chat_bubble_outline,
                  title: 'Praticar conversação',
                  subtitle: 'Falar com a IA',
                ),
                const _Option(
                  icon: Icons.bar_chart_rounded,
                  title: 'Ver meu progresso',
                  subtitle: 'Acompanhar evolução',
                ),
                const SizedBox(height: 18),
                UxPrimaryButton(
                  label: 'Continuar aprendendo',
                  onPressed: () => context.go('/ux-020-060-jornada-2-tela-6'),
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

void _noop() {}

class _Option extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _Option({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) => UxPanel(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    child: Row(
      children: [
        Icon(icon, color: uxPurple, size: 21),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 9,
                  color: AppColors.textMedium,
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded, color: AppColors.textMedium),
      ],
    ),
  );
}
