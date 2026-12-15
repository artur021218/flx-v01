import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import 'ux_jornada_2_mockup_widgets.dart';

/// UI-only mockup for UX-020-050 Jornada 2, Screen 5.
class Ux020050Jornada2Tela5 extends StatelessWidget {
  const Ux020050Jornada2Tela5({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.grey_100,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 22),
                children: [
                  UxJourneyHeader(
                    title: 'Próximo passo',
                    rightLabel: 'Sair',
                    onBack: () => context.go('/ux-020-050-jornada-2-tela-4'),
                  ),
                  const SizedBox(height: 18),
                  const UxPanel(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Próximo tópico',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Tópico 2 de 5',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textMedium,
                          ),
                        ),
                        SizedBox(height: 14),
                        Text(
                          'Descreva um destino que\nvocê já visitou',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                          ),
                        ),
                        SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: LinearProgressIndicator(
                                value: .2,
                                minHeight: 6,
                                color: uxPurple,
                                backgroundColor: uxPurpleSoft,
                              ),
                            ),
                            SizedBox(width: 14),
                            Text('🗺️', style: TextStyle(fontSize: 37)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const UxSectionTitle('Sugestão de foco'),
                  const SizedBox(height: 9),
                  const UxPanel(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.lightbulb_outline_rounded,
                          color: uxPurple,
                          size: 23,
                        ),
                        SizedBox(width: 13),
                        Expanded(
                          child: Text(
                            'Tente usar mais conectores\ncomo “because”, “so”, and “and”\npara ligar suas ideias.',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMedium,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const UxSectionTitle('Seu progresso nesta atividade'),
                  const SizedBox(height: 10),
                  const LinearProgressIndicator(
                    value: .4,
                    minHeight: 7,
                    color: uxPurple,
                    backgroundColor: uxPurpleSoft,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '2 de 5 tópicos concluídos',
                    style: TextStyle(fontSize: 10, color: AppColors.textMedium),
                  ),
                  const SizedBox(height: 55),
                  UxPrimaryButton(
                    label: 'Ver feedback',
                    onPressed: () => context.go('/ux-020-060-jornada-2-tela-1'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: () => context.go('/ux-020-050-jornada-2-tela-4'),
                    child: const Text('Voltar para tela anterior'),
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
