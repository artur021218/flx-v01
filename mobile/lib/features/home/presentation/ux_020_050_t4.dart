import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import 'ux_jornada_2_mockup_widgets.dart';

class Ux020050Jornada2Tela4 extends StatelessWidget {
  const Ux020050Jornada2Tela4({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.grey_100,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
                children: [
                  const UxJourneyHeader(title: 'Feedback', rightLabel: 'Sair'),
                  const SizedBox(height: 16),
                  const Text(
                    'Muito bem, Ana! 🎉',
                    style: TextStyle(
                      fontSize: 19,
                      color: uxPurple,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Você mandou muito bem nesta resposta.',
                    style: TextStyle(fontSize: 10, color: AppColors.textMedium),
                  ),
                  const SizedBox(height: 17),
                  const _ScoreCard(),
                  const SizedBox(height: 17),
                  const UxSectionTitle('Transcrição da sua fala'),
                  const SizedBox(height: 8),
                  const UxPanel(
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 11,
                          backgroundColor: uxPurple,
                          child: Icon(
                            Icons.play_arrow,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                        SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            'I plan to travel to Japan next April because I want to explore the culture and eat traditional food.',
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
                  const SizedBox(height: 17),
                  const UxSectionTitle('Destaques'),
                  const SizedBox(height: 8),
                  const UxPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '✓   Boa variedade de vocabulário!',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.success,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          '⚠   Evite usar “very” repetidamente.',
                          style: TextStyle(fontSize: 10, color: Colors.orange),
                        ),
                        SizedBox(height: 10),
                        Text(
                          '✓   Pronúncia clara e compreensível!',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 23),
                  UxPrimaryButton(
                    label: 'Continuar',
                    onPressed: () => context.go('/ux-020-050-jornada-2-tela-5'),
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
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard();

  @override
  Widget build(BuildContext context) {
    return const UxPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UxSectionTitle('Sua pontuação geral'),
          SizedBox(height: 13),
          Row(
            children: [
              SizedBox(
                width: 86,
                height: 86,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 78,
                      height: 78,
                      child: CircularProgressIndicator(
                        value: .85,
                        strokeWidth: 7,
                        color: uxPurple,
                        backgroundColor: uxPurpleSoft,
                      ),
                    ),
                    Text(
                      '85/100',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fluência                 90',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textMedium,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Vocabulário          82',
                      style: TextStyle(fontSize: 10, color: AppColors.success),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Gramática              78',
                      style: TextStyle(fontSize: 10, color: Colors.orange),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Pronúncia              88',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
