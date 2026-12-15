import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../speech/screens/speech_test_screen.dart';
import 'ux_jornada_2_mockup_widgets.dart';

class Ux020050Jornada2Tela1 extends StatelessWidget {
  const Ux020050Jornada2Tela1({super.key});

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
                const UxJourneyHeader(title: 'Prática', rightLabel: 'Sair'),
                const SizedBox(height: 16),
                const Text(
                  'Tópico 1 de 5',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                const LinearProgressIndicator(
                  value: .3,
                  color: uxPurple,
                  backgroundColor: uxPurpleSoft,
                ),
                const SizedBox(height: 24),
                const UxPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Fale sobre seus planos\nde viagem',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Responda de forma natural.',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textMedium,
                        ),
                      ),
                      SizedBox(height: 18),
                      UxPanel(
                        child: Row(
                          children: [
                            Text('🤖', style: TextStyle(fontSize: 28)),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Where do you plan to travel\nnext and why?',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 28),
                      Center(child: SpeechTestScreen(compact: true)),
                      SizedBox(height: 20),
                      Center(
                        child: Text(
                          'Toque para falar',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(height: 6),
                      Center(
                        child: Text(
                          'Fale por até 60 segundos.',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textMedium,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Column(
                  children: [
                    Center(
                      child: TextButton(
                        onPressed: () =>
                            context.go('/ux-020-050-jornada-2-tela-2'),
                        child: const Text('Pular este tópico'),
                      ),
                    ),
                    
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const UxJourneyBottomNav(active: 'Learning'),
        ],
      ),
    ),
  );
}
