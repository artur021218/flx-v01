import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import 'ux_jornada_2_mockup_widgets.dart';

class Ux020050Jornada2Tela3 extends StatelessWidget {
  const Ux020050Jornada2Tela3({super.key});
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
                const SizedBox(height: 58),
                const Center(
                  child: Text(
                    'Analisando sua resposta...',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 20),
                const Center(child: Text('🤖', style: TextStyle(fontSize: 78))),
                const SizedBox(height: 20),
                const UxPanel(
                  child: Column(
                    children: [
                      _CheckRow(text: 'Analisando fluência', done: true),
                      _CheckRow(text: 'Verificando vocabulário', done: true),
                      _CheckRow(text: 'Avaliando gramática', active: true),
                      _CheckRow(text: 'Verificando pronúncia'),
                    ],
                  ),
                ),
                const SizedBox(height: 80),
                Column(
                  children: [
                    Center(
                      child: TextButton(
                        onPressed: () =>
                            context.go('/ux-020-050-jornada-2-tela-4'),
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

class _CheckRow extends StatelessWidget {
  final String text;
  final bool done;
  final bool active;
  const _CheckRow({required this.text, this.done = false, this.active = false});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      children: [
        Icon(
          done
              ? Icons.check_circle
              : active
              ? Icons.refresh_rounded
              : Icons.radio_button_unchecked,
          size: 18,
          color: done
              ? AppColors.success
              : active
              ? uxPurple
              : AppColors.grey_400,
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: const TextStyle(fontSize: 10, color: AppColors.textMedium),
        ),
      ],
    ),
  );
}
