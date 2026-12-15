import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import 'ux_jornada_2_mockup_widgets.dart';

class Ux020080Tela5 extends StatelessWidget {
  const Ux020080Tela5({super.key});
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
                  title: 'Outras recomendações',
                  onBack: () => context.go('/ux-020-080-tela-4'),
                ),
                const SizedBox(height: 18),
                const _Recommendation(
                  '☕',
                  'Pedir comida\nem restaurantes',
                  'Intermediário',
                  '12–18 min',
                ),
                const _Recommendation(
                  '💼',
                  'Inglês para o trabalho',
                  'Intermediário',
                  '15–20 min',
                ),
                const _Recommendation(
                  '🌍',
                  'Conhecer novas culturas',
                  'Intermediário',
                  '15–20 min',
                ),
                const _Recommendation(
                  '🎙️',
                  'Melhorar a pronúncia',
                  'Intermediário',
                  '10–15 min',
                ),
                const SizedBox(height: 15),
                const UxPanel(
                  child: Row(
                    children: [
                      Text('🤖', style: TextStyle(fontSize: 56)),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'A IA da FlyLang adapta as recomendações ao seu perfil, objetivos e desempenho.',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textMedium,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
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

class _Recommendation extends StatelessWidget {
  final String icon, title, level, time;
  const _Recommendation(this.icon, this.title, this.level, this.time);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: UxPanel(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 32)),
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
                const SizedBox(height: 8),
                Row(
                  children: [
                    Chip(
                      label: Text(level, style: const TextStyle(fontSize: 8)),
                    ),
                    const SizedBox(width: 6),
                    Chip(
                      label: Text(time, style: const TextStyle(fontSize: 8)),
                    ),
                  ],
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
