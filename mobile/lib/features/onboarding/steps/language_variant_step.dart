import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mobile/features/onboarding/onboarding_provider.dart';
import 'package:mobile/features/profile/models/language.dart';
import 'package:mobile/features/profile/providers/languages_provider.dart';

/// Tela única de seleção do idioma (nativo + alvo) com variante.
///
/// Dois combos dependentes por seção:
///   - escolher o idioma atualiza o combo de variante para só as variantes
///     do catálogo daquele idioma;
///   - trocar de idioma descarta variante antiga (seleciona a variante padrão);
///   - sem variante no catálogo (usuário antigo sem variante) → variante padrão.
class LanguageVariantStep extends ConsumerStatefulWidget {
  const LanguageVariantStep({super.key});

  @override
  ConsumerState<LanguageVariantStep> createState() =>
      _LanguageVariantStepState();
}

class _LanguageVariantStepState extends ConsumerState<LanguageVariantStep> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncFromCatalog());
    ref.listenManual(languagesProvider, (previous, next) {
      if (next.hasValue) _syncFromCatalog();
    });
  }

  /// Normaliza valores salvos (ex: `Português` do perfil antigo) para os
  /// códigos do catálogo e garante variante válida (default quando ausente).
  void _syncFromCatalog() {
    if (!mounted) return;
    final languages =
        ref.read(languagesProvider).value ?? const <LanguageModel>[];
    if (languages.isEmpty) return;

    final state = ref.read(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);

    _syncSide(
      notifier,
      languages,
      language: state.nativeLanguage,
      variant: state.nativeVariant,
      setLanguage: notifier.setNativeLanguage,
      setVariant: notifier.setNativeVariant,
    );
    _syncSide(
      notifier,
      languages,
      language: state.targetLanguage,
      variant: state.targetVariant,
      setLanguage: notifier.setTargetLanguage,
      setVariant: notifier.setTargetVariant,
    );
  }

  void _syncSide(
    OnboardingNotifier notifier,
    List<LanguageModel> languages, {
    required String? language,
    required String? variant,
    required void Function(String) setLanguage,
    required void Function(String) setVariant,
  }) {
    if (language == null) return;
    final entry = _entryFor(languages, language);
    if (entry == null) return;

    if (entry.code != language) setLanguage(entry.code);

    final hasValidVariant = entry.variants.any((v) => v.code == variant);
    if (!hasValidVariant) {
      final fallback =
          entry.defaultVariant ??
          (entry.variants.isNotEmpty ? entry.variants.first : null);
      if (fallback != null) setVariant(fallback.code);
    }
  }

  static LanguageModel? _entryFor(
    List<LanguageModel> languages,
    String? value,
  ) {
    if (value == null) return null;
    for (final language in languages) {
      if (language.matches(value)) return language;
    }
    return null;
  }

  void _selectLanguage(
    List<LanguageModel> languages, {
    required bool native,
    required String code,
  }) {
    final entry = _entryFor(languages, code);
    final fallback =
        entry?.defaultVariant ??
        (entry != null && entry.variants.isNotEmpty
            ? entry.variants.first
            : null);
    final notifier = ref.read(onboardingProvider.notifier);
    if (native) {
      notifier.setNativeLanguage(code);
      notifier.setNativeVariant(fallback?.code ?? '');
    } else {
      notifier.setTargetLanguage(code);
      notifier.setTargetVariant(fallback?.code ?? '');
    }
  }

  /// Cabeçalho da Tela 1: apenas o botão voltar no canto esquerdo.
  /// O indicador numérico de etapas (`1 2 3 4 5 6`) foi removido para liberar
  /// espaço vertical e deixar o conteúdo mais para cima (referência visual).
  Widget _buildHeader(ThemeData theme) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Voltar',
          visualDensity: VisualDensity.compact,
          icon: Icon(
            Icons.arrow_back,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/welcome');
            }
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final languagesAsync = ref.watch(languagesProvider);
    final state = ref.watch(onboardingProvider);

    return languagesAsync.when(
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, _) => _ErrorView(
        message: 'Não foi possível carregar o catálogo de idiomas.',
        onRetry: () => ref.invalidate(languagesProvider),
      ),
      data: (languages) {
        if (languages.isEmpty) {
          return _ErrorView(
            message: 'Catálogo de idiomas indisponível no momento.',
            onRetry: () => ref.invalidate(languagesProvider),
          );
        }

        final nativeEntry = _entryFor(languages, state.nativeLanguage);
        final targetEntry = _entryFor(languages, state.targetLanguage);

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(theme),
              const SizedBox(height: 6),
              Text(
                'Vamos começar!',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text.rich(
                TextSpan(
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  ),
                  children: const [
                    TextSpan(text: 'Escolha seus '),
                    TextSpan(
                      text: 'idiomas',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Personalize sua experiência selecionando seu idioma '
                'nativo e o idioma que deseja aprender.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              _SectionCard(
                icon: Icons.flag_outlined,
                title: 'Seu idioma nativo',
                subtitle: 'Idioma que você fala no dia a dia',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _comboRow(
                      languages: languages,
                      entry: nativeEntry,
                      languageValue: state.nativeLanguage,
                      variantValue: state.nativeVariant,
                      native: true,
                      languageHint: 'Selecione o idioma nativo',
                      onSetVariant: (code) => ref
                          .read(onboardingProvider.notifier)
                          .setNativeVariant(code),
                    ),
                    const SizedBox(height: 12),
                    const _InfoNote(
                      icon: Icons.translate_outlined,
                      text:
                          'Vamos adaptar o FlyLang para a forma como '
                          'você se comunica.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                icon: Icons.school_outlined,
                title: 'Idioma que deseja aprender',
                subtitle: 'Idioma que você quer dominar',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _comboRow(
                      languages: languages,
                      entry: targetEntry,
                      languageValue: state.targetLanguage,
                      variantValue: state.targetVariant,
                      native: false,
                      languageHint: 'Selecione o idioma para aprender',
                      onSetVariant: (code) => ref
                          .read(onboardingProvider.notifier)
                          .setTargetVariant(code),
                    ),
                    const SizedBox(height: 12),
                    const _InfoNote(
                      icon: Icons.public_outlined,
                      text:
                          'Começaremos pelo padrão internacional e você '
                          'poderá ajustar conforme sua preferência.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const _ChangeLaterCard(),
            ],
          ),
        );
      },
    );
  }

  Widget _languageDropdown({
    required List<LanguageModel> languages,
    required String? value,
    required String hint,
    required ValueChanged<String> onChanged,
  }) {
    final selectedCode = value != null && _entryFor(languages, value) != null
        ? _entryFor(languages, value)!.code
        : null;
    return InputDecorator(
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        labelText: 'Idioma',
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedCode,
          isExpanded: true,
          hint: Text(hint, overflow: TextOverflow.ellipsis),
          items: [
            for (final language in languages)
              DropdownMenuItem<String>(
                value: language.code,
                child: Text(
                  '${_flag(language.code)} ${language.nativeName.isNotEmpty ? language.nativeName : language.name}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (code) {
            if (code != null) onChanged(code);
          },
        ),
      ),
    );
  }

  Widget _variantDropdown({
    required LanguageModel? language,
    required String? value,
    required String hint,
    required ValueChanged<String>? onChanged,
  }) {
    final valid =
        value != null &&
        language != null &&
        language.variants.any((v) => v.code == value);
    final selectedCode = valid ? value : null;
    return InputDecorator(
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        labelText: 'Variante',
        contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 16),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedCode,
          isExpanded: true,
          // Texto da Variante em fonte menor que a do Idioma: o campo é
          // proporcionalmente menor (flex 7 vs 5) e nomes como "English
          // (United Kingdom)" precisam caber completos, sem ellipsis.
          // 10.5 + padding horizontal 2 é o máximo que fecha para os 5
          // rótulos no viewport 390 (fonte real Inter + emoji do sistema);
          // 12 não cabe — veja language_variant_combo_text_test.dart.
          style: const TextStyle(fontSize: 10.5),
          hint: Text(hint, overflow: TextOverflow.ellipsis),
          items: [
            if (language != null)
              for (final variant in language.variants)
                DropdownMenuItem<String>(
                  value: variant.code,
                  child: Text(
                    '${_variantFlag(variant)} ${_variantLabel(language, variant)}',
                    style: const TextStyle(fontSize: 10.5),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
          ],
          onChanged: onChanged == null
              ? null
              : (code) {
                  if (code != null) onChanged(code);
                },
        ),
      ),
    );
  }

  /// Linha de combos `Idioma | Variante` usada IGUALMENTE pelo idioma nativo e
  /// pelo idioma a aprender. O mecanismo é o mesmo para os dois: escolher o
  /// idioma reconfigura a lista/troca da variante, e a variante só é habilitada
  /// depois que um idioma é selecionado. Apenas o conteúdo (rotulos, valores e
  /// setters) muda conforme a seção.
  Widget _comboRow({
    required List<LanguageModel> languages,
    required LanguageModel? entry,
    required String? languageValue,
    required String? variantValue,
    required bool native,
    required String languageHint,
    required void Function(String) onSetVariant,
  }) {
    return Row(
      children: [
        // Idioma: ligeiramente menor (flex 5) para abrir espaço à variante.
        Expanded(
          flex: 5,
          child: _languageDropdown(
            languages: languages,
            value: languageValue,
            hint: languageHint,
            onChanged: (code) =>
                _selectLanguage(languages, native: native, code: code),
          ),
        ),
        const SizedBox(width: 8),
        // Variante: significativamente mais larga (flex 7) — nomes como
        // "English (United Kingdom)" cabem sem truncar.
        Expanded(
          flex: 7,
          child: _variantDropdown(
            language: entry,
            value: variantValue,
            hint: entry == null
                ? 'Escolha o idioma primeiro'
                : 'Selecione a variante',
            onChanged: entry == null ? null : onSetVariant,
          ),
        ),
      ],
    );
  }
}

/// Card auxiliar de uma seção de idioma (nativo / a aprender) com título,
/// subtítulo explicativo e os combos.
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: theme.colorScheme.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 28, top: 2),
            child: Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Nota contextual exibida dentro dos cards de idioma (fundo suavemente
/// destacado com ícone), conforme o design de referência.
class _InfoNote extends StatelessWidget {
  const _InfoNote({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Card discreto "Você pode alterar depois", separado dos cards principais.
class _ChangeLaterCard extends StatelessWidget {
  const _ChangeLaterCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.edit_outlined,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                'Você pode alterar depois',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Essas preferências podem ser alteradas a qualquer momento '
            'nas configurações do seu perfil.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bandeira é APENAS apresentação visual. O identificador técnico do idioma/
/// variante vem sempre do catálogo (`code`).
///
/// A bandeira pertence à VARIANTE, não ao idioma-pai. O combo de idioma usa a
/// bandeira do idioma ([_flags]); o combo de variante usa [_variantFlag], com
/// fallback globo para variantes internacionais/regionais (`-STD`) e para
/// regiões sem bandeira mapeada.
const Map<String, String> _flags = {
  'pt': '\u{1F1F5}\u{1F1F9}', // Portugal (idioma)
  'en': '\u{1F1EC}\u{1F1E7}', // Reino Unido
  'es': '\u{1F1EA}\u{1F1F8}', // Espanha
  'fr': '\u{1F1EB}\u{1F1F7}', // França
  'de': '\u{1F1E9}\u{1F1EA}', // Alemanha
  'it': '\u{1F1EE}\u{1F1F9}', // Itália
};

/// Bandeira por região/país da VARIANTE (a bandeira segue a variante, não o idioma).
const Map<String, String> _regionFlags = {
  'BR': '\u{1F1E7}\u{1F1F7}', // Brasil
  'PT': '\u{1F1F5}\u{1F1F9}', // Portugal
  'AO': '\u{1F1E6}\u{1F1F4}', // Angola
  'GB': '\u{1F1EC}\u{1F1E7}', // Reino Unido
  'US': '\u{1F1FA}\u{1F1F8}', // Estados Unidos
  'AU': '\u{1F1E6}\u{1F1FA}', // Austrália
  'ES': '\u{1F1EA}\u{1F1F8}', // Espanha
  'MX': '\u{1F1F2}\u{1F1FD}', // México
  'FR': '\u{1F1EB}\u{1F1F7}', // França
  'DE': '\u{1F1E9}\u{1F1EA}', // Alemanha
  'IT': '\u{1F1EE}\u{1F1F9}', // Itália
};

String _flag(String code) => _flags[code] ?? '\u{1F310}';

/// Bandeira da VARIANTE: usa a região do código (`pt-BR` → 🇧🇷). Variantes
/// internacionais/regionais (`-STD`) e regiões sem bandeira mapeada usam globo.
String _variantFlag(LanguageVariantModel variant) {
  final parts = variant.code.split('-');
  if (parts.length < 2) return '\u{1F310}';
  final region = parts[parts.length - 1].toUpperCase();
  if (region == 'STD') return '\u{1F310}';
  return _regionFlags[region] ?? '\u{1F310}';
}

/// Rótulo de apresentação da variante. A variante internacional `-STD` não é
/// mostrada como o genérico "Internacional/Regional": é apresentada como a
/// variante específica do idioma selecionado (`pt-STD` → "Português
/// Internacional", `en-STD` → "English International", `es-STD` → "Español
/// International" etc.). Variantes regionais usam o nome do catálogo
/// (`pt-BR` → "Brasil", `pt-PT` → "Portugal", `pt-AO` → "Angola").
String _variantLabel(LanguageModel language, LanguageVariantModel variant) {
  if (variant.code.toUpperCase().endsWith('-STD')) {
    final base = language.nativeName.isNotEmpty
        ? language.nativeName
        : language.name;
    final suffix = language.code.toLowerCase() == 'pt'
        ? 'Internacional'
        : 'International';
    return '$base $suffix';
  }
  return variant.nativeName.isNotEmpty ? variant.nativeName : variant.name;
}
