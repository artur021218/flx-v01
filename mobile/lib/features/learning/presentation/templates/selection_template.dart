import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme_fix.dart';
import 'ux_components.dart';

/// Template estático da família de seleção/catálogo (dialeto AppBar).
///
/// Estrutura: AppBar → título de seção → lista de itens ([UxSelectionItem]) →
/// nota de rodapé (opcional) → CTA neutro (opcional).
///
/// É APENAS um template visual: não cria lógica de seleção, não chama API,
/// não navega. CTA sempre neutro.
class SelectionTemplate extends StatelessWidget {
  final String? appBarTitle;
  final bool showBack;
  final String? heading;
  final List<UxSelectionItem> items;
  final String? footerNote;
  final String? ctaLabel;
  final IconData? ctaIcon;
  final bool outlinedCta;
  final VoidCallback? onCta;
  final EdgeInsets bodyPadding;

  const SelectionTemplate({
    super.key,
    this.appBarTitle,
    this.showBack = true,
    this.heading,
    this.items = const [],
    this.footerNote,
    this.ctaLabel,
    this.ctaIcon,
    this.outlinedCta = false,
    this.onCta,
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
          if (heading != null) ...[
            Text(
              heading!,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
          ],
          for (final item in items)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                leading: item.icon == null
                    ? null
                    : Icon(item.icon, color: AppColors.primary),
                title: Text(
                  item.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: item.subtitle == null ? null : Text(item.subtitle!),
                trailing: item.trailing,
                onTap: item.onTap,
              ),
            ),
          if (footerNote != null) ...[
            const SizedBox(height: 16),
            Text(footerNote!, textAlign: TextAlign.center, style: AppTheme.bodyMedium),
            const SizedBox(height: 16),
          ],
        ],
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
                  outlined: outlinedCta,
                  onPressed: onCta ?? () {},
                ),
              ),
            ),
    );
  }
}