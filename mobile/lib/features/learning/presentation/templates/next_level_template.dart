import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme_fix.dart';
import 'ux_components.dart';

/// Template de "próximo nível / celebração" (dialeto AppBar).
///
/// Estrutura: AppBar → herói → título → subtítulo → card opcional →
/// CTA primário → CTA secundário (opcional) → bottom nav opcional.
/// Sem switches estruturais — herói é sempre centrado e o CTA secundário
/// é sempre contornado.
class NextLevelTemplate extends StatelessWidget {
  final String? appBarTitle;
  final bool showBack;
  final Widget? appBarAction;
  final String title;
  final String subtitle;
  final Widget? hero;
  final Widget? contentCard;
  final String? primaryCtaLabel;
  final IconData? primaryCtaIcon;
  final VoidCallback? onPrimaryCta;
  final String? secondaryCtaLabel;
  final VoidCallback? onSecondaryCta;
  final Widget? bottomBar;
  final EdgeInsets bodyPadding;

  const NextLevelTemplate({
    super.key,
    this.appBarTitle,
    this.showBack = true,
    this.appBarAction,
    required this.title,
    this.subtitle = '',
    this.hero,
    this.contentCard,
    this.primaryCtaLabel,
    this.primaryCtaIcon,
    this.onPrimaryCta,
    this.secondaryCtaLabel,
    this.onSecondaryCta,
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
            if (hero != null) ...[
              Center(child: hero!),
              const SizedBox(height: 32),
            ],
            if (title.isNotEmpty)
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTheme.headlineSmall,
              ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(subtitle, textAlign: TextAlign.center, style: AppTheme.bodyLarge),
            ],
            if (contentCard != null) ...[
              const SizedBox(height: 32),
              contentCard!,
            ],
          ],
        ),
      ),
      bottomNavigationBar: primaryCtaLabel == null && bottomBar == null
          ? null
          : SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (primaryCtaLabel != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                      child: UxActionButton(
                        label: primaryCtaLabel!,
                        icon: primaryCtaIcon,
                        onPressed: onPrimaryCta ?? () {},
                      ),
                    ),
                  if (secondaryCtaLabel != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                      child: UxActionButton(
                        label: secondaryCtaLabel!,
                        outlined: true,
                        onPressed: onSecondaryCta ?? () {},
                      ),
                    ),
                  ?bottomBar,
                ],
              ),
            ),
    );
  }
}