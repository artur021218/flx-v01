import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme_fix.dart';
import 'plan_template.dart';
import 'ux_components.dart';

/// Template de tela de insights/dicas da IA (dialeto AppBar).
///
/// Estrutura: AppBar → banner → herói → card da IA → seções → citação →
/// cartão de rodapé → CTA. Todo conteúdo é passado por parâmetro.
class InsightTemplate extends StatelessWidget {
  final String? appBarTitle;
  final bool showBack;
  final Widget? banner;
  final Widget? hero;
  final Widget? aiCard;
  final List<UxPlanSection> sections;
  final String? quote;
  final Widget? footerCard;
  final String? ctaLabel;
  final IconData? ctaIcon;
  final EdgeInsets bodyPadding;

  const InsightTemplate({
    super.key,
    this.appBarTitle,
    this.showBack = true,
    this.banner,
    this.hero,
    this.aiCard,
    this.sections = const [],
    this.quote,
    this.footerCard,
    this.ctaLabel,
    this.ctaIcon,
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
            if (banner != null) ...[banner!, const SizedBox(height: 24)],
            if (hero != null) ...[
              Center(child: hero!),
              const SizedBox(height: 24),
            ],
            if (aiCard != null) ...[aiCard!, const SizedBox(height: 24)],
            for (final section in sections) ...[
              if (section.title != null) ...[
                Text(
                  section.title!,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              for (final item in section.items)
                UxStatusRow(
                  icon: item.icon ?? Icons.info,
                  color: item.color ?? AppColors.primary,
                  text: item.title,
                ),
              const SizedBox(height: 4),
            ],
            if (quote != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    quote!,
                    textAlign: TextAlign.center,
                    style: AppTheme.bodyMedium,
                  ),
                ),
              ),
            ],
            if (footerCard != null) ...[
              const SizedBox(height: 12),
              footerCard!,
            ],
          ],
        ),
      ),
      bottomNavigationBar: ctaLabel == null
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: UxActionButton(
                  label: ctaLabel!,
                  icon: ctaIcon,
                  onPressed: () {},
                ),
              ),
            ),
    );
  }
}