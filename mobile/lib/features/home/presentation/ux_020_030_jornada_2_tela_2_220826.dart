import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../onboarding/onboarding_provider.dart';

class Ux020030Jornada2Tela2 extends ConsumerStatefulWidget {
  const Ux020030Jornada2Tela2({super.key});

  static const purple = Color(0xFF6737D6);
  static const purpleDark = Color(0xFF4920B8);

  @override
  ConsumerState<Ux020030Jornada2Tela2> createState() =>
      _Ux020030Jornada2Tela2State();
}

class _Ux020030Jornada2Tela2State extends ConsumerState<Ux020030Jornada2Tela2> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(onboardingProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final onboardingState = ref.watch(onboardingProvider);
    final practiceContent = _JourneyPracticeContent.fromInterests(
      onboardingState.interests,
    );

    return Scaffold(
      backgroundColor: AppColors.grey_100,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _DetailHeader(),
                    const SizedBox(height: 14),
                    _ActivityHero(content: practiceContent),
                    const SizedBox(height: 14),
                    _PracticeCard(content: practiceContent),
                    const SizedBox(height: 12),
                    const _IncludesCard(),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: FilledButton.icon(
                        onPressed: () => context.go('/ux-020-030-t2a'),
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: const Text('Começar atividade'),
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
              ),
            ),
            const _JourneyBottomNav(),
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
                const Text(
                  'Objetivo',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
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
                const Row(
                  children: [
                    Text(
                      'Conversação',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 16),
                    Text(
                      'Intermediário',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 16),
                    Text(
                      '15–20 min',
                      style: TextStyle(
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
    required this.objective,
    required this.bullets,
  });

  final String title;
  final String objective;
  final List<_JourneyBullet> bullets;

  static _JourneyPracticeContent fromInterests(List<String> interests) {
    if (interests.contains('Negócios')) {
      return const _JourneyPracticeContent(
        title: 'Conversar sobre negócios 💼',
        objective:
            'Falar sobre seus planos de negócios e contextos profissionais.',
        bullets: [
          _JourneyBullet(
            icon: Icons.chat_bubble_outline_rounded,
            label: 'Falar sobre seus planos de negócios',
          ),
          _JourneyBullet(
            icon: Icons.corporate_fare_outlined,
            label: 'Descrever reuniões, metas e oportunidades',
          ),
          _JourneyBullet(
            icon: Icons.question_answer_outlined,
            label: 'Fazer perguntas e responder em contexto profissional',
          ),
          _JourneyBullet(
            icon: Icons.bookmark_border_rounded,
            label: 'Usar vocabulário de negócios',
          ),
        ],
      );
    }

    if (interests.contains('Viagens')) {
      return const _JourneyPracticeContent(
        title: 'Conversar sobre viagens ✈️',
        objective: 'Falar sobre planos, destinos e preferências de viagem.',
        bullets: [
          _JourneyBullet(
            icon: Icons.chat_bubble_outline_rounded,
            label: 'Falar sobre seus planos de viagem',
          ),
          _JourneyBullet(
            icon: Icons.map_outlined,
            label: 'Descobrir lugares e experiências',
          ),
          _JourneyBullet(
            icon: Icons.question_answer_outlined,
            label: 'Fazer perguntas e responder',
          ),
          _JourneyBullet(
            icon: Icons.bookmark_border_rounded,
            label: 'Usar vocabulário de viagens',
          ),
        ],
      );
    }

    return const _JourneyPracticeContent(
      title: 'Conversar com confiança 💬',
      objective:
          'Praticar conversas alinhadas aos seus interesses selecionados.',
      bullets: [
        _JourneyBullet(
          icon: Icons.chat_bubble_outline_rounded,
          label: 'Falar sobre temas do seu interesse',
        ),
        _JourneyBullet(
          icon: Icons.explore_outlined,
          label: 'Explorar situações do dia a dia',
        ),
        _JourneyBullet(
          icon: Icons.question_answer_outlined,
          label: 'Fazer perguntas e responder com naturalidade',
        ),
        _JourneyBullet(
          icon: Icons.bookmark_border_rounded,
          label: 'Ampliar vocabulário útil para suas metas',
        ),
      ],
    );
  }
}

class _JourneyBullet {
  const _JourneyBullet({required this.icon, required this.label});

  final IconData icon;
  final String label;
}
