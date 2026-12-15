import 'package:flutter/material.dart';
import '../../../core/theme/app_theme_fix.dart';
import 'templates/insight_template.dart';
import 'templates/plan_template.dart';

class Ux020120T5Screen extends StatelessWidget {
  const Ux020120T5Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return InsightTemplate(
      appBarTitle: 'Dica da IA para hoje',
      hero: const Icon(Icons.smart_toy, size: 120, color: AppColors.primary),
      quote:
          '"Pratique um pouco todos os dias. A consistência é a chave para a fluência."\\n\\n– FlyLang IA',
      sections: const [
        UxPlanSection(
          title: 'Foco de hoje',
          items: [
            UxPlanItem(icon: Icons.lightbulb, title: 'Fale mais, pense menos'),
            UxPlanItem(icon: Icons.access_time, title: 'Ouça e repita'),
            UxPlanItem(icon: Icons.error_outline, title: 'Não tenha medo de errar'),
          ],
        ),
      ],
      footerCard: Card(
        color: const Color(0xFFF9FBF9),
        child: const ListTile(
          leading: Icon(Icons.local_fire_department, color: Colors.red, size: 40),
          title: Text('Desafio rápido'),
          subtitle: Text('Faça 3 práticas curtas hoje e ganhe +100 XP extra!'),
        ),
      ),
      ctaLabel: 'Aceitar desafio',
      ctaIcon: Icons.arrow_forward,
    );
  }
}