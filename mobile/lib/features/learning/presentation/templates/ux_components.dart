import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme_fix.dart';

/// Componentes compartilhados do dialeto AppBar (mockups órfãos
/// UX-020-100 a 180). Cada componente é usado por pelo menos 2 telas
/// reais; conteúdo de tela específico nunca fica hardcoded aqui.
///
/// Note: `UxPanel` e `UxPrimaryButton` do dialeto Jornada já existem em
/// `features/home/presentation/ux_jornada_2_mockup_widgets.dart` e são
/// reutilizados lá — não são duplicados neste dialeto.

/// Dado de um tile de estatística.
class UxStatTileData {
  final String label;
  final String value;
  final IconData? icon;
  final Color? iconColor;
  const UxStatTileData({
    required this.label,
    required this.value,
    this.icon,
    this.iconColor,
  });
}

/// Tile de estatística (rótulo + valor, opcionalmente com ícone e cartão).
class UxStatTile extends StatelessWidget {
  final UxStatTileData data;
  final bool card;
  const UxStatTile({super.key, required this.data, this.card = true});

  @override
  Widget build(BuildContext context) {
    final inner = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (data.icon != null) ...[
          Icon(
            data.icon,
            size: 26,
            color: data.iconColor ?? AppColors.primary,
          ),
          const SizedBox(height: 5),
        ],
        Text(
          data.label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textMedium,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          data.value,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
      ],
    );

    if (!card) return inner;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 15),
        child: inner,
      ),
    );
  }
}

/// Linha ícone + título (+ subtítulo/valor à direita) no estilo ListTile.
class UxInfoRow extends StatelessWidget {
  final IconData? icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final String? value;
  final Widget? trailing;

  const UxInfoRow({
    super.key,
    this.icon,
    this.iconColor,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: icon == null
          ? null
          : Icon(icon, color: iconColor ?? AppColors.primary),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: trailing ??
          (value == null
              ? null
              : Text(value!, style: const TextStyle(fontWeight: FontWeight.bold))),
    );
  }
}

/// Linha compacta com ícone de estado + texto (checks/warnings/info).
class UxStatusRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  const UxStatusRow({
    super.key,
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
/// Card de atividade/recomendação com layout em lista ou herói.
enum UxActivityCardLayout { list, hero }

class UxActivityCard extends StatelessWidget {
  final UxActivityCardLayout layout;
  final String? label;
  final IconData? icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final String? description;
  final List<Widget> badges;

  const UxActivityCard({
    super.key,
    this.label,
    this.icon,
    this.iconColor,
    required this.title,
    this.subtitle,
    this.description,
    this.badges = const [],
    this.layout = UxActivityCardLayout.list,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (label != null) ...[
              Text(label!, style: AppTheme.bodySmall),
              const SizedBox(height: 12),
            ],
            if (layout == UxActivityCardLayout.list) ...[
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 40, color: iconColor ?? AppColors.primary),
                    const SizedBox(width: 16),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 4),
                          Text(subtitle!, style: AppTheme.bodySmall),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (description != null) ...[
                const SizedBox(height: 10),
                Text(description!, style: AppTheme.bodySmall),
              ],
            ] else ...[
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (description != null) ...[
                const SizedBox(height: 8),
                Text(description!, style: AppTheme.bodySmall),
              ],
              if (icon != null) ...[
                const SizedBox(height: 16),
                Center(
                  child: Icon(
                    icon,
                    size: 80,
                    color: iconColor ?? AppColors.primary,
                  ),
                ),
              ],
            ],
            if (badges.isNotEmpty) ...[
              const SizedBox(height: 14),
              Wrap(spacing: 8, runSpacing: 8, children: badges),
            ],
          ],
        ),
      ),
    );
  }
}

/// Chip de duração (também usado para rótulos de nível/contexto).
class UxDurationChip extends StatelessWidget {
  final String label;
  const UxDurationChip(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text(label, style: AppTheme.bodySmall));
  }
}

/// Card de dica/feedback da IA (ícone + título opcional + mensagem).
class UxAiCard extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final double iconSize;
  final String? title;
  final String message;
  final Color background;

  const UxAiCard({
    super.key,
    this.icon = Icons.smart_toy,
    this.iconColor,
    this.iconSize = 60,
    this.title,
    required this.message,
    this.background = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: iconSize, color: iconColor ?? AppColors.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(title!, style: AppTheme.titleMedium),
                  const SizedBox(height: 4),
                ],
                Text(message, style: AppTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Círculo herói para telas de celebração.
class UxHeroCircle extends StatelessWidget {
  final double size;
  final Color background;
  final bool border;
  final Color? borderColor;
  final IconData? icon;
  final double? iconSize;
  final Color? iconColor;
  final Widget? child;

  const UxHeroCircle({
    super.key,
    this.size = 200,
    this.background = Colors.white,
    this.border = false,
    this.borderColor,
    this.icon,
    this.iconSize,
    this.iconColor,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: background,
        border: border
            ? Border.all(color: borderColor ?? AppColors.primary, width: 6)
            : null,
      ),
      child: child ??
          (icon == null
              ? null
              : Icon(icon, size: iconSize, color: iconColor ?? AppColors.primary)),
    );
  }
}

/// Barra de navegação inferior do dialeto AppBar (Home/Learning/Progress/Profile).
class UxBottomNavBar extends StatelessWidget {
  final int currentIndex;
  const UxBottomNavBar({super.key, this.currentIndex = 0});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Learning'),
        BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Progress'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
      ],
      currentIndex: currentIndex,
      selectedItemColor: Colors.purple,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
    );
  }
}

/// CTA principal do dialeto AppBar (elevado ou contornado, full-width).
class UxActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool outlined;
  final VoidCallback? onPressed;

  const UxActionButton({
    super.key,
    required this.label,
    this.icon,
    this.outlined = false,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final ButtonStyle? style = outlined
        ? null
        : ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
          );
    final child = icon == null
        ? Text(label)
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [Text(label), const SizedBox(width: 8), Icon(icon, size: 18)],
          );
    return SizedBox(
      width: double.infinity,
      child: outlined
          ? OutlinedButton(onPressed: onPressed, child: child)
          : ElevatedButton(onPressed: onPressed, style: style, child: child),
    );
  }
}

/// Item de aconselhamento/recomendação/princípio (usado em
/// [ProgressAdviceTemplate]). É a unidade estrutural do template — tipado,
/// sem slot-livre.
class UxAdviceItem {
  final IconData? icon;
  final Color? iconColor;
  final Color? background;
  final String title;
  final String? subtitle;
  final String? value;

  const UxAdviceItem({
    this.icon,
    this.iconColor,
    this.background,
    required this.title,
    this.subtitle,
    this.value,
  });
}

/// Item da família de seleção/catálogo (usado em [SelectionTemplate]).
/// Unidade estrutural tipada — `trailing` é restrito a affordances pontuais
/// (chevron ou ação inline), nunca a blocos de estrutura.
class UxSelectionItem {
  final IconData? icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const UxSelectionItem({
    this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });
}
