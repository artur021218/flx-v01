import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import 'ux_jornada_2_mockup_widgets.dart';

class Ux020080Tela4 extends StatelessWidget {
  const Ux020080Tela4({super.key});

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
                  title: 'Mais opções para você',
                  onBack: () => context.go('/ux-020-080-tela-3'),
                ),
                const SizedBox(height: 18),
                const _OptionCard(
                  icon: Icons.restaurant_rounded,
                  title: 'Pedir comida em restaurantes',
                  subtitle: 'Vocabulário útil e prática guiada.',
                ),
                const _OptionCard(
                  icon: Icons.business_center_rounded,
                  title: 'Inglês para trabalho',
                  subtitle: 'Apresente ideias com mais clareza.',
                ),
                const _OptionCard(
                  icon: Icons.record_voice_over_rounded,
                  title: 'Foco em pronúncia',
                  subtitle: 'Treine sons e entonação com feedback.',
                ),
                const SizedBox(height: 18),
                UxPrimaryButton(
                  label: 'Ver outras recomendações',
                  onPressed: () => context.go('/ux-020-080-tela-5'),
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

class _OptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _OptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: UxPanel(
      child: Row(
        children: [
          Icon(icon, color: uxPurple, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textMedium,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: uxPurple),
        ],
      ),
    ),
  );
}
