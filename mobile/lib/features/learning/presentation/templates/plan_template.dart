import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme_fix.dart';
import 'ux_components.dart';

/// Item de plano (usado em [UxPlanSection]).
class UxPlanItem {
  final IconData? icon;
  final Color? color;
  final String title;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final List<Widget> badges;

  const UxPlanItem({
    this.icon,
    this.color,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.badges = const [],
  });
}

/// Seção de plano: título opcional + lista de itens (com ou sem cartão).
class UxPlanSection {
  final String? title;
  final List<UxPlanItem> items;
  final bool carded;

  const UxPlanSection({this.title, required this.items, this.carded = false});
}

/// Template de tela de plano/meta/recomendação (dialeto AppBar).
///
/// Estrutura: AppBar → banner (opcional) → seções de itens → blocos extras
/// → cartão de rodapé → CTA(s). Todo conteúdo é passado por parâmetro.
class PlanTemplate extends StatelessWidget {
  final String? appBarTitle;
  final bool showBack;
  final Widget? banner;
  final List<UxPlanSection> sections;
  final List<Widget> extras;
  final Widget? footerCard;
  final String? ctaLabel;
  final IconData? ctaIcon;
  final bool outlinedCta;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final EdgeInsets bodyPadding;

  const PlanTemplate({
    super.key,
    this.appBarTitle,
    this.showBack = true,
    this.banner,
    this.sections = const [],
    this.extras = const [],
    this.footerCard,
    this.ctaLabel,
    this.ctaIcon,
    this.outlinedCta = false,
    this.secondaryLabel,
    this.onSecondary,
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
      body: ListView(
        padding: bodyPadding,
        children: [
          if (banner != null) ...[
            banner!,
            const SizedBox(height: 24),
          ],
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
              _buildItem(section.carded, item),
            const SizedBox(height: 12),
          ],
          ...extras,
          if (footerCard != null) ...[
            const SizedBox(height: 12),
            footerCard!,
          ],
        ],
      ),
      bottomNavigationBar: ctaLabel == null
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    UxActionButton(
                      label: ctaLabel!,
                      icon: ctaIcon,
                      outlined: outlinedCta,
                      onPressed: () {},
                    ),
                    if (secondaryLabel != null) ...[
                      const SizedBox(height: 8),
                      UxActionButton(
                        label: secondaryLabel!,
                        outlined: true,
                        onPressed: onSecondary ?? () {},
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildItem(bool carded, UxPlanItem item) {
    if (item.badges.isNotEmpty) {
      return Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.icon != null) ...[
                Icon(item.icon, size: 40, color: item.color ?? AppColors.primary),
                const SizedBox(height: 8),
              ],
              Text(item.title, style: AppTheme.titleLarge),
              if (item.subtitle != null) ...[
                const SizedBox(height: 8),
                Text(item.subtitle!, style: AppTheme.bodySmall),
              ],
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: item.badges),
            ],
          ),
        ),
      );
    }

    final tile = ListTile(
      contentPadding: EdgeInsets.zero,
      leading: item.icon == null
          ? null
          : Icon(item.icon, color: item.color ?? AppColors.primary),
      title: Text(item.title),
      subtitle: item.subtitle == null ? null : Text(item.subtitle!),
      trailing: item.trailing ??
          (item.value == null
              ? null
              : Text(
                  item.value!,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                )),
    );

    if (!carded) return tile;
    return Card(margin: const EdgeInsets.only(bottom: 12), child: tile);
  }
}