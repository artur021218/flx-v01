import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:mobile/features/learning/presentation/templates/congrats_stats_template.dart';
import 'package:mobile/features/progress/models/progress_model.dart';
import 'package:mobile/features/progress/providers/progress_provider.dart';
import 'package:mobile/features/profile/models/profile.dart';
import 'package:mobile/features/profile/providers/profile_provider.dart';

import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/learning/presentation/templates/insight_template.dart';
import 'package:mobile/features/profile/repositories/profile_repository.dart';
import 'package:mobile/features/progress/repositories/progress_repository.dart';
import 'package:mobile/features/learning/presentation/templates/next_level_template.dart';
import 'package:mobile/features/learning/presentation/templates/plan_template.dart';
import 'package:mobile/features/learning/presentation/templates/progress_advice_template.dart';
import 'package:mobile/features/learning/presentation/templates/rewards_template.dart';
import 'package:mobile/features/learning/presentation/templates/selection_template.dart';
import 'package:mobile/features/learning/presentation/templates/ux_components.dart';

// Telas migradas (paridade de textos).
import 'package:mobile/features/learning/presentation/ux_020_100_t1_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_100_t3_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_100_t4_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_100_t6_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_110_t1_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_110_t2_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_110_t3_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_110_t4_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_120_t1_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_120_t2_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_120_t3_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_120_t4_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_120_t5_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_120_t6_screen.dart';
import 'package:mobile/features/achievements/models/achievement_model.dart';
import 'package:mobile/features/achievements/providers/achievements_provider.dart';
import 'package:mobile/features/achievements/repositories/achievements_repository.dart';
import 'package:mobile/features/activity_selection/providers/activity_selection_provider.dart';
import 'package:mobile/features/learning/presentation/ux_020_130_t1_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_130_t2_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_130_t3_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_130_t5_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_140_t1_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_140_t2_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_140_t3_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_140_t4_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_150_t1_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_150_t2_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_150_t3_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_160_t1_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_150_t5_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_150_t6_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_180_t1_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_170_t1_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_180_t4_screen.dart';
import 'package:mobile/features/learning/presentation/ux_020_180_t6_screen.dart';

Future<void> pump(WidgetTester tester, Widget widget) async {
  await tester.pumpWidget(MaterialApp(home: widget));
  await tester.pumpAndSettle();
}

/// Stub de [ProfileNotifier] com estado pré-definido (sem I/O). Usado apenas
/// nos testes de telas que consomem o perfil real — nunca fabrica dados.
class _ProfileNotifierStub extends ProfileNotifier {
  _ProfileNotifierStub(this._stubState)
      : super(ProfileRepository(ApiClient(_TokenStorage()))) {
    state = _stubState;
  }
  final ProfileState _stubState;
  @override
  Future<void> load() async {
    state = _stubState;
  }
}

/// Stub de [ProgressNotifier] com estado pré-definido (sem I/O). Estado
/// NEUTRO — nunca dados fabricados de progresso.
class _ProgressNotifierStub extends ProgressNotifier {
  _ProgressNotifierStub(this._stubState)
      : super(ProgressRepository(ApiClient(_TokenStorage()))) {
    state = _stubState;
  }
  final ProgressState _stubState;
  @override
  Future<void> load() async {
    state = _stubState;
  }
}

/// Stub de [AchievementsNotifier] com estado pré-definido (sem I/O). Usado
/// apenas nos testes de telas que consomem conquistas reais — o estado é
/// fornecido pelo teste, nunca fabricado pela tela.
class _AchievementsNotifierStub extends AchievementsNotifier {
  _AchievementsNotifierStub(this._stubState)
      : super(AchievementsRepository(ApiClient(_TokenStorage()))) {
    // Aplica o estado imediatamente para que o widget (que chama load() em
    // initState) já encontre os dados prontos, sem depender de async I/O.
    state = _stubState;
  }
  final AchievementsState _stubState;
  @override
  Future<void> load() async {
    state = _stubState;
  }
}

/// Stub de [ActivitySelectionNotifier] com estado pré-definido (sem I/O).
class _ActivitySelectionNotifierStub extends ActivitySelectionNotifier {
  _ActivitySelectionNotifierStub(this._stubState) : super(ApiClient(_TokenStorage())) {
    state = _stubState;
  }
  final ActivitySelectionState _stubState;
  @override
  Future<void> load() async {
    state = _stubState;
  }
}

/// Token storage de teste (sem persistência real).
class _TokenStorage extends TokenStorage {
  @override
  Future<void> clearTokens() async {}
  @override
  Future<String?> getAccessToken() async => null;
  @override
  Future<String?> getRefreshToken() async => null;
  @override
  Future<bool> hasTokens() async => false;
  @override
  Future<void> saveAccessToken(String token) async {}
  @override
  Future<void> saveRefreshToken(String token) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  group('Componentes compartilhados', () {
    testWidgets('UxStatTile exibe rótulo e valor', (tester) async {
      await pump(
        tester,
        const Scaffold(
          body: UxStatTile(data: UxStatTileData(label: 'L1', value: 'V1')),
        ),
      );
      expect(find.text('L1'), findsOneWidget);
      expect(find.text('V1'), findsOneWidget);
    });

    testWidgets('UxInfoRow exibe título, subtítulo e valor', (tester) async {
      await pump(
        tester,
        const Scaffold(
          body: UxInfoRow(
            icon: Icons.star,
            title: 'Tit',
            value: 'Val',
            subtitle: 'Sub',
          ),
        ),
      );
      expect(find.text('Tit'), findsOneWidget);
      expect(find.text('Sub'), findsOneWidget);
      expect(find.text('Val'), findsOneWidget);
    });

    testWidgets('UxStatusRow exibe o texto', (tester) async {
      await pump(
        tester,
        const Scaffold(
          body: UxStatusRow(icon: Icons.check, color: Colors.green, text: 'Feito'),
        ),
      );
      expect(find.text('Feito'), findsOneWidget);
    });

    testWidgets('UxActivityCard exibe título e badges', (tester) async {
      await pump(
        tester,
        Scaffold(
          body: UxActivityCard(
            title: 'Atividade',
            subtitle: 'Descrição',
            badges: const [UxDurationChip('15-20 min')],
          ),
        ),
      );
      expect(find.text('Atividade'), findsOneWidget);
      expect(find.text('Descrição'), findsOneWidget);
      expect(find.text('15-20 min'), findsOneWidget);
    });

    testWidgets('UxAiCard exibe título e mensagem', (tester) async {
      await pump(
        tester,
        const Scaffold(body: UxAiCard(title: 'IA', message: 'Mensagem')),
      );
      expect(find.text('IA'), findsOneWidget);
      expect(find.text('Mensagem'), findsOneWidget);
    });

    testWidgets('UxHeroCircle exibe o ícone', (tester) async {
      await pump(
        tester,
        const Scaffold(body: UxHeroCircle(icon: Icons.emoji_events, size: 120)),
      );
      expect(find.byIcon(Icons.emoji_events), findsOneWidget);
    });
  });

  group('Templates', () {
    testWidgets('CongratsStatsTemplate renderiza dados e dispara CTA', (tester) async {
      var fired = false;
      await pump(
        tester,
        CongratsStatsTemplate(
          appBarTitle: 'TituloAppBar',
          title: 'Parabéns!',
          subtitle: 'Subtitulo',
          hero: const Icon(Icons.star, size: 60),
          stats: const [
            UxStatTileData(label: 'L1', value: 'V1'),
            UxStatTileData(label: 'L2', value: 'V2'),
          ],
          motivationalCard: const UxAiCard(title: 'Dica', message: 'Mensagem IA'),
          ctaLabel: 'Continuar',
          onCta: () => fired = true,
        ),
      );
      expect(find.text('TituloAppBar'), findsOneWidget);
      expect(find.text('Parabéns!'), findsOneWidget);
      expect(find.text('Subtitulo'), findsOneWidget);
      expect(find.text('V1'), findsOneWidget);
      expect(find.text('V2'), findsOneWidget);
      expect(find.text('Mensagem IA'), findsOneWidget);
      await tester.tap(find.text('Continuar'));
      expect(fired, isTrue);
    });

    testWidgets('CongratsStatsTemplate sem stats nem CTA renderiza sem erro', (tester) async {
      await pump(tester, const CongratsStatsTemplate(title: 'Olá!'));
      expect(find.text('Olá!'), findsOneWidget);
    });

    testWidgets('ProgressAdviceTemplate renderiza itens de aconselhamento e CTA', (tester) async {
      var fired = false;
      await pump(
        tester,
        ProgressAdviceTemplate(
          title: 'Continue evoluindo!',
          adviceTitle: 'Foco',
          advice: const [
            UxAdviceItem(icon: Icons.timer, title: 'Dica 1', subtitle: 'Detalhe 1'),
            UxAdviceItem(title: 'Resumo', value: '95%'),
          ],
          ctaLabel: 'Avançar',
          onCta: () => fired = true,
        ),
      );
      expect(find.text('Continue evoluindo!'), findsOneWidget);
      expect(find.text('Foco'), findsOneWidget);
      expect(find.text('Dica 1'), findsOneWidget);
      expect(find.text('Detalhe 1'), findsOneWidget);
      expect(find.text('Resumo'), findsOneWidget);
      expect(find.text('95%'), findsOneWidget);
      await tester.tap(find.text('Avançar'));
      expect(fired, isTrue);
    });

    testWidgets('NextLevelTemplate renderiza CTAs primário e secundário', (tester) async {
      var primaryFired = false;
      var secondaryFired = false;
      await pump(
        tester,
        NextLevelTemplate(
          title: 'Próximo nível!',
          hero: const Icon(Icons.rocket_launch, size: 80),
          primaryCtaLabel: 'Continuar',
          primaryCtaIcon: Icons.arrow_forward,
          onPrimaryCta: () => primaryFired = true,
          secondaryCtaLabel: 'Voltar',
          onSecondaryCta: () => secondaryFired = true,
        ),
      );
      expect(find.text('Próximo nível!'), findsOneWidget);
      expect(find.byIcon(Icons.rocket_launch), findsOneWidget);
      await tester.tap(find.text('Continuar'));
      expect(primaryFired, isTrue);
      await tester.tap(find.text('Voltar'));
      expect(secondaryFired, isTrue);
    });

    testWidgets('SelectionTemplate renderiza heading, itens e CTA neutro', (tester) async {
      await pump(
        tester,
        SelectionTemplate(
          heading: 'Escolha uma opção',
          items: const [
            UxSelectionItem(
              icon: Icons.star,
              title: 'Opção 1',
              subtitle: 'Detalhe 1',
              trailing: Icon(Icons.chevron_right),
            ),
            UxSelectionItem(title: 'Opção 2', subtitle: 'Detalhe 2'),
          ],
          ctaLabel: 'Confirmar',
          outlinedCta: true,
        ),
      );
      expect(find.text('Escolha uma opção'), findsOneWidget);
      expect(find.text('Opção 1'), findsOneWidget);
      expect(find.text('Detalhe 1'), findsOneWidget);
      expect(find.text('Opção 2'), findsOneWidget);
      expect(find.text('Confirmar'), findsOneWidget);
    });

    testWidgets('PlanTemplate renderiza banner, seções e CTA', (tester) async {
      await pump(
        tester,
        PlanTemplate(
          banner: const Card(child: SizedBox(height: 20)),
          sections: const [
            UxPlanSection(
              title: 'Seção A',
              items: [UxPlanItem(icon: Icons.star, title: 'Item A')],
            ),
          ],
          ctaLabel: 'Ir',
          ctaIcon: Icons.arrow_forward,
        ),
      );
      expect(find.text('Seção A'), findsOneWidget);
      expect(find.text('Item A'), findsOneWidget);
      expect(find.text('Ir'), findsOneWidget);
    });

    testWidgets('RewardsTemplate renderiza recompensas e resumo', (tester) async {
      await pump(
        tester,
        RewardsTemplate(
          heading: 'Conquistas',
          rewards: const [
            UxRewardItem(
              icon: Icons.star,
              color: Colors.amber,
              title: 'R1',
              subtitle: 'Sub1',
              value: '+100 XP',
            ),
          ],
          ctaLabel: 'Ver todas',
        ),
      );
      expect(find.text('Conquistas'), findsOneWidget);
      expect(find.text('R1'), findsOneWidget);
      expect(find.text('+100 XP'), findsOneWidget);
      expect(find.text('Ver todas'), findsOneWidget);
    });

    testWidgets('InsightTemplate renderiza citação, seção e CTA', (tester) async {
      await pump(
        tester,
        InsightTemplate(
          quote: '"Frase de inspiração."',
          sections: const [
            UxPlanSection(
              title: 'Foco',
              items: [UxPlanItem(icon: Icons.lightbulb, title: 'Item I')],
            ),
          ],
          ctaLabel: 'Entendi',
        ),
      );
      expect(find.text('"Frase de inspiração."'), findsOneWidget);
      expect(find.text('Foco'), findsOneWidget);
      expect(find.text('Item I'), findsOneWidget);
      expect(find.text('Entendi'), findsOneWidget);
    });
  });
  group('Mockups migrados — paridade de textos', () {
    // Os testes dos mockups CONGRATULATÓRIOS (t1) que agora consomem dados
    // reais (UX-020-100 em diante) usam overrides de providers com estado
    // NEUTRO (nunca dados fabricados). A tela UX-020-100 usa fallback
    // "estudante" quando o perfil não traz firstName.
    testWidgets('100_t1 Congrats renderiza com dados reais (fallback estudante)', (tester) async {
      final profileState = ProfileState(
        status: ProfileStatus.loaded,
        data: ProfileModel(
          userId: 'u1',
          language: 'pt-BR',
          createdAt: DateTime(2026, 1, 1),
          updatedAt: DateTime(2026, 1, 1),
          firstName: null,
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            profileNotifierProvider.overrideWith((ref) => _ProfileNotifierStub(profileState)),
            progressProvider.overrideWith((ref) => _ProgressNotifierStub(ProgressState(
              status: ProgressStatus.loaded,
              data: ProgressModel(xp: 0, streak: 0, level: 'A1'),
            ))),
          ],
          child: const MaterialApp(home: Ux020100T1Screen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Parabéns, estudante!'), findsOneWidget);
      expect(find.text('0 🔥'), findsOneWidget);
      expect(find.text('0 XP'), findsOneWidget);
      expect(find.text('Ver meu progresso'), findsOneWidget);
    });

    testWidgets('110_t1 Congrats renderiza com dados reais (fallback estudante)', (tester) async {
      final profileState = ProfileState(
        status: ProfileStatus.loaded,
        data: ProfileModel(
          userId: 'u1',
          language: 'pt-BR',
          createdAt: DateTime(2026, 1, 1),
          updatedAt: DateTime(2026, 1, 1),
          firstName: null,
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            profileNotifierProvider.overrideWith((ref) => _ProfileNotifierStub(profileState)),
            progressProvider.overrideWith((ref) => _ProgressNotifierStub(ProgressState(
              status: ProgressStatus.loaded,
              data: ProgressModel(xp: 0, streak: 0, level: 'A1'),
            ))),
          ],
          child: const MaterialApp(home: Ux020110T1Screen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Excelente, estudante!'), findsOneWidget);
      expect(find.text('0 🔥'), findsOneWidget);
      expect(find.text('Ver minha evolução'), findsOneWidget);
    });

    testWidgets('120_t1 Congrats preserva textos', (tester) async {
      await pump(tester, const Ux020120T1Screen());
      expect(find.text('Muito bem, Ana! 🎉'), findsOneWidget);
      expect(find.text('780 XP'), findsOneWidget);
      expect(find.text('Ver minha evolução'), findsOneWidget);
    });

    testWidgets('130_t1 Congrats preserva textos', (tester) async {
      await pump(tester, const Ux020130T1Screen());
      expect(find.text('Parabéns, Ana! 🎉'), findsOneWidget);
      expect(find.text('1.560 XP'), findsOneWidget);
      expect(find.text('Ver meu resumo completo'), findsOneWidget);
    });

    testWidgets('130_t2 Um grande passo renderiza com dados do provider (stub)', (tester) async {
      // Estado fornecido pelo teste (sem I/O); dados espelham o contrato real
      // de `GET /progress`. A tela apenas consome o provider.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            progressProvider.overrideWith((ref) => _ProgressNotifierStub(ProgressState(
              status: ProgressStatus.loaded,
              data: ProgressModel(
                xp: 780,
                streak: 3,
                level: 'A2',
                competencies: const [
                  {'id': 'fluency', 'name': 'Fluência', 'score': 78},
                  {'id': 'vocabulary', 'name': 'Vocabulário', 'score': 82},
                  {'id': 'grammar', 'name': 'Gramática', 'score': 72},
                  {'id': 'pronunciation', 'name': 'Pronúncia', 'score': 76},
                ],
              ),
            ))),
          ],
          child: const MaterialApp(home: Ux020130T2Screen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Um grande passo!'), findsOneWidget);
      expect(find.textContaining('nível A2'), findsOneWidget);
      expect(find.text('Fluência'), findsOneWidget);
      expect(find.text('78%'), findsOneWidget);
      expect(find.text('Vocabulário'), findsOneWidget);
      expect(find.text('82%'), findsOneWidget);
      expect(find.text('Ver detalhes'), findsOneWidget);
      expect(find.text('Voltar ao início'), findsOneWidget);
    });

    testWidgets('130_t2 Um grande passo: competências vazias mostram hint', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            progressProvider.overrideWith((ref) => _ProgressNotifierStub(ProgressState(
              status: ProgressStatus.loaded,
              data: const ProgressModel(xp: 0, streak: 0, level: 'A1'),
            ))),
          ],
          child: const MaterialApp(home: Ux020130T2Screen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Um grande passo!'), findsOneWidget);
      expect(
        find.text('Continue praticando para ver seu desempenho por habilidade.'),
        findsOneWidget,
      );
      expect(find.text('Ver detalhes'), findsOneWidget);
    });

    testWidgets('140_t1 Próxima etapa renderiza com dados reais (fallback estudante)', (tester) async {
      final profileState = ProfileState(
        status: ProfileStatus.loaded,
        data: ProfileModel(
          userId: 'u1',
          language: 'pt-BR',
          createdAt: DateTime(2026, 1, 1),
          updatedAt: DateTime(2026, 1, 1),
          firstName: null,
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            profileNotifierProvider.overrideWith((ref) => _ProfileNotifierStub(profileState)),
            progressProvider.overrideWith((ref) => _ProgressNotifierStub(ProgressState(
              status: ProgressStatus.loaded,
              data: ProgressModel(xp: 0, streak: 0, level: 'A1'),
            ))),
          ],
          child: const MaterialApp(home: Ux020140T1Screen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Excelente, estudante!'), findsOneWidget);
      expect(find.text('0 🔥'), findsOneWidget);
      expect(find.text('0 XP'), findsOneWidget);
      expect(find.text('Ver meu progresso geral'), findsOneWidget);
    });

    testWidgets('140_t4 Congrats preserva textos', (tester) async {
      await pump(tester, const Ux020140T4Screen());
      expect(find.text('Continue sua evolução!'), findsOneWidget);
      expect(find.text('Pratique 15 min por dia'), findsOneWidget);
      expect(find.text('Escolher Jornada 3'), findsOneWidget);
    });

    testWidgets('150_t1 Congrats preserva textos', (tester) async {
      await pump(tester, const Ux020150T1Screen());
      expect(find.text('Incrível, Ana! 🎉'), findsOneWidget);
      expect(find.text('Ver minhas conquistas'), findsOneWidget);
    });

    testWidgets('150_t2 Desempenho renderiza com dados do provider (stub)', (tester) async {
      // Estado fornecido pelo teste (sem I/O); dados espelham o contrato real
      // de `GET /progress`. A tela apenas consome o provider.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            progressProvider.overrideWith((ref) => _ProgressNotifierStub(ProgressState(
              status: ProgressStatus.loaded,
              data: ProgressModel(
                xp: 780,
                streak: 3,
                level: 'A2',
                competencies: const [
                  {'id': 'fluency', 'name': 'Fluência', 'score': 78},
                  {'id': 'vocabulary', 'name': 'Vocabulário', 'score': 82},
                ],
              ),
            ))),
          ],
          child: const MaterialApp(home: Ux020150T2Screen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Continue assim!'), findsOneWidget);
      expect(find.textContaining('A2'), findsWidgets);
      expect(find.text('Fluência'), findsOneWidget);
      expect(find.text('78%'), findsOneWidget);
      expect(find.text('Vocabulário'), findsOneWidget);
      expect(find.text('82%'), findsOneWidget);
      expect(find.text('Ver relatório completo'), findsOneWidget);
      expect(find.text('Próximos desafios'), findsOneWidget);
    });

    testWidgets('150_t2 Desempenho: competências vazias mostram hint', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            progressProvider.overrideWith((ref) => _ProgressNotifierStub(ProgressState(
              status: ProgressStatus.loaded,
              data: const ProgressModel(xp: 0, streak: 0, level: 'A1'),
            ))),
          ],
          child: const MaterialApp(home: Ux020150T2Screen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Continue assim!'), findsOneWidget);
      expect(
        find.text('Continue praticando para ver seu desempenho por habilidade.'),
        findsOneWidget,
      );
      expect(find.text('Ver relatório completo'), findsOneWidget);
    });

    testWidgets('160_t1 Escolha atividades renderiza recomendação e catálogo (stub)', (tester) async {
      // Dados espelham o contrato real de `GET /activities` +
      // `GET /recommendation/current`. A tela apenas consome o provider.
      final activityState = ActivitySelectionState(
        status: ActivitySelectionStatus.loaded,
        recommended: const {
          'activityId': 'rec-1',
          'title': 'Conversação – Viagens',
          'reason': 'Baseado no seu progresso',
        },
        catalog: const [
          {
            'id': 'act-1',
            'title': 'Vocabulário – Aeroporto',
            'category': 'vocabulary',
            'difficulty': 'easy',
            'estimatedMinutes': 10,
          },
          {
            'id': 'act-2',
            'title': 'Pronúncia – Sons do inglês',
            'category': 'speaking',
            'difficulty': 'easy',
            'estimatedMinutes': 10,
          },
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            activitySelectionProvider.overrideWith(
              (ref) => _ActivitySelectionNotifierStub(activityState),
            ),
          ],
          child: const MaterialApp(home: Ux020160T1Screen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Escolha • Pratique • Conquiste'), findsOneWidget);
      expect(find.text('Conversação – Viagens'), findsOneWidget);
      expect(find.text('Recomendado para você'), findsOneWidget);
      expect(find.text('Vocabulário – Aeroporto'), findsOneWidget);
      expect(find.text('Pronúncia – Sons do inglês'), findsOneWidget);
      expect(find.text('10 min'), findsNWidgets(2));
      expect(find.text('Ver todas as atividades'), findsOneWidget);
    });

    testWidgets('170_t1 Conquistas bloqueadas: exibe apenas bloqueadas reais', (tester) async {
      // Dados espelham o contrato real de `GET /achievements`: uma desbloqueada
      // e outra bloqueada. A tela deve mostrar SOMENTE a bloqueada.
      final achievementsState = const AchievementsState(
        status: AchievementsStatus.loaded,
        data: [
          AchievementModel(
            id: 'first_activity',
            code: 'first_activity',
            title: 'Primeira Atividade',
            description: 'Complete sua primeira atividade',
            icon: 'star',
            isUnlocked: true,
            progress: 100,
          ),
          AchievementModel(
            id: 'streak_3',
            title: '3 Dias Seguidos',
            description: 'Mantenha uma sequência de 3 dias',
            icon: 'whatshot',
            isUnlocked: false,
            progress: 40,
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            achievementsProvider.overrideWith(
              (ref) => _AchievementsNotifierStub(achievementsState),
            ),
          ],
          child: const MaterialApp(home: Ux020170T1Screen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Próximos desafios'), findsOneWidget);
      expect(find.text('3 Dias Seguidos'), findsOneWidget);
      expect(find.text('Mantenha uma sequência de 3 dias'), findsOneWidget);
      // Desbloqueada NÃO aparece como bloqueada.
      expect(find.text('Primeira Atividade'), findsNothing);
      expect(find.text('Ver todas as conquistas'), findsOneWidget);
    });

    testWidgets('170_t1 Conquistas bloqueadas: vazio mostra hint', (tester) async {
      final emptyState = const AchievementsState(
        status: AchievementsStatus.loaded,
        data: [
          AchievementModel(
            id: 'all',
            title: 'Tudo desbloqueado',
            description: 'Todas conquistas desbloqueadas',
            isUnlocked: true,
            progress: 100,
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            achievementsProvider.overrideWith(
              (ref) => _AchievementsNotifierStub(emptyState),
            ),
          ],
          child: const MaterialApp(home: Ux020170T1Screen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Conquistas bloqueadas'), findsWidgets);
      expect(
        find.text('Você desbloqueou todas as conquistas disponíveis! 👏'),
        findsOneWidget,
      );
      expect(find.text('Ver todas as conquistas'), findsOneWidget);
    });

    testWidgets('150_t6 Congrats preserva textos', (tester) async {
      await pump(tester, const Ux020150T6Screen());
      expect(find.text('Prontos para o próximo nível?'), findsOneWidget);
      expect(find.text('Escolher próximo desafio'), findsOneWidget);
      expect(find.text('Ir para Home'), findsOneWidget);
    });

    testWidgets('180_t1 Conquista finalizada: celebra conquista desbloqueada real', (tester) async {
      // Dados espelham o contrato real: uma conquista desbloqueada + perfil e
      // progresso reais. A tela consome apenas esses providers.
      final achievementsState = AchievementsState(
        status: AchievementsStatus.loaded,
        data: [
          AchievementModel(
            id: 'first_activity',
            code: 'first_activity',
            title: 'Primeira Atividade',
            description: 'Complete sua primeira atividade',
            icon: 'star',
            isUnlocked: true,
            progress: 100,
          ),
        ],
      );
      final profileState = ProfileState(
        status: ProfileStatus.loaded,
        data: ProfileModel(
          userId: 'u1',
          language: 'pt-BR',
          createdAt: DateTime(2026, 1, 1),
          updatedAt: DateTime(2026, 1, 1),
          firstName: 'Ana',
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            achievementsProvider.overrideWith(
              (ref) => _AchievementsNotifierStub(achievementsState),
            ),
            profileNotifierProvider.overrideWith(
              (ref) => _ProfileNotifierStub(profileState),
            ),
            progressProvider.overrideWith(
              (ref) => _ProgressNotifierStub(ProgressState(
                status: ProgressStatus.loaded,
                data: const ProgressModel(xp: 2450, streak: 8, level: 'A2'),
              )),
            ),
          ],
          child: const MaterialApp(home: Ux020180T1Screen()),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(find.textContaining('Parabéns, Ana!'), findsOneWidget);
      expect(find.text('Ver meu progresso'), findsOneWidget);
    });

    testWidgets('180_t1 Conquista finalizada: sem conquista desbloqueada mostra empty', (tester) async {
      final emptyState = const AchievementsState(
        status: AchievementsStatus.loaded,
        data: [
          AchievementModel(
            id: 'locked',
            title: 'Bloqueada',
            description: 'Ainda não desbloqueada',
            isUnlocked: false,
            progress: 20,
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            achievementsProvider.overrideWith(
              (ref) => _AchievementsNotifierStub(emptyState),
            ),
          ],
          child: const MaterialApp(home: Ux020180T1Screen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Você ainda não desbloqueou conquistas.'), findsOneWidget);
      expect(find.text('Ver conquistas'), findsOneWidget);
    });

    testWidgets('100_t6 Congrats preserva textos', (tester) async {
      await pump(tester, const Ux020100T6Screen());
      expect(find.text('Foi um prazer aprender com você hoje! 👋'), findsOneWidget);
      expect(find.text('Pratique diariamente'), findsOneWidget);
      expect(find.text('Voltar para Home'), findsOneWidget);
    });

    testWidgets('120_t6 Congrats preserva textos', (tester) async {
      await pump(tester, const Ux020120T6Screen());
      expect(find.text('O melhor ainda está por vir!'), findsOneWidget);
      expect(find.text('XP acumulado'), findsOneWidget);
      expect(find.text('Ir para Home'), findsOneWidget);
    });

    testWidgets('180_t6 Congrats preserva textos', (tester) async {
      await pump(tester, const Ux020180T6Screen());
      expect(find.text('Você chegou até aqui!'), findsOneWidget);
      expect(find.text('Compartilhe sua conquista'), findsOneWidget);
      expect(find.text('Ir para Home'), findsOneWidget);
    });

    testWidgets('100_t3 Plan preserva textos', (tester) async {
      await pump(tester, const Ux020100T3Screen());
      expect(find.text('Metas sugeridas para você'), findsOneWidget);
      expect(find.text('Viajar com confiança'), findsOneWidget);
      expect(find.text('Escolher meta'), findsOneWidget);
    });

    testWidgets('100_t4 Plan preserva textos', (tester) async {
      await pump(tester, const Ux020100T4Screen());
      expect(find.text('Meta escolhida'), findsOneWidget);
      expect(find.text('Foco principal'), findsOneWidget);
      expect(find.text('Começar agora'), findsOneWidget);
    });

    testWidgets('110_t2 Plan preserva textos', (tester) async {
      await pump(tester, const Ux020110T2Screen());
      expect(find.text('56% concluído'), findsOneWidget);
      expect(find.text('Próximos marcos'), findsOneWidget);
      expect(find.text('Ver plano completo'), findsOneWidget);
    });

    testWidgets('110_t3 Plan preserva textos', (tester) async {
      await pump(tester, const Ux020110T3Screen());
      expect(find.text('Recomendado para você'), findsOneWidget);
      expect(find.text('Conversa – Viagens'), findsOneWidget);
      expect(find.text('Iniciar prática'), findsOneWidget);
    });

    testWidgets('120_t3 Plan preserva textos', (tester) async {
      await pump(tester, const Ux020120T3Screen());
      expect(find.text('Próximos objetivos'), findsOneWidget);
      expect(find.text('1.980 / 2.400 XP'), findsOneWidget);
      expect(find.text('Ver detalhes do plano'), findsOneWidget);
    });

    testWidgets('120_t4 Plan preserva textos', (tester) async {
      await pump(tester, const Ux020120T4Screen());
      expect(find.text('Conversação – Restaurantes'), findsOneWidget);
      expect(find.text('Iniciar recomendada'), findsOneWidget);
      expect(find.text('Escolher outra atividade'), findsOneWidget);
    });

    testWidgets('140_t2 Plan preserva textos', (tester) async {
      await pump(tester, const Ux020140T2Screen());
      expect(find.text('Meta sugerida para você'), findsOneWidget);
      expect(find.text('Por que esta jornada?'), findsOneWidget);
      expect(find.text('Ver detalhes da Jornada 3'), findsOneWidget);
    });

    testWidgets('140_t3 Plan preserva textos', (tester) async {
      await pump(tester, const Ux020140T3Screen());
      expect(find.text('Jornadas recomendadas para você'), findsOneWidget);
      expect(find.text('Fazer teste de nível'), findsOneWidget);
    });

    testWidgets('150_t3 Plan preserva textos', (tester) async {
      await pump(tester, const Ux020150T3Screen());
      expect(find.text('Escolha seu próximo foco'), findsOneWidget);
      expect(find.text('Escolher jornada'), findsWidgets);
      expect(find.text('Ver todas as jornadas'), findsOneWidget);
    });

    testWidgets('150_t5 Plan preserva textos', (tester) async {
      await pump(tester, const Ux020150T5Screen());
      expect(find.text('Plano personalizado'), findsOneWidget);
      expect(find.text('Foco da semana'), findsOneWidget);
      expect(find.text('Ver plano completo'), findsOneWidget);
    });

    testWidgets('120_t2 Novas conquistas renderiza com dados do provider (stub)', (tester) async {
      // Estado fornecido pelo teste (sem I/O); dados espelham o contrato real
      // de `GET /achievements`. A tela apenas consume — nunca fabrica.
      final achievementsState = const AchievementsState(
        status: AchievementsStatus.loaded,
        data: [
          AchievementModel(
            id: 'first_activity',
            code: 'first_activity',
            title: 'Primeira Atividade',
            description: 'Complete sua primeira atividade',
            icon: 'star',
            isUnlocked: true,
            progress: 100,
          ),
          AchievementModel(
            id: 'streak_3',
            title: '3 Dias Seguidos',
            description: 'Mantenha uma sequência de 3 dias',
            icon: 'whatshot',
            isUnlocked: false,
            progress: 40,
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            achievementsProvider.overrideWith(
              (ref) => _AchievementsNotifierStub(achievementsState),
            ),
          ],
          child: const MaterialApp(home: Ux020120T2Screen()),
        ),
      );
      await tester.pumpAndSettle();

      // Apenas conquistas desbloqueadas aparecem como "novas conquistas".
      expect(find.text('Recompensas recentes'), findsOneWidget);
      expect(find.text('Primeira Atividade'), findsOneWidget);
      expect(find.text('Complete sua primeira atividade'), findsOneWidget);
      // Restrições: conquista bloqueada NÃO é listada como nova.
      expect(find.text('3 Dias Seguidos'), findsNothing);
      // Resumo com contagem real (1 desbloqueada).
      expect(find.text('1 conquista'), findsOneWidget);
      expect(find.text('Ver todas as conquistas'), findsOneWidget);
    });

    testWidgets('120_t2 Novas conquistas: vazio mostra hint e CTA', (tester) async {
      final emptyState = const AchievementsState(
        status: AchievementsStatus.loaded,
        data: [],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            achievementsProvider.overrideWith(
              (ref) => _AchievementsNotifierStub(emptyState),
            ),
          ],
          child: const MaterialApp(home: Ux020120T2Screen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Recompensas recentes'), findsOneWidget);
      expect(
        find.text('Continue praticando para desbloquear suas primeiras conquistas.'),
        findsOneWidget,
      );
      expect(find.text('0 conquistas'), findsOneWidget);
      expect(find.text('Ver todas as conquistas'), findsOneWidget);
    });

    testWidgets('130_t3 Rewards preserva textos', (tester) async {
      await pump(tester, const Ux020130T3Screen());
      expect(find.text('Explorador'), findsOneWidget);
      expect(find.text('4 badges'), findsOneWidget);
      expect(find.text('Ver detalhes as conquistas'), findsOneWidget);
    });

    testWidgets('180_t4 Rewards preserva textos', (tester) async {
      await pump(tester, const Ux020180T4Screen());
      expect(find.text('Novos emblemas'), findsOneWidget);
      expect(find.text('Conversador'), findsOneWidget);
      expect(find.text('Ver todos os emblemas'), findsOneWidget);
    });

    testWidgets('110_t4 Insight preserva textos', (tester) async {
      await pump(tester, const Ux020110T4Screen());
      expect(find.text('Estratégias que funcionam'), findsOneWidget);
      expect(find.text('Entendi, vamos lá!'), findsOneWidget);
    });

    testWidgets('120_t5 Insight preserva textos', (tester) async {
      await pump(tester, const Ux020120T5Screen());
      expect(find.text('Foco de hoje'), findsOneWidget);
      expect(find.text('Desafio rápido'), findsOneWidget);
      expect(find.text('Aceitar desafio'), findsOneWidget);
    });

    testWidgets('130_t5 Insight preserva textos', (tester) async {
      await pump(tester, const Ux020130T5Screen());
      expect(find.text('O que você vai trabalhar'), findsOneWidget);
      expect(find.text('Comece quando quiser!'), findsOneWidget);
      expect(find.text('Começar Jornada 3'), findsOneWidget);
    });
  });
}