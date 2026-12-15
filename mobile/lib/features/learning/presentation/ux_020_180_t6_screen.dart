import 'package:flutter/material.dart';
import 'templates/next_level_template.dart';
import 'templates/ux_components.dart';

class Ux020180T6Screen extends StatelessWidget {
  const Ux020180T6Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return NextLevelTemplate(
      bodyPadding: const EdgeInsets.all(16),
      appBarTitle: 'Celebre sua conquista!',
      title: 'Você chegou até aqui!',
      subtitle: 'Cada passo te aproxima da fluência. Continue assim!',
      hero: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.smart_toy, size: 100),
          Icon(Icons.emoji_events, size: 80, color: Colors.amber),
          Icon(Icons.smart_toy, size: 100),
        ],
      ),
      contentCard: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text(
                'Compartilhe sua conquista',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Text('Inspire outras pessoas!'),
              const SizedBox(height: 16),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Icon(Icons.message),
                  Icon(Icons.camera_alt),
                  Icon(Icons.facebook),
                  Icon(Icons.link),
                ],
              ),
            ],
          ),
        ),
      ),
      primaryCtaLabel: 'Ir para Home',
      primaryCtaIcon: Icons.home,
      bottomBar: const UxBottomNavBar(currentIndex: 2),
    );
  }
}