import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MicrophoneDeniedScreen extends ConsumerWidget {
  const MicrophoneDeniedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.mic_off, size: 80, color: Colors.red.shade300),
              const SizedBox(height: 24),
              Text(
                'Precisamos do microfone.',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                'O FlyLang utiliza o microfone para avaliar sua pronúncia e conversação.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
          onPressed: () async {
  // Open app settings via platform channel
  const channel = MethodChannel('flylang/settings');
  await channel.invokeMethod('openSettings');
  
  // Verifica se o contexto ainda é válido antes de usar
  if (context.mounted) {
    context.pop();
  }
},
                icon: const Icon(Icons.settings),
                label: const Text('Abrir Configurações'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('Cancelar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SpeechUnavailableScreen extends StatelessWidget {
  final VoidCallback? onRetry;
  const SpeechUnavailableScreen({super.key, this.onRetry});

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
                Icons.hearing_disabled,
                size: 80,
                color: Colors.orange.shade300,
              ),
              const SizedBox(height: 24),
              Text(
                'Não foi possível utilizar o reconhecimento de voz.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                'Você pode tentar novamente.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 32),
              if (onRetry != null)
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tentar novamente'),
                ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/home'),
                child: const Text('Continuar mais tarde'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  final String? level;
  final String? language;
  final String? goal;
  final String? firstActivity;
  final VoidCallback? onStart;

  const WelcomeScreen({
    super.key,
    this.level,
    this.language,
    this.goal,
    this.firstActivity,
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
              Icon(Icons.auto_awesome, size: 80, color: Colors.amber.shade400),
              const SizedBox(height: 24),
              Text(
                'Seu plano está pronto!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              if (language != null) _infoRow(context, 'Idioma', language!),
              if (level != null) _infoRow(context, 'Nível', level!),
              if (goal != null) _infoRow(context, 'Meta', goal!),
              if (firstActivity != null)
                _infoRow(context, 'Primeira atividade', firstActivity!),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (onStart != null) {
                      onStart!();
                    } else {
                      context.go('/home');
                    }
                  },
                  child: const Text('Começar Agora'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(BuildContext context, String label, String value) {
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
