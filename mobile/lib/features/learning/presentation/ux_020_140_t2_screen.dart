import 'package:flutter/material.dart';
import 'templates/plan_template.dart';
import 'templates/ux_components.dart';

class Ux020140T2Screen extends StatelessWidget {
  const Ux020140T2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlanTemplate(
      bodyPadding: const EdgeInsets.all(16),
      appBarTitle: 'Seu próximo objetivo',
      banner: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.purple.shade50,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Meta sugerida para você', style: TextStyle(color: Colors.green)),
            const Text(
              'Jornada 3\\nViagens e cotidiano',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Aprofunde conversas em situações reais do dia a dia.'),
            const SizedBox(height: 16),
            const Icon(Icons.flight, size: 80),
            const UxDurationChip('Intermediário'),
          ],
        ),
      ),
      sections: const [
        UxPlanSection(
          title: 'Por que esta jornada?',
          items: [
            UxPlanItem(icon: Icons.check, color: Colors.green, title: 'Expandir vocabulário de viagens'),
            UxPlanItem(icon: Icons.check, color: Colors.green, title: 'Conversas mais naturais'),
            UxPlanItem(icon: Icons.check, color: Colors.green, title: 'Situações reais do cotidiano'),
            UxPlanItem(icon: Icons.check, color: Colors.green, title: 'Mais confiança ao se comunicar'),
          ],
        ),
      ],
      ctaLabel: 'Ver detalhes da Jornada 3',
      ctaIcon: Icons.arrow_forward,
    );
  }
}