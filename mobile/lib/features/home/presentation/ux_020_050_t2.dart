import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import 'ux_jornada_2_mockup_widgets.dart';

class Ux020050Jornada2Tela2 extends StatelessWidget {
  const Ux020050Jornada2Tela2({super.key});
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
                UxJourneyHeader(title: 'Prática', rightLabel: 'Sair'),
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
                const SizedBox(height: 75),
                const Center(
                  child: Text(
                    'Ouvindo...',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 10),
                const Center(
                  child: Text(
                    '00:28 / 01:00',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 28),
                const UxWaveform(),
                const SizedBox(height: 55),
                UxPanel(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Gravando sua resposta',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Container(
                        width: 17,
                        height: 17,
                        decoration: BoxDecoration(
                          color: Colors.red.shade400,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 80),
                Column(
                  children: [
                    Center(
                      child: TextButton(
                        onPressed: () =>
                            context.go('/ux-020-050-jornada-2-tela-3'),
                        child: const Text('Pular este tópico'),
                      ),
                    ),
                    
                  ],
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
