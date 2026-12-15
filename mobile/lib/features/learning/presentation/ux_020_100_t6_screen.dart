import 'package:flutter/material.dart';
import '../../../core/theme/app_theme_fix.dart';
import 'templates/congrats_stats_template.dart';
import 'templates/ux_components.dart';

class Ux020100T6Screen extends StatelessWidget {
  const Ux020100T6Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return CongratsStatsTemplate(
      appBarTitle: 'Até logo!',
      showBack: false,
      appBarAction: IconButton(
        icon: const Icon(Icons.close),
        onPressed: () {},
      ),
      title: 'Foi um prazer aprender com você hoje! 👋',
      subtitle: 'Nos vemos na próxima prática.',
      hero: UxHeroCircle(
        background: const Color(0xFFE6EEFF),
        icon: Icons.smart_toy,
        iconSize: 100,
        iconColor: const Color(0xFF0052FF),
      ),
      motivationalCard: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Lembre-se', style: AppTheme.titleMedium),
              const SizedBox(height: 16),
              const UxStatusRow(
                icon: Icons.check_circle_outline,
                color: Color(0xFF28A745),
                text: 'Pratique diariamente',
              ),
              const UxStatusRow(
                icon: Icons.check_circle_outline,
                color: Color(0xFF28A745),
                text: 'Revise e fixe o conteúdo',
              ),
              const UxStatusRow(
                icon: Icons.check_circle_outline,
                color: Color(0xFF28A745),
                text: 'Use o inglês em situações reais',
              ),
            ],
          ),
        ),
      ),
      ctaLabel: 'Voltar para Home',
      ctaIcon: Icons.home,
    );
  }
}