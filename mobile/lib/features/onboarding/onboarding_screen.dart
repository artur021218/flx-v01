import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mobile/core/providers/core_providers.dart';
import 'package:mobile/features/onboarding/onboarding_provider.dart';
import 'package:mobile/features/onboarding/steps/availability_step.dart';
import 'package:mobile/features/onboarding/steps/avatar_selection_step.dart';
import 'package:mobile/features/onboarding/steps/interests_step.dart';
import 'package:mobile/features/onboarding/steps/language_variant_step.dart';
import 'package:mobile/features/onboarding/steps/level_step.dart';
import 'package:mobile/features/onboarding/steps/objective_step.dart';
import 'package:mobile/features/onboarding/steps/summary_step.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.initialStep});

  /// Índice de retomada (`?step=avatar` / `?step=summary`) ao voltar de um
  /// detour externo (/learning-profile, /mic-test).
  final String? initialStep;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final PageController _pageController;
  late int _currentPage;

  // Sequência interna do onboarding (Tela 1 → 10). Os detours externos
  // (/learning-profile e /mic-test) NÃO fazem parte do PageView.
  // Tela 1 = idioma + variante (nativo e alvo) consolidados em UMA etapa.
  final _steps = const [
    LanguageVariantStep(),
    ObjectiveStep(),
    LevelStep(),
    InterestsStep(),
    AvailabilityStep(),
    AvatarSelectionStep(),
    SummaryStep(),
  ];

  @override
  void initState() {
    super.initState();
    _currentPage = _stepIndex(widget.initialStep);
    _pageController = PageController(initialPage: _currentPage);
    Future.microtask(() => ref.read(onboardingProvider.notifier).load());
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Mapeia o parâmetro `?step=` para o índice de retomada dentro de [_steps].
  int _stepIndex(String? step) {
    final index = _steps.indexWhere((s) {
      // 'native'/'target' (legado) e 'language' → nova Tela única idioma+variante.
      if ((step == 'native' || step == 'target' || step == 'language') &&
          s is LanguageVariantStep) {
        return true;
      }
      if (step == 'objective' && s is ObjectiveStep) return true;
      if (step == 'level' && s is LevelStep) return true;
      if (step == 'interests' && s is InterestsStep) return true;
      if (step == 'availability' && s is AvailabilityStep) return true;
      if (step == 'avatar' && s is AvatarSelectionStep) return true;
      if (step == 'summary' && s is SummaryStep) return true;
      return false;
    });
    return index < 0 ? 0 : index;
  }

  // Validação por etapa: impede avançar sem o conteúdo obrigatório.
  bool _isStepValid(int page) {
    final state = ref.read(onboardingProvider);
    final step = _steps[page];
    if (step is LanguageVariantStep) {
      return state.nativeLanguage != null &&
          state.nativeVariant != null &&
          state.targetLanguage != null &&
          state.targetVariant != null;
    }
    if (step is ObjectiveStep) return state.objective != null;
    if (step is LevelStep) return state.level != null;
    if (step is InterestsStep) return state.interests.isNotEmpty;
    if (step is AvailabilityStep) return state.availability != null;
    // Avatar e Summary: sempre habilitados (a submissão final valida e reporta erro).
    return true;
  }

  // Resolução page-aware do CTA inferior (garante o fluxo congelado).
  void _advance() {
    final step = _steps[_currentPage];
    // Disponibilidade (07) → Learning Profile (08).
    if (step is AvailabilityStep) {
      context.go('/learning-profile');
      return;
    }
    // Avatar (09) → Mic Test (10).
    if (step is AvatarSelectionStep) {
      context.go('/mic-test');
      return;
    }
    // Summary (11) → conclusão final → Home (12).
    if (step is SummaryStep) {
      _finishOnboarding();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeIn,
    );
  }

  Future<void> _finishOnboarding() async {
    final saved = await ref.read(onboardingProvider.notifier).submit();
    if (!mounted) return;

    if (!saved) {
      final message = ref.read(onboardingProvider).error;
      if (message != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
      return;
    }

    await ref.read(localStorageServiceProvider).setOnboardingCompleted();
    if (!mounted) return;
    context.go('/home');
  }

  /// Conteúdo do CTA inferior, page-aware. Na Tela 1 (idiomas) o rótulo é
  /// "Continuar" com seta à direita, conforme o design de referência. Nas
  /// demais etapas mantém o rótulo "Próximo" (e "Continuar" na última).
  Widget _ctaChild(bool submitting, bool lastStep) {
    if (submitting) {
      return const SizedBox.square(
        dimension: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    if (_steps[_currentPage] is LanguageVariantStep) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Continuar'),
          const SizedBox(width: 8),
          Icon(
            Icons.arrow_forward,
            size: 20,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ],
      );
    }
    return Text(lastStep ? 'Continuar' : 'Próximo');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onboardingState = ref.watch(onboardingProvider);

    if (onboardingState.isLoading ||
        !onboardingState.isLoaded && onboardingState.error == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!onboardingState.isLoaded && onboardingState.error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(onboardingState.error!),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => ref.read(onboardingProvider.notifier).load(),
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    final isStepValid = _isStepValid(_currentPage);
    final isLastStep = _currentPage == _steps.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                // A ordem do fluxo é controlada exclusivamente pelo CTA
                // (não permite gesto que pulo detours / etapas).
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _steps.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  return _steps[index];
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Barra de etapas (círculos de progresso) removida na Tela de
                  // idiomas consolidada (referência UX): só aparece nas etapas seguintes.
                  if (_steps[_currentPage] is! LanguageVariantStep)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _steps.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 8,
                          width: _currentPage == index ? 24 : 8,
                          decoration: BoxDecoration(
                            color: _currentPage == index
                                ? theme.colorScheme.primary
                                : theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      // Desabilita somente se a etapa atual não estiver válida.
                      onPressed: !isStepValid || onboardingState.isSubmitting
                          ? null
                          : _advance,
                      child: _ctaChild(
                        onboardingState.isSubmitting,
                        isLastStep,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Regra global: ninguna etapa obligatória de elección puede cruzar
                  // vacía vía "Pular". O botón permanece solo na etapa Avatar (cosmética).
                  if (_steps[_currentPage] is AvatarSelectionStep)
                    TextButton(onPressed: _advance, child: const Text('Pular')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
