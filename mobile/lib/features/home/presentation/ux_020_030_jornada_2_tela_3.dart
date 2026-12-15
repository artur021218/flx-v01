import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../activity_selection/providers/activity_selection_provider.dart';
import '../../assessment/providers/assessment_provider.dart';
import '../../recommendation/providers/recommendation_provider.dart';
import '../../summary/providers/summary_provider.dart';

/// Tela 4 / Feedback da Jornada 2.
///
/// Responsabilidades:
/// - carregar o Assessment da sessão concluída;
/// - disparar a geração do Assessment quando necessário;
/// - carregar o Summary consolidado;
/// - apresentar as estatísticas e o feedback retornados pelo backend.
///
/// A tela não calcula score nem escolhe a próxima prática.
class Ux020030Jornada2Tela3 extends ConsumerStatefulWidget {
  const Ux020030Jornada2Tela3({super.key, this.sessionId});

  final String? sessionId;

  static const purple = Color(0xFF6737D6);

  @override
  ConsumerState<Ux020030Jornada2Tela3> createState() =>
      _Ux020030Jornada2Tela3State();
}

class _Ux020030Jornada2Tela3State extends ConsumerState<Ux020030Jornada2Tela3> {
  bool _loading = true;
  String? _error;
  int? _speechDurationMs;

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadAnalysis);
  }

  int? _extractSpeechDurationMs(dynamic data) {
    if (data is! Map) return null;

    final attempts = data['attempts'];
    if (attempts is List) {
      var total = 0;
      var found = false;

      for (final raw in attempts) {
        if (raw is Map) {
          final value = raw['durationMs'] ?? raw['duration'];
          if (value is num) {
            total += value.toInt();
            found = true;
          }
        }
      }

      if (found) return total;
    }

    final attempt = data['attempt'];
    if (attempt is Map) {
      final value = attempt['durationMs'] ?? attempt['duration'];
      if (value is num) return value.toInt();
    }

    return null;
  }

  Future<void> _loadAnalysis() async {
    try {
      final sessionId =
          widget.sessionId ?? ref.read(activitySelectionProvider).sessionId;

      if (sessionId == null || sessionId.isEmpty) {
        throw StateError('Não foi possível identificar a sessão concluída.');
      }

      if (mounted) {
        setState(() {
          _loading = true;
          _error = null;
        });
      }

      int? speechDurationMs;
      try {
        final api = ref.read(apiClientProvider);
        final runtime = await api.get<Map<String, dynamic>>(
          '/runtime/$sessionId',
        );
        speechDurationMs = _extractSpeechDurationMs(runtime.data);
      } catch (_) {
        // Do not substitute ActivitySession.durationSeconds here:
        // that is total session time, not speaking time.
      }

      if (!mounted) return;
      setState(() => _speechDurationMs = speechDurationMs);

      // AssessmentProvider:
      // GET /assessment/:sessionId e, quando necessário,
      // POST /assessment/:sessionId/generate.
      await ref.read(assessmentProvider.notifier).load(sessionId);

      if (!mounted) return;

      // Summary:
      // POST /activity-session/:sessionId/summary.
      await ref.read(summaryProvider.notifier).load(sessionId);

      if (!mounted) return;
      setState(() => _loading = false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _loadNextRecommendation() async {
    await ref.read(recommendationProvider.notifier).load();
    if (!mounted) return;

    final state = ref.read(recommendationProvider);
    if (state.status == RecommendationStatus.loaded) {
      context.go('/recommendation');
    }
  }

  @override
  Widget build(BuildContext context) {
    final assessment = ref.watch(assessmentProvider);
    final summary = ref.watch(summaryProvider);

    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.grey_100,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: AppColors.grey_100,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 52,
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 14),
                const Text(
                  'Não foi possível carregar sua análise',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textMedium),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: _loadAnalysis,
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final overallScore = summary.overallScore ?? assessment.overallScore;

    return Scaffold(
      backgroundColor: AppColors.grey_100,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SummaryHeader(),
                    const SizedBox(height: 18),
                    _SummaryGreeting(score: overallScore),
                    const SizedBox(height: 20),
                    const Text(
                      'Resultado da prática',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _ActivitySummaryCard(
                      score: overallScore,
                      xp: summary.xp,
                      durationSeconds: _speechDurationMs != null
                          ? _speechDurationMs! ~/ 1000
                          : null,
                    ),
                    const SizedBox(height: 18),
                    _UpdatedCompetencies(
                      competencies: summary.competencies,
                      assessmentCompetencies: assessment.competencies,
                    ),
                    const SizedBox(height: 18),
                    _FeedbackCard(
                      summary: assessment.summary,
                      strengths: assessment.strengths,
                      improvements: assessment.improvements,
                      recommendation: assessment.recommendation,
                    ),
                    const SizedBox(height: 18),
                    _RecommendationCard(
                      title: 'Próxima prática',
                      subtitle:
                          'O Learning Flow Engine poderá usar este resultado para definir o próximo passo.',
                      onStart: _loadNextRecommendation,
                    ),
                  ],
                ),
              ),
            ),
            const _JourneyBottomNav(),
          ],
        ),
      ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      IconButton(
        onPressed: () => context.go('/ux-020-030-jornada-2-tela-2'),
        icon: const Icon(Icons.menu_rounded),
        tooltip: 'Learning',
      ),
      Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          Positioned(
            top: 2,
            right: 2,
            child: Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                color: Color(0xFFFF5252),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

class _SummaryGreeting extends StatelessWidget {
  const _SummaryGreeting({this.score});

  final double? score;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.grey_200),
        ),
        child: const Center(child: Text('🎉', style: TextStyle(fontSize: 20))),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Excelente trabalho!',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 3),
            Text(
              score != null
                  ? 'Sua prática foi analisada com ${score!.toInt()}% de aproveitamento.'
                  : 'Sua prática foi concluída e analisada.',
              style: const TextStyle(fontSize: 11, color: AppColors.textMedium),
            ),
          ],
        ),
      ),
    ],
  );
}

class _ActivitySummaryCard extends StatelessWidget {
  const _ActivitySummaryCard({
    required this.score,
    required this.xp,
    required this.durationSeconds,
  });

  final double? score;
  final int? xp;
  final int? durationSeconds;

  String _formatDuration(int? seconds) {
    if (seconds == null || seconds <= 0) return '—';
    final minutes = seconds ~/ 60;
    final remaining = seconds % 60;
    return '${minutes}m ${remaining.toString().padLeft(2, '0')}s';
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.grey_200),
    ),
    child: Row(
      children: [
        _SummaryStat(
          icon: Icons.timer_outlined,
          color: Ux020030Jornada2Tela3.purple,
          label: 'Tempo',
          value: _formatDuration(durationSeconds),
        ),
        _SummaryStat(
          icon: Icons.stars_rounded,
          color: AppColors.warning,
          label: 'Pontos',
          value: xp != null ? '+$xp XP' : '—',
        ),
        _SummaryStat(
          icon: Icons.track_changes_rounded,
          color: AppColors.success,
          label: 'Aproveitamento',
          value: score != null ? '${score!.toInt()}%' : '—',
        ),
      ],
    ),
  );
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 9, color: AppColors.textMedium),
        ),
      ],
    ),
  );
}

/// Normaliza chave de competência para casamento de alias sem depender de
/// acentuação: `Fluência` → `fluencia`; `Pronúncia` → `pronuncia`.
/// Fonte da inconsistência reportada: o alias `fluen` nunca casava com
/// `Fluência` (acento `ê`) e o grid exibia "—" enquanto strengths citavam a
/// mesma pontuação real (fluencyScore) vinda do mesmo assessment.
String _normalizeKey(String value) {
  const Map<String, String> diacritics = {
    'á': 'a',
    'à': 'a',
    'ã': 'a',
    'â': 'a',
    'ä': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ó': 'o',
    'ò': 'o',
    'õ': 'o',
    'ô': 'o',
    'ö': 'o',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
    'ñ': 'n',
  };
  final builder = StringBuffer();
  for (final rune in value.toLowerCase().trim().runes) {
    final char = String.fromCharCode(rune);
    builder.write(diacritics[char] ?? char);
  }
  return builder.toString();
}

class _UpdatedCompetencies extends StatelessWidget {
  const _UpdatedCompetencies({this.competencies, this.assessmentCompetencies});

  final List<MapEntry<String, double>>? competencies;
  final Map<String, double>? assessmentCompetencies;

  double? _scoreFor(String key) {
    final aliases = <String, List<String>>{
      'vocab': ['vocab', 'vocabulary'],
      'gram': ['gram', 'grammar'],
      'fluen': ['fluen', 'fluency', 'speaking', 'speak'],
      'pron': ['pron', 'pronunciation'],
    };

    final wanted = aliases[key] ?? [key];

    for (final source in [
      competencies?.asMap().entries.map(
        (entry) => MapEntry(entry.value.key, entry.value.value),
      ),
      assessmentCompetencies?.entries,
    ]) {
      if (source == null) continue;

      for (final entry in source) {
        // Normalização remove acentos/caixa: 'Fluência' casa com o alias
        // 'fluen' (ver _normalizeKey). Sem isso o grid não reconhecia o score
        // de fluência (via summary e nem via assessment) e exibia "—" mesmo
        // com fluencyScore real presente — inconsistente com as strengths que
        // apresentavam o mesmo número vindo do mesmo assessment.
        final normalized = _normalizeKey(entry.key);
        if (wanted.any((alias) => normalized.contains(_normalizeKey(alias)))) {
          return entry.value;
        }
      }
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final skills = [
      ('Vocabulário', _scoreFor('vocab')),
      ('Gramática', _scoreFor('gram')),
      ('Fluência', _scoreFor('fluen')),
      ('Pronúncia', _scoreFor('pron')),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Competências analisadas',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 9),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: skills.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 2.6,
          ),
          itemBuilder: (context, index) {
            final skill = skills[index];
            return _ProgressSkill(title: skill.$1, score: skill.$2);
          },
        ),
      ],
    );
  }
}

class _ProgressSkill extends StatelessWidget {
  const _ProgressSkill({required this.title, required this.score});

  final String title;
  final double? score;

  @override
  Widget build(BuildContext context) {
    final progress = (score ?? 0) / 100;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.grey_200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 4,
              color: Ux020030Jornada2Tela3.purple,
              backgroundColor: const Color(0xFFE8E2FF),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            score != null ? '${score!.toInt()}%' : '—',
            style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({
    this.summary,
    this.strengths,
    this.improvements,
    this.recommendation,
  });

  final String? summary;
  final List<String>? strengths;
  final List<String>? improvements;
  final String? recommendation;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.grey_200),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Análise da sua prática',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        if (summary != null && summary!.trim().isNotEmpty)
          Text(
            summary!,
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: AppColors.textMedium,
            ),
          ),
        if (strengths != null && strengths!.isNotEmpty) ...[
          const SizedBox(height: 14),
          const Text(
            'Pontos fortes',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          ...strengths!.map(
            (item) =>
                _FeedbackLine(icon: Icons.check_circle_outline, text: item),
          ),
        ],
        if (improvements != null && improvements!.isNotEmpty) ...[
          const SizedBox(height: 14),
          const Text(
            'Para melhorar',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          ...improvements!.map(
            (item) =>
                _FeedbackLine(icon: Icons.arrow_upward_rounded, text: item),
          ),
        ],
        if (recommendation != null && recommendation!.trim().isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF3EFFF),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              recommendation!,
              style: const TextStyle(
                fontSize: 11,
                color: Ux020030Jornada2Tela3.purple,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        if ((summary == null || summary!.trim().isEmpty) &&
            (strengths == null || strengths!.isEmpty) &&
            (improvements == null || improvements!.isEmpty) &&
            (recommendation == null || recommendation!.trim().isEmpty))
          const Text(
            'A sessão foi persistida. O backend ainda não retornou feedback textual para esta prática.',
            style: TextStyle(fontSize: 12, color: AppColors.textMedium),
          ),
      ],
    ),
  );
}

class _FeedbackLine extends StatelessWidget {
  const _FeedbackLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Ux020030Jornada2Tela3.purple),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              height: 1.35,
              color: AppColors.textMedium,
            ),
          ),
        ),
      ],
    ),
  );
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({
    required this.title,
    required this.subtitle,
    required this.onStart,
  });

  final String title;
  final String subtitle;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Próximo passo',
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 9),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.grey_200),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.auto_awesome_outlined,
              color: Ux020030Jornada2Tela3.purple,
              size: 27,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textMedium,
                  height: 1.35,
                ),
              ),
            ),
            FilledButton(
              onPressed: onStart,
              style: FilledButton.styleFrom(
                backgroundColor: Ux020030Jornada2Tela3.purple,
              ),
              child: const Text('Próxima'),
            ),
          ],
        ),
      ),
    ],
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
            active: true,
          ),
          _JourneyNavItem(
            icon: Icons.forum_outlined,
            label: 'Conversation',
            onTap: () => context.push('/ux-020-030-jornada-2-tela-2'),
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
  const _JourneyNavItem({
    required this.icon,
    required this.label,
    this.active = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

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
            color: active ? Ux020030Jornada2Tela3.purple : AppColors.textHigh,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              color: active
                  ? Ux020030Jornada2Tela3.purple
                  : AppColors.textMedium,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}
