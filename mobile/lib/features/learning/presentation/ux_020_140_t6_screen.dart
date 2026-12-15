import 'package:flutter/material.dart';

class Ux020140T6Screen extends StatelessWidget {
  const Ux020140T6Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Certificado da Jornada 2'), leading: const Icon(Icons.arrow_back), actions: const [Icon(Icons.close)]),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(border: Border.all(color: Colors.orange), borderRadius: BorderRadius.circular(16)), child: Column(children: [const Text('CERTIFICADO DE CONCLUSÃO'), const Text('Ana Silva'), const Text('Você concluiu com sucesso a Jornada 2 da FlyLang!'), const Icon(Icons.emoji_events, size: 80, color: Colors.orange), const Text('Data: 19/07/2026')])),
              const SizedBox(height: 24),
              OutlinedButton(onPressed: () {}, child: const Text('Compartilhar certificado')),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () {}, child: const Text('Baixar certificado')),
            ],
          ),
        ),
      ),
    );
  }
}
