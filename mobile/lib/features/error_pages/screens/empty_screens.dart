import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class FirstLessonScreen extends StatelessWidget {
  final String? level;
  final String? language;
  final String? objective;
  final VoidCallback? onStart;

  const FirstLessonScreen({
    super.key,
    this.level,
    this.language,
    this.objective,
    this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.rocket_launch,
                size: 80,
                color: Colors.indigo.shade400,
              ),
              const SizedBox(height: 24),
              Text(
                'Vamos começar sua jornada!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Sua primeira atividade leva cerca de 5 minutos.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 24),
              if (level != null) _infoRow('Nível', level!),
              if (language != null) _infoRow('Idioma', language!),
              if (objective != null) _infoRow('Objetivo', objective!),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (onStart != null) {
                      onStart!();
                    } else {
                      context.go('/activities');
                    }
                  },
                  child: const Text('Começar primeira lição'),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/home'),
                child: const Text('Conhecer o método'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class EmptyHistoryScreen extends StatelessWidget {
  final VoidCallback? onStart;
  const EmptyHistoryScreen({super.key, this.onStart});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Histórico')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('📚', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 16),
              Text(
                'Seu histórico aparecerá aqui.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Conclua sua primeira atividade.',
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  if (onStart != null) {
                    onStart!();
                  } else {
                    context.go('/activities');
                  }
                },
                child: const Text('Ir para primeira atividade'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyAchievementsScreen extends StatelessWidget {
  final VoidCallback? onContinue;
  const EmptyAchievementsScreen({super.key, this.onContinue});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Conquistas')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🏆', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 16),
              Text(
                'Sua primeira conquista está próxima.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Complete atividades para desbloquear conquistas.',
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  if (onContinue != null) {
                    onContinue!();
                  } else {
                    context.go('/activities');
                  }
                },
                child: const Text('Continuar aprendendo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyNotificationsScreen extends StatelessWidget {
  const EmptyNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notificações')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🔔', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 16),
              Text(
                'Tudo em dia!',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Quando houver novidades elas aparecerão aqui.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.go('/home'),
                child: const Text('Voltar para Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
