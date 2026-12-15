import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme_fix.dart';
import 'ux_components.dart';

/// Item de recompensa (badge em lista).
class UxRewardItem {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String? value;

  const UxRewardItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.value,
  });
}

/// Emblema em destaque (círculo).
class UxBadge {
  final String title;
  final String subtitle;
  final IconData icon;

  const UxBadge({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

/// Template de tela de recompensas/conquistas (dialeto AppBar).
///
/// Estrutura: AppBar → cabeçalho → emblemas em destaque (opcional) →
/// lista de recompensas → resumo (opcional) → CTA → bottom bar (opcional).
/// Todo conteúdo é passado por parâmetro.
class RewardsTemplate extends StatelessWidget {
  final String? appBarTitle;
  final bool showBack;
  final String? heading;
  final String? subtitle;
  final List<UxBadge> featuredBadges;
  final List<UxRewardItem> rewards;
  final Widget? summary;
  final String? ctaLabel;
  final IconData? ctaIcon;
  final VoidCallback? onCta;
  final Widget? bottomBar;
  final EdgeInsets bodyPadding;

  const RewardsTemplate({
    super.key,
    this.appBarTitle,
    this.showBack = true,
    this.heading,
    this.subtitle,
    this.featuredBadges = const [],
    this.rewards = const [],
    this.summary,
    this.ctaLabel,
    this.ctaIcon,
    this.onCta,
    this.bottomBar,
    this.bodyPadding = const EdgeInsets.all(24),
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: showBack
            ? IconButton(icon: const Icon(Icons.arrow_back), onPressed: () {})
            : null,
        title: appBarTitle == null ? null : Text(appBarTitle!),
      ),
      body: SingleChildScrollView(
        padding: bodyPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (heading != null) ...[
              Text(
                heading!,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(subtitle!, style: AppTheme.bodySmall),
              ],
            ],
            if (featuredBadges.isNotEmpty) ...[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final b in featuredBadges)
                    Column(
                      children: [
                        CircleAvatar(radius: 30, child: Icon(b.icon)),
                        const SizedBox(height: 6),
                        Text(b.title, style: const TextStyle(fontSize: 12)),
                        Text(b.subtitle, style: const TextStyle(fontSize: 10)),
                      ],
                    ),
                ],
              ),
            ],
            if (rewards.isNotEmpty) ...[
              const SizedBox(height: 24),
              for (final r in rewards)
                Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    leading: Icon(r.icon, color: r.color, size: 40),
                    title: Text(
                      r.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.subtitle),
                        if (r.value != null)
                          Text(
                            r.value!,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
            if (summary != null) ...[const SizedBox(height: 8), summary!],
          ],
        ),
      ),
      bottomNavigationBar: ctaLabel == null && bottomBar == null
          ? null
          : SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (ctaLabel != null)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: UxActionButton(
                        label: ctaLabel!,
                        icon: ctaIcon,
                        onPressed: onCta ?? () {},
                      ),
                    ),
                  ?bottomBar,
                ],
              ),
            ),
    );
  }
}