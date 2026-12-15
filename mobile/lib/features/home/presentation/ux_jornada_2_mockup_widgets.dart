import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';

const uxPurple = Color(0xFF5631DF);
const uxPurpleDark = Color(0xFF3B1FC2);
const uxPurpleSoft = Color(0xFFF2EFFF);

class UxJourneyHeader extends StatelessWidget {
  final String title;
  final bool back;
  final String? rightLabel;
  final VoidCallback? onBack;
  const UxJourneyHeader({
    super.key,
    required this.title,
    this.back = true,
    this.rightLabel,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        onPressed: onBack ?? () => context.go('/home'),
        icon: Icon(back ? Icons.arrow_back_rounded : Icons.menu_rounded),
        tooltip: back ? 'Voltar' : 'Menu',
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
      ),
      Expanded(
        child: Center(
          child: Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      if (rightLabel != null)
        Text(
          rightLabel!,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        )
      else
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

class UxJourneyBottomNav extends StatelessWidget {
  /// Navegação inferior (Home / Learning / Conversation / Progress).
  /// Navegação funcional: Learning / Conversation / Progress usam `push` para
  /// preservar a tela de origem (o aluno volta com back); Home vai à raiz.
  final String active;
  const UxJourneyBottomNav({super.key, this.active = 'Home'});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: AppColors.grey_200)),
    ),
    child: SafeArea(
      top: false,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            'Home',
            Icons.home_rounded,
            active == 'Home',
            () => context.go('/home'),
          ),
          _NavItem(
            'Learning',
            Icons.menu_book_outlined,
            active == 'Learning',
            () => context.push('/activities'),
          ),
          _NavItem(
            'Conversation',
            Icons.forum_outlined,
            active == 'Conversation',
            () => context.push('/ux-020-030-jornada-2-tela-2'),
          ),
          _NavItem(
            'Progress',
            Icons.bar_chart_rounded,
            active == 'Progress',
            () => context.push('/progress'),
          ),
        ],
      ),
    ),
  );
}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _NavItem(this.label, this.icon, this.selected, this.onTap);
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: Column(
        children: [
          Icon(icon, size: 20, color: selected ? uxPurple : AppColors.textHigh),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              color: selected ? uxPurple : AppColors.textMedium,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

class UxPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const UxPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.grey_200),
    ),
    child: child,
  );
}

class UxSectionTitle extends StatelessWidget {
  final String text;
  const UxSectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
  );
}

class UxGradientHero extends StatelessWidget {
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onPressed;
  final bool compact;
  const UxGradientHero({
    super.key,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onPressed,
    this.compact = false,
  });
  @override
  Widget build(BuildContext context) => Container(
    height: compact ? 111 : 190,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(14),
      gradient: const LinearGradient(
        colors: [uxPurple, uxPurpleDark],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Stack(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(14, 14, compact ? 105 : 125, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 15 : 20,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .9),
                  fontSize: compact ? 10 : 11,
                  height: 1.35,
                ),
              ),
              if (!compact) const Spacer(),
              if (!compact)
                SizedBox(
                  height: 34,
                  child: ElevatedButton.icon(
                    onPressed: onPressed,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: Text(buttonLabel),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: uxPurpleDark,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class UxPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const UxPrimaryButton({super.key, required this.label, this.onPressed});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 46,
    child: FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.arrow_forward_rounded),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: uxPurple,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
      ),
    ),
  );
}

class UxWaveform extends StatelessWidget {
  final Color color;
  const UxWaveform({super.key, this.color = uxPurple});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 62,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: List.generate(
        31,
        (i) => Container(
          width: 3,
          height: (10.0 + ((i * 17) % 42)).toDouble(),
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: .75),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    ),
  );
}

class UxMicButton extends StatelessWidget {
  final bool recording;
  const UxMicButton({super.key, this.recording = false});
  @override
  Widget build(BuildContext context) => Container(
    width: 128,
    height: 128,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: uxPurple,
      boxShadow: [
        BoxShadow(
          color: uxPurple.withValues(alpha: .25),
          blurRadius: 0,
          spreadRadius: 15,
        ),
        BoxShadow(
          color: uxPurple.withValues(alpha: .12),
          blurRadius: 0,
          spreadRadius: 28,
        ),
      ],
    ),
    child: Icon(
      recording ? Icons.stop_rounded : Icons.mic_none_rounded,
      color: Colors.white,
      size: 55,
    ),
  );
}
