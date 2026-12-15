import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RuntimeTutorialScreen extends StatelessWidget {
  final VoidCallback? onComplete;
  const RuntimeTutorialScreen({super.key, this.onComplete});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Como funciona uma atividade')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _stepCard(
            context,
            '🎧',
            '1. Escute atentamente.',
            'Ouça o áudio com atenção.',
          ),
          _stepCard(
            context,
            '🎤',
            '2. Toque em START e fale.',
            'Grave sua resposta.',
          ),
          _stepCard(
            context,
            '🤖',
            '3. Aguarde a análise.',
            'A IA processa sua fala.',
          ),
          _stepCard(
            context,
            '⭐',
            '4. Veja seu resultado.',
            'Receba feedback imediato.',
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                if (onComplete != null) onComplete!();
                context.pop();
              },
              child: const Text('Entendi, vamos começar.'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepCard(
    BuildContext context,
    String emoji,
    String title,
    String desc,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Text(emoji, style: const TextStyle(fontSize: 32)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(desc),
      ),
    );
  }
}

class ConversationTutorialScreen extends StatelessWidget {
  final VoidCallback? onStart;
  const ConversationTutorialScreen({super.key, this.onStart});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Conversando com a IA')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _stepCard(
            context,
            '1️⃣',
            'Escute a pergunta.',
            'A IA fará uma pergunta.',
          ),
          _stepCard(
            context,
            '2️⃣',
            'Responda naturalmente.',
            'Fale como numa conversa real.',
          ),
          _stepCard(
            context,
            '3️⃣',
            'A IA responderá.',
            'Ela entende contexto.',
          ),
          _stepCard(
            context,
            '4️⃣',
            'Continue conversando.',
            'Quantos turnos quiser.',
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                if (onStart != null) onStart!();
                Navigator.of(context).pop();
              },
              child: const Text('Iniciar Conversa'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepCard(
    BuildContext context,
    String emoji,
    String title,
    String desc,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Text(emoji, style: const TextStyle(fontSize: 28)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(desc),
      ),
    );
  }
}
