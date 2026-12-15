import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../activity_selection/providers/activity_selection_provider.dart';
import '../../recommendation/providers/recommendation_provider.dart';

class Ux020030Jornada2Tela2 extends ConsumerStatefulWidget {
  const Ux020030Jornada2Tela2({super.key});

  static const purple = Color(0xFF6737D6);
  static const purpleDark = Color(0xFF4920B8);

  @override
  ConsumerState<Ux020030Jornada2Tela2> createState() =>
      _Ux020030Jornada2Tela2State();
}

class _Ux020030Jornada2Tela2State
    extends ConsumerState<Ux020030Jornada2Tela2> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(recommendationProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final recommendationState = ref.watch(recommendationProvider);

    ref.listen<ActivitySelectionState>(activitySelectionProvider, (previous, next) {
      if (next.status == ActivitySelectionStatus.sessionReady &&
          next.sessionId != null &&
          context.mounted) {
        context.go('/ux-020-030-t2a');
      }
    });

    return Scaffold(
      backgroundColor: AppColors.grey_100,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _buildBody(context, recommendationState),
            ),
            const _JourneyBottomNav(),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    RecommendationState state,
  ) {
    switch (state.status) {
      case RecommendationStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case RecommendationStatus.error:
        return _buildError(context, state.error);
      case RecommendationStatus.loaded:
        final activityId = state.activityId;

        if (activityId == null || state.title == null) {
          return _buildEmpty(context);
        }

        return FutureBuilder<_JourneyPracticeContent>(
          future: _loadPracticeContent(
            activityId: activityId,
            recommendationTitle: state.title,
            recommendationReason: state.reason,
            recommendationMinutes: state.estimatedMinutes,
          ),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError || !snapshot.hasData) {
              return _buildActivityLoadError(
                context,
                snapshot.error?.toString(),
              );
            }

            return _buildContent(
              context,
              snapshot.data!,
              activityId,
            );
          },
        );
    }
  }

  Future<_JourneyPracticeContent> _loadPracticeContent({
    required String activityId,
    required String? recommendationTitle,
    required String? recommendationReason,
    required int? recommendationMinutes,
  }) async {
    final api = ref.read(apiClientProvider);

    // Recommendation/current deliberately returns only the recommendation
    // contract: activityId, title, reason and estimatedMinutes.
    // T2 needs the actual Activity content (description/topics) to explain
    // what the student is going to practice.
    final response = await api.get<Map<String, dynamic>>(
      '/activities/$activityId',
    );

    final data = response.data;
    if (data == null) {
      throw StateError('A atividade recomendada não foi encontrada.');
    }

    return _JourneyPracticeContent.fromActivity(
      data: data,
      fallbackTitle: recommendationTitle,
      fallbackReason: recommendationReason,
      fallbackMinutes: recommendationMinutes,
    );
  }

  Widget _buildActivityLoadError(BuildContext context, String? error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 42),
            const SizedBox(height: 12),
            const Text(
              'Não foi possível carregar o conteúdo da atividade.',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              error ?? 'Erro desconhecido.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMedium,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => setState(() {}),
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    _JourneyPracticeContent content,
    String activityId,
  ) {
    final selectionState = ref.watch(activitySelectionProvider);
    final isStarting =
        selectionState.status == ActivitySelectionStatus.creatingSession;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _DetailHeader(),
          const SizedBox(height: 14),
          _ActivityHero(content: content),
          const SizedBox(height: 14),
          _PracticeCard(content: content),
          const SizedBox(height: 12),
          const _IncludesCard(),
          const SizedBox(height: 14),
          if (selectionState.status == ActivitySelectionStatus.error) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                selectionState.error ?? 'Não foi possível iniciar a atividade.',
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                ),
              ),
            ),
          ],
          SizedBox(
            width: double.infinity,
            height: 46,
            child: FilledButton.icon(
              onPressed: isStarting
                  ? null
                  : () {
                      ref
                          .read(activitySelectionProvider.notifier)
                          .startActivity(activityId);
                    },
              icon: isStarting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.arrow_forward_rounded),
              label: Text(
                isStarting ? 'Preparando atividade...' : 'Começar atividade',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: Ux020030Jornada2Tela2.purple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, String? error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 42),
            const SizedBox(height: 12),
            Text(
              error ?? 'Não foi possível carregar a próxima atividade.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () =>
                  ref.read(recommendationProvider.notifier).load(),
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.school_outlined, size: 42),
            const SizedBox(height: 12),
            const Text(
              'Nenhuma próxima atividade foi definida.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'A próxima prática deve ser definida pelo backend de Recommendation.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () =>
                  ref.read(recommendationProvider.notifier).load(),
              child: const Text('Atualizar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  const _DetailHeader();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        onPressed: () => context.go('/ux-020-030-jornada-2-tela-1'),
        icon: const Icon(Icons.arrow_back_rounded),
        tooltip: 'Voltar',
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
      ),
      const Expanded(
        child: Center(
          child: Text(
            'Sua próxima ação',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            onPressed: () {},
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
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

class _ActivityHero extends StatelessWidget {
  const _ActivityHero({required this.content});

  final _JourneyPracticeContent content;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(18, 16, 0, 0),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [
          Ux020030Jornada2Tela2.purple,
          Ux020030Jornada2Tela2.purpleDark,
        ],
      ),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  content.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text(
                      'Objetivo',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        'Assunto: ${content.subject}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  content.objective,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 26),
                Row(
                  children: [
                    const Text(
                      'Recomendação',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      content.estimatedMinutes != null
                          ? '${content.estimatedMinutes} min'
                          : 'Tempo variável',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Stack(
          alignment: Alignment.bottomCenter,
          children: [
            const Padding(
              padding: EdgeInsets.only(right: 12, bottom: 18),
              child: Text('🧑🏻', style: TextStyle(fontSize: 92)),
            ),
            Container(
              width: 134,
              height: 58,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .10),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  bottomRight: Radius.circular(22),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _PracticeCard extends StatelessWidget {
  const _PracticeCard({required this.content});

  final _JourneyPracticeContent content;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.grey_200),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'O que você vai praticar',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textHigh,
          ),
        ),
        const SizedBox(height: 14),
        for (final bullet in content.bullets) ...[
          _Bullet(icon: bullet.icon, label: bullet.label),
          const SizedBox(height: 14),
        ],
      ],
    ),
  );
}

class _Bullet extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Bullet({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 20, color: Ux020030Jornada2Tela2.purple),
      const SizedBox(width: 14),
      Expanded(
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textMedium,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ],
  );
}

class _IncludesCard extends StatelessWidget {
  const _IncludesCard();

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.grey_200),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Esta atividade inclui',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textHigh,
          ),
        ),
        SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _Include(icon: Icons.forum_outlined, label: 'Conversa com IA'),
            _Include(icon: Icons.headphones_outlined, label: 'Escuta ativa'),
            _Include(icon: Icons.graphic_eq_rounded, label: 'Pronúncia'),
            _Include(
              icon: Icons.chat_bubble_outline_rounded,
              label: 'Feedback',
            ),
          ],
        ),
      ],
    ),
  );
}

class _Include extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Include({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 60,
    child: Column(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Ux020030Jornada2Tela2.purple.withValues(alpha: .08),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Ux020030Jornada2Tela2.purple, size: 20),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 8, color: AppColors.textMedium),
        ),
      ],
    ),
  );
}

class _JourneyBottomNav extends StatelessWidget {
  const _JourneyBottomNav();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: AppColors.grey_200)),
    ),
    child: SafeArea(
      top: false,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _JourneyNavItem(
            icon: Icons.home_rounded,
            label: 'Home',
            onTap: () => context.go('/home'),
          ),
          _JourneyNavItem(
            icon: Icons.menu_book_outlined,
            label: 'Learning',
            onTap: () => context.push('/activities'),
          ),
          _JourneyNavItem(
            icon: Icons.forum_outlined,
            label: 'Conversation',
            active: true,
          ),
          _JourneyNavItem(
            icon: Icons.bar_chart_rounded,
            label: 'Progress',
            onTap: () => context.push('/progress'),
          ),
        ],
      ),
    ),
  );
}

class _JourneyNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;
  const _JourneyNavItem({
    required this.icon,
    required this.label,
    this.active = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: Column(
        children: [
          Icon(
            icon,
            size: 20,
            color: active ? Ux020030Jornada2Tela2.purple : AppColors.textHigh,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              color: active
                  ? Ux020030Jornada2Tela2.purple
                  : AppColors.textMedium,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

class _JourneyPracticeContent {
  const _JourneyPracticeContent({
    required this.title,
    required this.subject,
    required this.objective,
    required this.bullets,
    required this.estimatedMinutes,
  });

  final String title;
  final String subject;
  final String objective;
  final List<_JourneyBullet> bullets;
  final int? estimatedMinutes;

  static _JourneyPracticeContent fromActivity({
    required Map<String, dynamic> data,
    required String? fallbackTitle,
    required String? fallbackReason,
    required int? fallbackMinutes,
  }) {
    final title = _readString(data['title']) ??
        fallbackTitle ??
        'Próxima prática';

    final subject = _readString(data['subject']) ??
        _readString(data['topic']) ??
        _readString(data['category']) ??
        title;

    final description = _readString(data['description']);
    final category = _readString(data['category']);
    final difficulty = _readString(data['difficulty']);

    final rawTopics = data['topics'];
    final topics = <String>[];

    if (rawTopics is List) {
      for (final rawTopic in rawTopics) {
        if (rawTopic is Map) {
          final topic = _readString(rawTopic['title']) ??
              _readString(rawTopic['name']) ??
              _readString(rawTopic['description']);
          if (topic != null && topic.isNotEmpty) {
            topics.add(topic);
          }
        } else if (rawTopic != null) {
          final topic = rawTopic.toString().trim();
          if (topic.isNotEmpty) topics.add(topic);
        }
      }
    }

    final bullets = <_JourneyBullet>[];

    // The actual lesson/activity topics take precedence over generic
    // presentation copy. This is what was lost when T2 was changed to use
    // only Recommendation.reason.
    for (var index = 0; index < topics.length && index < 4; index++) {
      bullets.add(
        _JourneyBullet(
          icon: _topicIcon(index),
          label: topics[index],
        ),
      );
    }

    if (bullets.isEmpty) {
      bullets.addAll([
        const _JourneyBullet(
          icon: Icons.chat_bubble_outline_rounded,
          label: 'Praticar comunicação no contexto da atividade',
        ),
        const _JourneyBullet(
          icon: Icons.question_answer_outlined,
          label: 'Fazer perguntas e responder com naturalidade',
        ),
        const _JourneyBullet(
          icon: Icons.headphones_outlined,
          label: 'Desenvolver compreensão durante a prática',
        ),
        const _JourneyBullet(
          icon: Icons.bookmark_border_rounded,
          label: 'Consolidar vocabulário relevante para o objetivo',
        ),
      ]);
    }

    final metadata = <String>[
      ?category,
      ?difficulty,
    ];

    final objective = description ??
        fallbackReason ??
        (metadata.isNotEmpty
            ? 'Praticar esta atividade de ${metadata.join(' · ')}.'
            : 'Praticar de acordo com a recomendação atual.');

    return _JourneyPracticeContent(
      title: title,
      subject: subject,
      objective: objective,
      bullets: bullets,
      estimatedMinutes:
          _readInt(data['estimatedMinutes']) ?? fallbackMinutes,
    );
  }

  static String? _readString(dynamic value) {
    if (value == null) return null;
    final result = value.toString().trim();
    return result.isEmpty ? null : result;
  }

  static int? _readInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  static IconData _topicIcon(int index) {
    const icons = [
      Icons.chat_bubble_outline_rounded,
      Icons.explore_outlined,
      Icons.question_answer_outlined,
      Icons.bookmark_border_rounded,
    ];
    return icons[index % icons.length];
  }
}

class _JourneyBullet {
  const _JourneyBullet({required this.icon, required this.label});

  final IconData icon;
  final String label;
}
