import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'learning_profile_labels.dart';
import 'learning_profile_provider.dart';

/// Fundos distintos por grupo (mesma família azul, intensidade crescente).
const Color _group1Bg = Color(0xFFEAF2FF);
const Color _group2Bg = Color(0xFFD5E5FF);
const Color _group3Bg = Color(0xFFBDD5FF);

/// Fluxo UX-020 de Preferências — Learning Profile (sequência pós-cadastro).
///
/// Coleta as 3 seções do protótipo e persiste em `fl_learning_profile` via
/// `learningProfileProvider` (`PUT /profile/learning`). Após salvar, navega
/// para `/mic-test` (teste de microfone).
class LearningProfileScreen extends ConsumerStatefulWidget {
  const LearningProfileScreen({super.key});

  @override
  ConsumerState<LearningProfileScreen> createState() =>
      _LearningProfileScreenState();
}

class _LearningProfileScreenState extends ConsumerState<LearningProfileScreen> {
  String _learningStyle = 'conversation';
  String _interactionStyle = 'balanced';
  String _communicationStyle = 'all';
  bool _didHydrateFromState = false;

  /// Espaço entre os cards de opção no grid 2×2 de cada seção.
  static const double _optionGap = 8;

  Future<void> _submit() async {
    await ref
        .read(learningProfileProvider.notifier)
        .submit(
          learningStyle: _learningStyle,
          interactionStyle: _interactionStyle,
          feedbackStyle: 'encouraging',
          communicationStyle: _communicationStyle,
        );
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(learningProfileProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final secondary = theme.colorScheme.secondary;
    final tertiary = theme.colorScheme.tertiary;
    final state = ref.watch(learningProfileProvider);

    if (!_didHydrateFromState) {
      final persistedLearningStyle = state.learningStyle;
      final persistedInteractionStyle = state.interactionStyle;
      final persistedCommunicationStyle = state.communicationStyle;

      if (persistedLearningStyle != null ||
          persistedInteractionStyle != null ||
          persistedCommunicationStyle != null) {
        _learningStyle = persistedLearningStyle ?? _learningStyle;
        _interactionStyle = persistedInteractionStyle ?? _interactionStyle;
        _communicationStyle =
            persistedCommunicationStyle ?? _communicationStyle;
        _didHydrateFromState = true;
      }
    }

    ref.listen<LearningProfileState>(learningProfileProvider, (_, state) {
      if (state.status == LearningProfileStatus.success) {
        // Retorna ao onboarding no passo do Avatar (09).
        context.go('/onboarding?step=avatar');
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Perfil de Aprendizagem',
          style:
              theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.onPrimary,
              ) ??
              const TextStyle(
                color: Color(0xFF0052FF),
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Como você prefere aprender?',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              'Isso nos ajuda a personalizar suas aulas.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),

            // ── Seção 1: Estilo de aprendizado ──────────────────────────────
            Row(
              children: [
                Container(
                  width: 4,
                  height: 18,
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Estilo de aprendizado',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 8),
            RadioGroup<String>(
              groupValue: _learningStyle,
              onChanged: (v) => setState(() => _learningStyle = v!),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _radioOption(
                          value: 'conversation',
                          label: 'Falando',
                          groupValue: _learningStyle,
                          onChanged: (v) => setState(() => _learningStyle = v!),
                          accentColor: primary,
                          backgroundColor: _group1Bg,
                        ),
                      ),
                      const SizedBox(width: _optionGap),
                      Expanded(
                        child: _radioOption(
                          value: 'visual',
                          label: 'Com imagens e vídeos',
                          groupValue: _learningStyle,
                          onChanged: (v) => setState(() => _learningStyle = v!),
                          accentColor: primary,
                          backgroundColor: _group1Bg,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: _optionGap),
                  Row(
                    children: [
                      Expanded(
                        child: _radioOption(
                          value: 'reading',
                          label: 'Textos e exercícios',
                          groupValue: _learningStyle,
                          onChanged: (v) => setState(() => _learningStyle = v!),
                          accentColor: primary,
                          backgroundColor: _group1Bg,
                        ),
                      ),
                      const SizedBox(width: _optionGap),
                      Expanded(
                        child: _radioOption(
                          value: 'auditory',
                          label: 'Ouvindo e repetindo',
                          groupValue: _learningStyle,
                          onChanged: (v) => setState(() => _learningStyle = v!),
                          accentColor: primary,
                          backgroundColor: _group1Bg,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Seção 2: Como prefere interagir? ────────────────────────────
            Row(
              children: [
                Container(
                  width: 4,
                  height: 18,
                  decoration: BoxDecoration(
                    color: secondary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Como prefere interagir?',
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            RadioGroup<String>(
              groupValue: _interactionStyle,
              onChanged: (v) => setState(() => _interactionStyle = v!),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _radioOption(
                          value: 'passive',
                          label: interactionStyleLabel('passive'),
                          groupValue: _interactionStyle,
                          onChanged: (v) =>
                              setState(() => _interactionStyle = v!),
                          accentColor: primary,
                          backgroundColor: _group2Bg,
                        ),
                      ),
                      const SizedBox(width: _optionGap),
                      Expanded(
                        child: _radioOption(
                          value: 'active',
                          label: interactionStyleLabel('active'),
                          groupValue: _interactionStyle,
                          onChanged: (v) =>
                              setState(() => _interactionStyle = v!),
                          accentColor: primary,
                          backgroundColor: _group2Bg,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: _optionGap),
                  Row(
                    children: [
                      Expanded(
                        child: _radioOption(
                          value: 'balanced',
                          label: interactionStyleLabel('balanced'),
                          groupValue: _interactionStyle,
                          onChanged: (v) =>
                              setState(() => _interactionStyle = v!),
                          accentColor: primary,
                          backgroundColor: _group2Bg,
                        ),
                      ),
                      const SizedBox(width: _optionGap),
                      Expanded(
                        child: _radioOption(
                          value: 'immersive',
                          label: interactionStyleLabel('immersive'),
                          groupValue: _interactionStyle,
                          onChanged: (v) =>
                              setState(() => _interactionStyle = v!),
                          accentColor: primary,
                          backgroundColor: _group2Bg,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Seção 3: Como prefere que o FlyLang se comunique? ────────────
            Row(
              children: [
                Container(
                  width: 4,
                  height: 18,
                  decoration: BoxDecoration(
                    color: tertiary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Como prefere que o FlyLang se comunique?',
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            RadioGroup<String>(
              groupValue: _communicationStyle,
              onChanged: (v) => setState(() => _communicationStyle = v!),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _radioOption(
                          value: 'chat',
                          label: _communicationLabel('chat'),
                          groupValue: _communicationStyle,
                          onChanged: (v) =>
                              setState(() => _communicationStyle = v!),
                          accentColor: tertiary,
                          backgroundColor: _group3Bg,
                        ),
                      ),
                      const SizedBox(width: _optionGap),
                      Expanded(
                        child: _radioOption(
                          value: 'audio',
                          label: _communicationLabel('audio'),
                          groupValue: _communicationStyle,
                          onChanged: (v) =>
                              setState(() => _communicationStyle = v!),
                          accentColor: tertiary,
                          backgroundColor: _group3Bg,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: _optionGap),
                  Row(
                    children: [
                      Expanded(
                        child: _radioOption(
                          value: 'visual',
                          label: _communicationLabel('visual'),
                          groupValue: _communicationStyle,
                          onChanged: (v) =>
                              setState(() => _communicationStyle = v!),
                          accentColor: tertiary,
                          backgroundColor: _group3Bg,
                        ),
                      ),
                      const SizedBox(width: _optionGap),
                      Expanded(
                        child: _radioOption(
                          value: 'all',
                          label: _communicationLabel('all'),
                          groupValue: _communicationStyle,
                          onChanged: (v) =>
                              setState(() => _communicationStyle = v!),
                          accentColor: tertiary,
                          backgroundColor: _group3Bg,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (state.error != null) ...[
              Text(
                state.error!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
              const SizedBox(height: 8),
            ],
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: state.isLoading ? null : _submit,
                child: state.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Continuar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _radioOption({
    required String value,
    required String label,
    required String groupValue,
    required ValueChanged<String?> onChanged,
    Color? accentColor,
    Color? backgroundColor,
  }) {
    final theme = Theme.of(context);
    final effectiveAccent = accentColor ?? theme.colorScheme.primary;
    final isSelected = value == groupValue;
    return Material(
      // Fundo do grupo é fixo: independe da seleção.
      color: backgroundColor ?? Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? effectiveAccent : theme.colorScheme.outline,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onChanged(value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              Radio<String>(
                value: value,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                fillColor: isSelected
                    ? WidgetStateProperty.all(effectiveAccent)
                    : null,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                    color: isSelected
                        ? theme.colorScheme.onSurface
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _communicationLabel(String mode) {
    switch (mode) {
      case 'chat':
        return 'Com mensagens de texto (chat)';
      case 'audio':
        return 'Com áudio e comandos de voz';
      case 'visual':
        return 'Com imagens, cards e exemplos visuais';
      case 'all':
        return 'Uma mistura de tudo';
      default:
        return mode;
    }
  }
}
