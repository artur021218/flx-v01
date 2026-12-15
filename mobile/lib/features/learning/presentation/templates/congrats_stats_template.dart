import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme_fix.dart';
import 'ux_components.dart';

/// Template de conclusão com dados (dialeto AppBar).
///
/// Estrutura: AppBar → título → subtítulo → herói → linha de métricas
/// ([UxStatTile]) → card motivacional/IA → CTA → bottom nav opcional.
/// Conteúdo 100% por parâmetros — sem switches estruturais.
class CongratsStatsTemplate extends StatelessWidget {
  final String? appBarTitle;
  final bool showBack;
  final Widget? appBarAction;
  final String title;
  final String subtitle;
  final Widget? hero;
  final List<UxStatTileData> stats;
  final Widget? motivationalCard;
  final String? ctaLabel;
  final IconData? ctaIcon;
  final VoidCallback? onCta;
  final Widget? bottomBar;
  final EdgeInsets bodyPadding;

  const CongratsStatsTemplate({
    super.key,
    this.appBarTitle,
    this.showBack = true,
    this.appBarAction,
    required this.title,
    this.subtitle = '',
    this.hero,
    this.stats = const [],
    this.motivationalCard,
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
            if (stats.isNotEmpty) ...[
              const SizedBox(height: 32),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final s in stats)
                    Expanded(child: UxStatTile(data: s)),
                ],
              ),
            ],
            if (motivationalCard != null) ...[
              const SizedBox(height: 32),
              motivationalCard!,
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