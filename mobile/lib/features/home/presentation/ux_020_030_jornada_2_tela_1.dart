import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/learning_duration_formatter.dart';
import '../../learning/models/current_lesson.dart';
import '../../learning/providers/course_provider.dart';
import '../../profile/providers/profile_provider.dart';
import '../../goals/providers/goals_provider.dart';
import '../../progress/providers/progress_provider.dart';
import '../../recommendation/providers/recommendation_provider.dart';
import '../../runtime/providers/runtime_provider.dart';
import '../../auth/presentation/providers/auth_provider.dart';

/// Saudação derivada do horário local do estudante (valor de apresentação,
/// nunca persistido). Regra: manhã < 12h, tarde 12h–17h, noite 18h+.
String greetingForHour(int hour) {
  if (hour < 12) return 'Good morning';
  if (hour < 18) return 'Good afternoon';
  return 'Good evening';
}

/// Functional Home for UX-020-030 Jornada 2, Screen 1.
///
/// Read-only orchestration screen: it consumes the existing Profile, Progress,
/// Learning and Recommendation providers. It never fabricates data and never
/// talks to AI/vendor SDKs directly.
class Ux020030Jornada2Tela1 extends ConsumerStatefulWidget {
  const Ux020030Jornada2Tela1({super.key});

  static const purple = Color(0xFF6737D6);
  static const purpleDark = Color(0xFF4920B8);

  @override
  ConsumerState<Ux020030Jornada2Tela1> createState() =>
      _Ux020030Jornada2Tela1State();
}

class _Ux020030Jornada2Tela1State extends ConsumerState<Ux020030Jornada2Tela1> {
  @override
  void initState() {
    super.initState();
    // Load the read-only data sources when entering the Home.
    Future.microtask(() {
      ref.read(progressProvider.notifier).load();
      ref.read(goalsProvider.notifier).load();
      ref.read(recommendationProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);
    final progress = ref.watch(progressProvider);
    final lessonAsync = ref.watch(currentLessonProvider);
    final recommendation = ref.watch(recommendationProvider);

    final profile = profileAsync.valueOrNull;
    final goals = ref.watch(goalsProvider);
    final isProfileLoading = profileAsync.isLoading;
    final isProgressLoading = progress.status == ProgressStatus.loading;
    final isGoalsLoading = goals.status == GoalsStatus.loading;
    final isLessonLoading = lessonAsync.isLoading;
    final isRecommendationLoading =
        recommendation.status == RecommendationStatus.loading;

    // CTA do Home: quando o Runtime existente cria a sessão real, navega para
    // ela. A decisão de próxima atividade permanece no backend/runtime.
    ref.listen<RuntimeState>(runtimeProvider, (_, state) {
      if (state.sessionId != null &&
          state.status != RuntimeStatus.creatingSession &&
          state.status != RuntimeStatus.error) {
        context.go('/runtime/${state.sessionId}');
      }
    });

    return Scaffold(
      backgroundColor: AppColors.grey_100,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 184),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _TopBar(),
                  const SizedBox(height: 18),
                  _GreetingHeader(
                    firstName: profile?.firstName,
                    streak: progress.streak,
                    isLoading: isProfileLoading || isProgressLoading,
                    hasError: profileAsync.hasError,
                    hasStreakError: progress.status == ProgressStatus.error,
                  ),
                  const SizedBox(height: 20),
                  const _SectionLabel(title: 'Sua próxima ação'),
                  const SizedBox(height: 8),
                  _HeroCard(
                    lesson: lessonAsync.valueOrNull,
                    recommendation: recommendation,
                    onStart: () => context.go('/ux-020-030-jornada-2-tela-2'),
                    onRetryRecommendation: () =>
                        ref.read(recommendationProvider.notifier).load(),
                    isLessonLoading: isLessonLoading,
                    isRecommendationLoading: isRecommendationLoading,
                  ),
                  const SizedBox(height: 22),
                  _TodayProgress(
                    exerciseSecondsToday: progress.exerciseSecondsToday,
                    dailyGoal: goals.data?.dailyMinutes ?? 0,
                    isLoading: isProgressLoading || isGoalsLoading,
                    hasError:
                        progress.status == ProgressStatus.error ||
                        goals.status == GoalsStatus.error,
                    onRetry: () {
                      ref.read(progressProvider.notifier).load();
                      ref.read(goalsProvider.notifier).load();
                    },
                  ),
                  const SizedBox(height: 22),
                  _CompetenciesSection(
                    competencies: progress.competencies,
                    isLoading: isProgressLoading,
                    hasError: progress.status == ProgressStatus.error,
                    onRetry: () => ref.read(progressProvider.notifier).load(),
                  ),
                  const SizedBox(height: 22),
                  _AiTipCard(
                    tip: recommendation.status == RecommendationStatus.loaded
                        ? recommendation.reason
                        : null,
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: _BottomArea(
                // Logout real via o mecanismo de autenticação existente: revoga a
                // sessão (POST /auth/logout + limpeza de tokens) e SÓ depois navega.
                onLogout: () async {
                  await ref.read(authProvider.notifier).logout();
                  if (context.mounted) context.go('/login');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Menu (3 tracinhos): "Rever Resumo" abre a etapa de resumo do
        // onboarding (última tela), onde o aluno confere as escolhas salvas.
        PopupMenuButton<String>(
          icon: const Icon(Icons.menu_rounded),
          tooltip: 'Abrir menu',
          padding: EdgeInsets.zero,
          onSelected: (value) {
            if (value == 'review_summary') {
              context.go('/onboarding?step=summary');
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'review_summary',
              child: Row(
                children: [
                  Icon(Icons.receipt_long_outlined),
                  SizedBox(width: 10),
                  Text('Rever Resumo'),
                ],
              ),
            ),
          ],
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Você não tem novas notificações'),
                ),
              ),
              icon: const Icon(Icons.notifications_none_rounded),
              tooltip: 'Notificações',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            Positioned(
              right: 1,
              top: 1,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.error,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.grey_100, width: 1.5),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  final String? firstName;
  final int streak;
  final bool isLoading;
  final bool hasError;
  final bool hasStreakError;

  const _GreetingHeader({
    required this.firstName,
    required this.streak,
    required this.isLoading,
    required this.hasError,
    required this.hasStreakError,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final showFallback = isLoading || hasError;
    final name = (firstName == null || firstName!.isEmpty)
        ? 'estudante'
        : firstName!;
    final greeting = greetingForHour(DateTime.now().hour);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                showFallback ? '$greeting! 👋' : '$greeting, $name! 👋',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Que bom ver você de volta!',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textMedium,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '🔥 ${isLoading || hasStreakError ? '-' : streak}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            const Text(
              'dias seguidos',
              style: TextStyle(fontSize: 10, color: AppColors.textMedium),
            ),
          ],
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;
  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: Theme.of(context).textTheme.titleSmall?.copyWith(
      color: AppColors.textHigh,
      fontWeight: FontWeight.w700,
    ),
  );
}

class _HeroCard extends StatelessWidget {
  final VoidCallback onStart;
  final CurrentLesson? lesson;
  final RecommendationState recommendation;
  final VoidCallback onRetryRecommendation;
  final bool isLessonLoading;
  final bool isRecommendationLoading;

  const _HeroCard({
    required this.onStart,
    required this.lesson,
    required this.recommendation,
    required this.onRetryRecommendation,
    required this.isLessonLoading,
    required this.isRecommendationLoading,
  });

  String? get _title {
    if (recommendation.status == RecommendationStatus.loaded &&
        recommendation.title != null) {
      return recommendation.title;
    }
    return lesson?.title;
  }

  String? get _subtitle {
    if (recommendation.status == RecommendationStatus.loaded &&
        recommendation.reason != null) {
      return recommendation.reason;
    }
    if (lesson != null) {
      final unit = lesson!.unitNumber;
      final lessonNumber = lesson!.lessonNumber;
      return 'Unidade $unit · Lição $lessonNumber';
    }
    return null;
  }

  bool get _hasContent =>
      (recommendation.status == RecommendationStatus.loaded &&
          recommendation.title != null) ||
      lesson != null;

  /// Recommendation carregada sem activityId (backend devolva activityId:null
  /// quando não hay activity compatível). A Home mostra estado "sem activity
  /// disponível": NUNCA oferece CTA nem navega a T2 com id inexistente.
  bool get _recommendedMissingActivity =>
      recommendation.status == RecommendationStatus.loaded &&
      recommendation.activityId == null;

  bool get _isError =>
      recommendation.status == RecommendationStatus.error && lesson == null;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final title = _title;
    final subtitle = _subtitle;
    final showLoading =
        isRecommendationLoading || (isLessonLoading && lesson == null);
    final showError = _isError;
    return Container(
      height: 140,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [
            Ux020030Jornada2Tela1.purple,
            Ux020030Jornada2Tela1.purpleDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -25,
            top: -35,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 96, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showLoading)
                  const Expanded(
                    child: Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  )
                else if (showError)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Não foi possível carregar sua próxima atividade.',
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: onRetryRecommendation,
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: const Text('Tentar novamente'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ],
                    ),
                  )
                else if (_recommendedMissingActivity)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Estamos preparando sua próxima atividade',
                          style: textTheme.titleSmall?.copyWith(
                            color: Colors.white,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Ainda não temos uma atividade disponível para o seu perfil. Novos conteúdos serão adicionados em breve.',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: .86),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  )
                else if (!_hasContent)
                  Expanded(
                    child: Text(
                      'Nenhuma atividade pendente. Volte em breve! 🎉',
                      style: textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                  )
                else ...[
                  Expanded(
                    child: Text(
                      title ?? 'Próxima atividade',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: .86),
                        height: 1.3,
                      ),
                    ),
                  const Spacer(),
                  SizedBox(
                    height: 32,
                    child: ElevatedButton.icon(
                      onPressed: onStart,
                      icon: const Icon(Icons.arrow_forward_rounded, size: 15),
                      label: const Text('Começar agora'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Ux020030Jornada2Tela1.purpleDark,
                        padding: const EdgeInsets.symmetric(horizontal: 11),
                        textStyle: textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Positioned(right: 6, bottom: -2, child: _HeroAvatar()),
        ],
      ),
    );
  }
}

class _HeroAvatar extends StatelessWidget {
  const _HeroAvatar();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84,
      height: 96,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            width: 64,
            height: 66,
            decoration: const BoxDecoration(
              color: Color(0xFF5C2DC9),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(32),
                bottom: Radius.circular(14),
              ),
            ),
          ),
          const Positioned(
            top: 3,
            child: Text('👩🏻‍💼', style: TextStyle(fontSize: 52)),
          ),
          const Positioned(
            right: 1,
            bottom: 24,
            child: Text('👋', style: TextStyle(fontSize: 24)),
          ),
        ],
      ),
    );
  }
}

class _TodayProgress extends StatelessWidget {
  final int exerciseSecondsToday;
  final int dailyGoal;
  final bool isLoading;
  final bool hasError;
  final VoidCallback onRetry;

  const _TodayProgress({
    required this.exerciseSecondsToday,
    required this.dailyGoal,
    required this.isLoading,
    required this.hasError,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    // Apresentação da métrica de tempo de aprendizagem hoje, sempre segundos.
    // dailyGoal é em minutos (contrato legado); aqui convertemos para a base
    // comum (minutos arredondados para baixo) apenas para a fração de progresso.
    final exerciseMinutes = exerciseSecondsToday ~/ 60;
    final progressFraction = dailyGoal > 0
        ? (exerciseMinutes / dailyGoal).clamp(0.0, 1.0)
        : 0.0;
    final remaining = dailyGoal - exerciseMinutes;
    final remainingText = remaining > 0
        ? 'Faltam $remaining min para\nsua meta diária'
        : '🎉 Meta diária atingida! Treine mais um pouco e aproveite seu potencial!';

    if (isLoading) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel(title: 'Progresso de hoje'),
          SizedBox(height: 10),
          LinearProgressIndicator(
            minHeight: 7,
            backgroundColor: AppColors.grey_200,
            color: Ux020030Jornada2Tela1.purple,
          ),
        ],
      );
    }

    if (hasError) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel(title: 'Progresso de hoje'),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Não foi possível carregar seu progresso.',
                  style: TextStyle(fontSize: 11, color: AppColors.textMedium),
                ),
              ),
              TextButton(
                onPressed: onRetry,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const _SectionLabel(title: 'Progresso de hoje'),
            Text(
              'Meta: $dailyGoal min',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            SizedBox(
              width: 74,
              height: 74,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 70,
                    height: 70,
                    child: CircularProgressIndicator(
                      value: progressFraction,
                      strokeWidth: 6,
                      backgroundColor: Ux020030Jornada2Tela1.purple.withValues(
                        alpha: .12,
                      ),
                      color: Ux020030Jornada2Tela1.purple,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formatLearningDuration(exerciseSecondsToday),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      value: progressFraction,
                      minHeight: 7,
                      color: Ux020030Jornada2Tela1.purple,
                      backgroundColor: Ux020030Jornada2Tela1.purple.withValues(
                        alpha: .12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    remainingText,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMedium,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            const Icon(
              Icons.card_giftcard_rounded,
              color: Ux020030Jornada2Tela1.purple,
              size: 29,
            ),
          ],
        ),
      ],
    );
  }
}

class _CompetenciesSection extends StatelessWidget {
  final List<Map<String, dynamic>> competencies;
  final bool isLoading;
  final bool hasError;
  final VoidCallback onRetry;

  const _CompetenciesSection({
    required this.competencies,
    required this.isLoading,
    required this.hasError,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel(title: 'Suas competências'),
          SizedBox(height: 10),
          LinearProgressIndicator(
            minHeight: 7,
            backgroundColor: AppColors.grey_200,
            color: Ux020030Jornada2Tela1.purple,
          ),
        ],
      );
    }

    if (hasError) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel(title: 'Suas competências'),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Não foi possível carregar suas competências.',
                  style: TextStyle(fontSize: 11, color: AppColors.textMedium),
                ),
              ),
              TextButton(
                onPressed: onRetry,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ],
      );
    }

    if (competencies.isEmpty) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel(title: 'Suas competências'),
          SizedBox(height: 10),
          Text(
            'Você ainda não possui competências registradas.',
            style: TextStyle(fontSize: 11, color: AppColors.textMedium),
          ),
        ],
      );
    }

    // Mostra até 3 competências com maior score (dado real do backend).
    final top =
        (competencies.toList()..sort(
              (a, b) =>
                  ((b['score'] as num?)?.toInt() ?? 0) -
                  ((a['score'] as num?)?.toInt() ?? 0),
            ))
            .take(3)
            .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [_SectionLabel(title: 'Suas competências')],
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            for (var i = 0; i < top.length; i++) ...[
              Expanded(
                child: _CompetencyCard(
                  name: _competencyLabel(top[i]['id'] as String?),
                  value: (top[i]['score'] as num?)?.toInt() ?? 0,
                ),
              ),
              if (i < top.length - 1) const SizedBox(width: 8),
            ],
          ],
        ),
      ],
    );
  }

  static String _competencyLabel(String? id) => switch (id) {
    'Speaking' => 'Conversação',
    'Listening' => 'Compreensão',
    'Vocabulary' => 'Vocabulário',
    'Grammar' => 'Gramática',
    'Pronunciation' => 'Pronúncia',
    _ => id ?? 'Competência',
  };
}

class _CompetencyCard extends StatelessWidget {
  final String name;
  final int value;

  const _CompetencyCard({required this.name, required this.value});

  @override
  Widget build(BuildContext context) {
    final color = Ux020030Jornada2Tela1.purple;
    final clamped = (value / 100).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 10, 9, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.grey_200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          Text(
            'score $value',
            style: const TextStyle(fontSize: 9, color: AppColors.textMedium),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: clamped,
              minHeight: 4,
              color: color,
              backgroundColor: color.withValues(alpha: .12),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$value%',
            style: TextStyle(
              fontSize: 9,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _AiTipCard extends StatelessWidget {
  final String? tip;
  const _AiTipCard({this.tip});

  @override
  Widget build(BuildContext context) {
    if (tip == null || tip!.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 11, 8, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.grey_200),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.auto_awesome_rounded,
            color: Ux020030Jornada2Tela1.purple,
            size: 23,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Recomendação para você',
                  style: TextStyle(
                    color: Ux020030Jornada2Tela1.purple,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tip!,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textMedium,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
          const Text('🤖', style: TextStyle(fontSize: 42)),
        ],
      ),
    );
  }
}

class _BottomArea extends StatelessWidget {
  final VoidCallback onLogout;
  const _BottomArea({required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      decoration: BoxDecoration(
        color: AppColors.grey_100,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .08),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.grey_200),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(
              label: 'Learning',
              icon: Icons.menu_book_outlined,
              // push preserva a origem: o aluno volta com back à Home.
              onTap: () => context.push('/activities'),
              active: false,
            ),
            _NavItem(
              label: 'Conversation',
              icon: Icons.forum_outlined,
              onTap: () => context.push('/ux-020-030-jornada-2-tela-2'),
              active: false,
            ),
            _NavItem(
              label: 'Progress',
              icon: Icons.bar_chart_rounded,
              onTap: () => context.push('/progress'),
              active: false,
            ),
            _NavItem(
              label: 'Logout',
              icon: Icons.logout_rounded,
              onTap: onLogout,
              active: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback? onTap;
  const _NavItem({
    required this.label,
    required this.icon,
    this.active = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: active ? Ux020030Jornada2Tela1.purple : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: active ? Colors.white : AppColors.textHigh,
            size: 20,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : AppColors.textMedium,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return tile;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: tile,
    );
  }
}

/// Temporary destination required by the UI mockup sprint.
class Ux020030Jornada2Tela2Placeholder extends StatelessWidget {
  const Ux020030Jornada2Tela2Placeholder({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Jornada 2 · Tela 2')),
    body: Center(
      child: FilledButton.icon(
        onPressed: () => context.go('/ux-020-040-jornada-2-tela-2'),
        icon: const Icon(Icons.arrow_back_rounded),
        label: const Text('Voltar para a Tela 1'),
      ),
    ),
  );
}
