import 'package:flutter/material.dart';
import 'templates/selection_template.dart';
import 'templates/ux_components.dart';

class Ux020150T3Screen extends StatelessWidget {
  const Ux020150T3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return SelectionTemplate(
      bodyPadding: const EdgeInsets.all(16),
      appBarTitle: 'Próximas jornadas recomendadas',
      heading: 'Escolha seu próximo foco',
      items: [
        UxSelectionItem(
          icon: Icons.star,
          title: 'Jornada 3\nViagens e cotidiano',
          subtitle: 'Intermediário',
          trailing: ElevatedButton(
            onPressed: () {},
            child: const Text('Escolher jornada'),
          ),
        ),
        UxSelectionItem(
          icon: Icons.work,
          title: 'Jornada 4\nTrabalho e carreira',
          subtitle: 'Intermediário 2',
          trailing: ElevatedButton(
            onPressed: () {},
            child: const Text('Escolher jornada'),
          ),
        ),
        UxSelectionItem(
          icon: Icons.people,
          title: 'Jornada 5\nRelacionamentos',
          subtitle: 'Intermediário 2',
          trailing: ElevatedButton(
            onPressed: () {},
            child: const Text('Escolher jornada'),
          ),
        ),
      ],
      ctaLabel: 'Ver todas as jornadas',
      ctaIcon: Icons.arrow_forward,
      outlinedCta: true,
    );
  }
}