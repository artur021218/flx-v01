import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import 'ux_jornada_2_mockup_widgets.dart';

class Ux020070Tela3 extends StatelessWidget {
  const Ux020070Tela3({super.key});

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
                  title: 'Insights da IA',
                  onBack: () => context.go('/ux-020-070-tela-2'),
                ),
                const SizedBox(height: 17),
                const _InsightCard(
                  title: 'Sua evolução',
                  color: uxPurpleSoft,
                  icon: Icons.auto_awesome,
                  children: [
                    Text(
                      'Você está evoluindo muito bem!',
                      style: TextStyle(
                        color: uxPurple,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Sua fluência e pronúncia estão entre seus maiores destaques. Continue praticando novas estruturas para fortalecer ainda mais sua gramática.',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textMedium,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const _InsightCard(
                  title: 'Pontos fortes',
                  color: Color(0xFFEAF8F1),
                  icon: Icons.check_circle_outline,
                  children: [
                    _Check('Excelente uso de tempos verbais'),
                    _Check('Vocabulário variado e adequado'),
                    _Check('Boa pronúncia e entonação'),
                  ],
                ),
                const SizedBox(height: 12),
                const _InsightCard(
                  title: 'Atenções',
                  color: Color(0xFFFFF4E9),
                  icon: Icons.warning_amber_rounded,
                  children: [
                    _Warning('Revisar preposições de lugar'),
                    _Warning('Evitar repetições de palavras'),
                    _Warning('Praticar conectores de ideias'),
                  ],
                ),
                const SizedBox(height: 12),
                const _InsightCard(
                  title: 'Dica personalizada',
                  color: uxPurpleSoft,
                  icon: Icons.lightbulb_outline,
                  children: [
                    Text(
                      'Tente usar conectores como “however”, “although” e “therefore” para tornar suas respostas mais naturais.',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textMedium,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                
              ],
            ),
          ),
          const UxJourneyBottomNav(active: 'Home'),
        ],
      ),
    ),
  );
}

class _InsightCard extends StatelessWidget {
  final String title;
  final Color color;
  final IconData icon;
  final List<Widget> children;

  const _InsightCard({
    required this.title,
    required this.color,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(13),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: uxPurple, size: 20),
            const SizedBox(width: 9),
            Text(
              title,
              style: const TextStyle(
                color: uxPurple,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    ),
  );
}

class _Check extends StatelessWidget {
  final String text;

  const _Check(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Row(
      children: [
        const Icon(Icons.check, color: AppColors.success, size: 17),
        const SizedBox(width: 9),
        Text(
          text,
          style: const TextStyle(fontSize: 10, color: AppColors.textMedium),
        ),
      ],
    ),
  );
}

class _Warning extends StatelessWidget {
  final String text;

  const _Warning(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Row(
      children: [
        const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 17),
        const SizedBox(width: 9),
        Text(
          text,
          style: const TextStyle(fontSize: 10, color: AppColors.textMedium),
        ),
      ],
    ),
  );
}
