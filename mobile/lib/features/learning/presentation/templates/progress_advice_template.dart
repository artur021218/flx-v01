import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme_fix.dart';
import 'ux_components.dart';

/// Template de aconselhamento/recomendação (dialeto AppBar).
///
/// Estrutura: AppBar → título → subtítulo → herói → (título de seção) →
/// lista de cards de aconselhamento/recomendação/princípios → CTA →
/// bottom nav opcional. A lista é tipada ([UxAdviceItem]) — não é slot-livre.
class ProgressAdviceTemplate extends StatelessWidget {
  final String? appBarTitle;
  final bool showBack;
  final Widget? appBarAction;
  final String title;
  final String subtitle;
  final Widget? hero;
  final String? adviceTitle;
  final List<UxAdviceItem> advice;
  final String? ctaLabel;
  final IconData? ctaIcon;
  final VoidCallback? onCta;
  final Widget? bottomBar;
  final EdgeInsets bodyPadding;

  const ProgressAdviceTemplate({
    super.key,
    this.appBarTitle,
    this.showBack = true,
    this.appBarAction,
    required this.title,
    this.subtitle = '',
    this.hero,
    this.adviceTitle,
    this.advice = const [],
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
        actions: appBarAction == null ? null : [appBarAction!],
      ),
      body: SingleChildScrollView(
        padding: bodyPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title.isNotEmpty)
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTheme.headlineSmall,
              ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(subtitle, textAlign: TextAlign.center, style: AppTheme.bodyLarge),
            ],
            if (hero != null) ...[
              const SizedBox(height: 32),
              Center(child: hero!),
            ],
            if (adviceTitle != null) ...[
              const SizedBox(height: 24),
              Text(
                adviceTitle!,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ],
            if (advice.isNotEmpty) ...[
              const SizedBox(height: 12),
              for (final item in advice) _AdviceCard(item: item),
            ],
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
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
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

class _AdviceCard extends StatelessWidget {
  final UxAdviceItem item;
  const _AdviceCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: item.background,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (item.icon != null) ...[
              Icon(item.icon, size: 28, color: item.iconColor ?? AppColors.primary),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                  if (item.subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(item.subtitle!, style: AppTheme.bodySmall),
                  ],
                ],
              ),
            ),
            if (item.value != null) ...[
              const SizedBox(width: 12),
              Text(
                item.value!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ],
        ),
      ),
    );
  }
}