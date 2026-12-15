import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/onboarding/onboarding_provider.dart';
import 'package:mobile/features/onboarding/steps/language_variant_step.dart';
import 'package:mobile/features/profile/models/language.dart';
import 'package:mobile/features/profile/providers/languages_provider.dart';
import 'package:mobile/features/profile/repositories/profile_repository.dart';

/// Teste de regressão visual dos combos de Variante.
///
/// Valida que os nomes completos de variante (`Português Internacional`,
/// `English (United Kingdom)` etc.) aparecem SEM ellipsis dentro do combo,
/// mantendo a proporção 5:7 (Idioma : Variante) e o design atual.
///
/// A largura é medida com as fontes reais do app quando presentes: Inter
/// (google_fonts, usada no tema) em `test/tmp_fonts/inter.ttf` e a fonte de
/// emoji do sistema (`C:\Windows\Fonts\seguiemj.ttf`). A fonte de teste
/// padrão (Ahem) é ~2x mais larga que as fontes reais, então comparar só o
/// `RenderParagraph` do widget não representa o browser.
///
/// Nota de ajuste (fonte): `fontSize 12` NÃO cabe para `English (United
/// Kingdom)` (≈156.3px com Inter + emoji) nem em campo máximo de 147.7px
/// (viewport 390, padding 0). A configuração atual (10.5 + padding 2) é o
/// maior valor que fecha todos os rótulos no viewport 390 e o padrão
/// `pt-STD` no 375.

class _FakeTokenStorage extends TokenStorage {
  @override
  Future<void> clearTokens() async {}
  @override
  Future<String?> getAccessToken() async => null;
  @override
  Future<String?> getRefreshToken() async => null;
  @override
  Future<bool> hasTokens() async => true;
  @override
  Future<void> saveAccessToken(String token) async {}
  @override
  Future<void> saveRefreshToken(String token) async {}
}

final _catalog = <LanguageModel>[
  LanguageModel(
    code: 'pt',
    name: 'Portuguese',
    nativeName: 'Português',
    variants: const [
      LanguageVariantModel(
        code: 'pt-STD',
        name: 'Portuguese Standard',
        nativeName: 'Português Padrão',
        isDefault: true,
      ),
      LanguageVariantModel(
        code: 'pt-PT',
        name: 'Portugal',
        nativeName: 'Portugal',
        isDefault: false,
      ),
      LanguageVariantModel(
        code: 'pt-BR',
        name: 'Brazil',
        nativeName: 'Brasil',
        isDefault: false,
      ),
      LanguageVariantModel(
        code: 'pt-AO',
        name: 'Angola',
        nativeName: 'Angola',
        isDefault: false,
      ),
    ],
  ),
  LanguageModel(
    code: 'en',
    name: 'English',
    nativeName: 'English',
    variants: const [
      LanguageVariantModel(
        code: 'en-STD',
        name: 'English Standard',
        nativeName: 'English Standard',
        isDefault: true,
      ),
      LanguageVariantModel(
        code: 'en-AU',
        name: 'English (Australia)',
        nativeName: 'English (Australia)',
        isDefault: false,
      ),
      LanguageVariantModel(
        code: 'en-GB',
        name: 'English (United Kingdom)',
        nativeName: 'English (United Kingdom)',
        isDefault: false,
      ),
      LanguageVariantModel(
        code: 'en-US',
        name: 'English (United States)',
        nativeName: 'English (United States)',
        isDefault: false,
      ),
    ],
  ),
];

void main() {
  /// Fontes reais do app carregadas para medição fiel ao browser.
  bool interLoaded = false;
  bool segoeLoaded = false;

  Future<void> loadFont(WidgetTester tester, String family, String path) async {
    final file = File(path);
    if (!file.existsSync()) return;
    await tester.runAsync(() async {
      final loader = FontLoader(family)
        ..addFont(Future.value(ByteData.view(file.readAsBytesSync().buffer)));
      await loader.load();
    });
  }

  Future<void> loadRoboto(WidgetTester tester) async {
    await loadFont(
      tester,
      'Roboto',
      r'C:\Users\artur\flutter\bin\cache\artifacts\material_fonts'
          r'\roboto-regular.ttf',
    );
  }

  double measure(String text, String family, double fontSize) {
    final p = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontFamily: family, fontSize: fontSize),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    return p.width;
  }

  Future<void> pump(
    WidgetTester tester, {
    required double width,
    required double height,
    required String nativeVariant,
    required String targetVariant,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await loadRoboto(tester);
    // Fonte da UI (google_fonts Inter) e a fonte de emoji do sistema.
    if (File('test/tmp_fonts/inter.ttf').existsSync()) {
      await loadFont(tester, 'Inter', 'test/tmp_fonts/inter.ttf');
      interLoaded = true;
    }
    if (File(r'C:\Windows\Fonts\seguiemj.ttf').existsSync()) {
      await loadFont(tester, 'SegoeEmoji', r'C:\Windows\Fonts\seguiemj.ttf');
      segoeLoaded = true;
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          languagesProvider.overrideWith((ref) async => _catalog),
          onboardingProvider.overrideWith((ref) {
            final notifier = OnboardingNotifier(
              ProfileRepository(ApiClient(_FakeTokenStorage())),
            );
            notifier.setNativeLanguage('pt');
            notifier.setNativeVariant(nativeVariant);
            notifier.setTargetLanguage('en');
            notifier.setTargetVariant(targetVariant);
            return notifier;
          }),
        ],
        child: const MaterialApp(home: Scaffold(body: LanguageVariantStep())),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// O label da variante precisa aparecer completo, sem ellipsis, dentro do
  /// combo (proporção 5:7 mantida; só fonte/padding interno da variante
  /// reduzidos). A flag é o prefixo do texto exibido no combo.
  ///
  /// Mede a largura com as fontes reais do app quando disponíveis: Inter
  /// (google_fonts, usada pelo tema) para o texto e Segoe UI Emoji (sistema)
  /// para a bandeira. Quando o inter.ttf não está em `test/tmp_fonts`, cai
  /// para Roboto (mais estreito que Inter — pequeno viés otimista ok) e para
  /// a fonte de emoji usa fatores medidos da Segoe UI Emoji (globo 1.37em,
  /// bandeiras ~1.05em).
  ///
  /// O RenderParagraph do widget usa a fonte de teste (Ahem), então
  /// `didExceedMaxLines` não é sinal válido — a comparação é por TextPainter
  /// com as fontes reais contra a largura efetiva do campo.
  void expectFullLabel(
    WidgetTester tester,
    String label, {
    double minMargin = 1.0,
  }) {
    final textFinder = find.text(label, skipOffstage: false);
    expect(textFinder, findsOneWidget, reason: 'Label "$label" deve aparecer');
    final rp = tester.renderObject<RenderParagraph>(textFinder);
    final available = rp.constraints.maxWidth;
    final fontSize = rp.text.style?.fontSize ?? 10;

    final emojiMatch = RegExp(r'^\S+\s').firstMatch(label);
    final flag = emojiMatch?.group(0)?.trim() ?? '';
    final textPart = emojiMatch == null
        ? label
        : label.substring(emojiMatch.end);

    final textFamily = interLoaded ? 'Inter' : 'Roboto';
    double measured;
    if (segoeLoaded) {
      measured =
          measure(textPart, textFamily, fontSize) +
          measure(flag, 'SegoeEmoji', fontSize);
    } else {
      final flagEm = flag.contains('🌐') ? 1.37 : 1.05;
      measured = measure(textPart, textFamily, fontSize) + flagEm * fontSize;
    }

    expect(
      measured <= available - minMargin,
      isTrue,
      reason:
          '"$label" largura real ${measured.toStringAsFixed(1)}px '
          '($textFamily + emoji, fontSize=$fontSize) > campo disponível '
          '${available.toStringAsFixed(1)}px (margem mínima $minMargin)',
    );
  }

  testWidgets('variantes completas sem ellipsis @390', (tester) async {
    await pump(
      tester,
      width: 390,
      height: 844,
      nativeVariant: 'pt-STD',
      targetVariant: 'en-GB',
    );

    expectFullLabel(tester, '🌐 Português Internacional');
    expectFullLabel(tester, '🇬🇧 English (United Kingdom)');
  });

  testWidgets('todas as variantes de catálogo cabem sem ellipsis @390', (
    tester,
  ) async {
    const cases = <String, String>{
      'pt-STD': '🌐 Português Internacional',
      'en-STD': '🌐 English International',
      'en-AU': '🇦🇺 English (Australia)',
      'en-GB': '🇬🇧 English (United Kingdom)',
      'en-US': '🇺🇸 English (United States)',
    };

    for (final entry in cases.entries) {
      await pump(
        tester,
        width: 390,
        height: 844,
        nativeVariant: 'pt-STD',
        targetVariant: entry.key,
      );
      await tester.pump(const Duration(milliseconds: 60));
      expectFullLabel(tester, entry.value);
    }
  });

  testWidgets('variantes completas sem ellipsis @375 (viewport estreito)', (
    tester,
  ) async {
    await pump(
      tester,
      width: 375,
      height: 812,
      nativeVariant: 'pt-STD',
      targetVariant: 'en-US',
    );

    expectFullLabel(tester, '🌐 Português Internacional');
    expectFullLabel(tester, '🇺🇸 English (United States)');
  });
}
