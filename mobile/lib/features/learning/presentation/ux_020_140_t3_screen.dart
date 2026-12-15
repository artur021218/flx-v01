import 'package:flutter/material.dart';
import 'templates/selection_template.dart';
import 'templates/ux_components.dart';

class Ux020140T3Screen extends StatelessWidget {
  const Ux020140T3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return SelectionTemplate(
      bodyPadding: const EdgeInsets.all(16),
      appBarTitle: 'Escolha seu caminho',
      heading: 'Jornadas recomendadas para você',
      items: const [
        UxSelectionItem(
          icon: Icons.star,
          title: 'Jornada 3\nViagens e cotidiano',
          subtitle: 'Intermediário',
          trailing: Icon(Icons.chevron_right),
        ),
        UxSelectionItem(
          icon: Icons.work,
          title: 'Jornada 4\nTrabalho e carreira',
          subtitle: 'Intermediário 2',
          trailing: Icon(Icons.chevron_right),
        ),
        UxSelectionItem(
          icon: Icons.people,
          title: 'Jornada 5\nRelacionamentos',
          subtitle: 'Intermediário 2',
          trailing: Icon(Icons.chevron_right),
        ),
      ],
      footerNote:
          'Não sabe por onde começar?\nFaça um teste rápido para receber uma recomendação personalizada.',
      ctaLabel: 'Fazer teste de nível',
      ctaIcon: Icons.arrow_forward,
      outlinedCta: true,
    );
  }
}