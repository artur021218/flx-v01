import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../learning_profile/learning_profile_labels.dart';
import '../learning_profile/learning_profile_provider.dart';

/// Tela final do pós-cadastro (Imagem 4 do protótipo).
///
/// "Tudo pronto" — resumo real dos dados salvos em `fl_learning_profile`
/// via `learningProfileProvider`.
class ReadyScreen extends ConsumerWidget {
  const ReadyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(learningProfileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tudo pronto')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.check_circle,
                  size: 72,
                  color: Colors.green,
                ),
                const SizedBox(height: 16),
                Text(
                  'Tudo pronto! 🎉',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Seu perfil de aprendizagem foi salvo. '
                  'Você está pronto para começar.',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SummaryRow(
                          label: 'Estilo de aprendizado',
                          value: learningStyleLabel(
                            state.learningStyle ?? '-',
                          ),
                        ),
                        const Divider(height: 24),
                        _SummaryRow(
                          label: 'Como prefere interagir',
                          value: interactionStyleLabel(
                            state.interactionStyle ?? '-',
                          ),
                        ),
                        const Divider(height: 24),
                        _SummaryRow(
                          label: 'Feedback',
                          value: feedbackStyleLabel(
                            state.feedbackStyle ?? '-',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: () => context.go('/home'),
                  child: const Text('Ir para a Home'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}