/// Renderização das telas de apoio (app_support / UX-A).
///
/// ux_a010 → Você está offline
/// ux_a020 → Sem conexão
/// ux_a030 → Ops! Algo deu errado (erro de servidor)
/// ux_a040 → Nova versão disponível
///
/// Verifica apenas a fidelidade visual básica (título/texto/botões presentes,
/// botões habilitados, itens clicáveis). NÃO testa backend, navegação real nem
/// integrações de negócio.
///
/// Run: flutter test test/features/app_support/ux_app_support_test.dart
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/app_support/presentation/ux_a010.dart';
import 'package:mobile/features/app_support/presentation/ux_a020.dart';
import 'package:mobile/features/app_support/presentation/ux_a030.dart';
import 'package:mobile/features/app_support/presentation/ux_a040.dart';

Widget _wrap(Widget screen) {
  return MaterialApp(
    theme: AppTheme.light,
    home: screen,
  );
}

/// Localiza o [FilledButton] com [label] e retorna seu widget (para inspecionar
/// se está habilitado via onPressed != null).
FilledButton _button(WidgetTester tester, String label) {
  final finder = find.widgetWithText(FilledButton, label);
  expect(finder, findsOneWidget, reason: 'esperava botão "$label"');
  return tester.widget<FilledButton>(finder);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ux_a010 — Você está offline', () {
    testWidgets('render título, texto e botões habilitados', (tester) async {
      await tester.pumpWidget(_wrap(const UxOfflineScreen()));

      expect(find.text('Você está offline'), findsOneWidget);
      expect(find.textContaining('não está conectado'), findsOneWidget);

      final primary = _button(tester, 'TENTAR NOVAMENTE');
      expect(primary.onPressed, isNotNull, reason: 'botão deve estar habilitado');

      final secondary = find.widgetWithText(OutlinedButton, 'CONTINUAR OFFLINE');
      expect(secondary, findsOneWidget);
      expect(tester.widget<OutlinedButton>(secondary).onPressed, isNotNull);
    });
  });

  group('ux_a020 — Sem conexão', () {
    testWidgets('mostra título, texto e botão habilitado', (tester) async {
      await tester.pumpWidget(_wrap(const UxNoConnectionScreen()));

      expect(find.text('Sem conexão'), findsOneWidget);
      expect(find.textContaining('Verifique sua conexão'), findsOneWidget);

      final btn = _button(tester, 'TENTAR NOVAMENTE');
      expect(btn.onPressed, isNotNull);
    });
  });

  group('ux_a030 — Erro de servidor', () {
    testWidgets('mostra título, texto e botão habilitado', (tester) async {
      await tester.pumpWidget(_wrap(const UxServerErrorScreen()));

      expect(find.text('Ops! Algo deu errado'), findsOneWidget);
      expect(find.textContaining('conectar'), findsOneWidget);

      final btn = _button(tester, 'TENTAR NOVAMENTE');
      expect(btn.onPressed, isNotNull);
    });
  });

  group('ux_a040 — Nova versão disponível', () {
    testWidgets('mostra título, texto e botão habilitado', (tester) async {
      await tester.pumpWidget(_wrap(const UxNewVersionScreen()));

      expect(find.text('Nova versão disponível'), findsOneWidget);
      expect(find.textContaining('Atualize'), findsOneWidget);

      final btn = _button(tester, 'ATUALIZAR AGORA');
      expect(btn.onPressed, isNotNull);
    });
  });
}