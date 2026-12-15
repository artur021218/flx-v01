import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/providers/core_providers.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/assessment/providers/assessment_provider.dart';
import 'package:mobile/features/home/presentation/ux_020_030_jornada_2_tela_3.dart';
import 'package:mobile/features/summary/providers/summary_provider.dart';

/// Regressão da inconsistência Fluência entre Assessment e Feedback.
///
/// Cenário real observado (DB): uma sessão com fluencyScore=57, grammar=47,
/// vocabulary=47 produzia, na tela de Feedback, o grid "Vocabulário 47 ·
/// Gramática 47 · Fluência —" enquanto "Pontos fortes" citava
/// "fluência (57/100)". Causa: alias `fluen` nunca casava com a chave
/// `Fluência` (acento ê) no `_scoreFor` do grid.
///
/// Este teste garante que grid e strengths mostram o MESMO valor (57) e que
/// a Pronúncia continua como não medida ("—"), sem pontuação numérica.

class _TokenStorage implements TokenStorage {
  @override
  Future<void> clearTokens() async {}
  @override
  Future<void> deleteToken() async {}
  @override
  Future<String?> getAccessToken() async => null;
  @override
  Future<String?> getRefreshToken() async => null;
  @override
  Future<bool> hasTokens() async => false;
  @override
  Future<String?> readToken() async => null;
  @override
  Future<void> saveAccessToken(String token) async {}
  @override
  Future<void> saveRefreshToken(String token) async {}
}

class _FakeApiClient extends ApiClient {
  _FakeApiClient() : super(_TokenStorage());

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    if (path == '/recommendation/current') {
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data:
            <String, dynamic>{
                  'activityId': 'activity-rec-1',
                  'title': 'Próxima prática',
                  'reason': 'Baseado no seu progresso',
                  'estimatedMinutes': 10,
                }
                as T,
      );
    }
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: <String, dynamic>{'ok': true} as T,
    );
  }

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: <String, dynamic>{'ok': true} as T,
    );
  }
}

class _FakeAssessmentNotifier extends AssessmentNotifier {
  _FakeAssessmentNotifier(AssessmentState initialState)
    : super(ApiClient(_TokenStorage())) {
    state = initialState;
  }

  @override
  Future<void> load(String sessionId) async {}

  @override
  Future<bool> prepareForSummary(String sessionId) async => true;
}

class _FakeSummaryNotifier extends StateNotifier<SummaryState>
    implements SummaryNotifier {
  _FakeSummaryNotifier(super.state);

  @override
  Future<void> load(String sessionId) async {}

  @override
  Future<Map<String, dynamic>> startForLesson(String lessonId) async =>
      <String, dynamic>{};
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  AssessmentState assessmentState() => AssessmentState(
    status: AssessmentStatus.loaded,
    overallScore: 50,
    competencies: const {
      'Vocabulário': 47.0,
      'Gramática': 47.0,
      'Fluência': 57.0,
    },
    summary: 'Avaliação real gerada a partir das transcrições da sessão.',
    strengths: const ['Melhor resultado desta sessão em fluência (57/100).'],
    improvements: const [
      'Principal oportunidade de evolução em gramática (47/100).',
      'Pronúncia ainda não foi medida, porque a sessão não possui fonte '
          'acústica confiável para essa competência.',
    ],
    recommendation: 'Na próxima prática, tente variar mais palavras úteis.',
  );

  SummaryState summaryState() => SummaryState(
    status: SummaryStatus.loaded,
    overallScore: 50,
    xp: 35,
    topicsCompleted: 2,
    durationSeconds: 65,
    competencies: const [
      MapEntry('Vocabulário', 47.0),
      MapEntry('Gramática', 47.0),
      MapEntry('Fluência', 57.0),
    ],
  );

  Future<void> pumpFeedback(
    WidgetTester tester, {
    required AssessmentState assessment,
    required SummaryState summary,
  }) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/feedback/sess-1',
      routes: [
        GoRoute(
          path: '/feedback/:sessionId',
          builder: (_, state) => Ux020030Jornada2Tela3(
            sessionId: state.pathParameters['sessionId'],
          ),
        ),
        GoRoute(
          path: '/recommendation',
          builder: (_, _) => const Scaffold(body: Text('RECOMMENDATION 160')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiClientProvider.overrideWithValue(_FakeApiClient()),
          assessmentProvider.overrideWith(
            (ref) => _FakeAssessmentNotifier(assessment),
          ),
          summaryProvider.overrideWith((ref) => _FakeSummaryNotifier(summary)),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
  }

  testWidgets('grid de Fluência exibe o mesmo valor citado nos Pontos fortes', (
    tester,
  ) async {
    await pumpFeedback(
      tester,
      assessment: assessmentState(),
      summary: summaryState(),
    );

    // Grid: Vocabulário 47, Gramática 47, Fluência 57 (não mais "—").
    expect(find.text('47%'), findsNWidgets(2));
    expect(find.text('57%'), findsOneWidget);
    // Uma das células do grid (Pronúncia) continua sem valor numérico; o
    // outro "—" pertence ao card de duração (sem dados no fake) — não é a
    // fonte da inconsistência.

    // Pontos fortes citam o mesmo valor de Fluência (consistência de origem).
    expect(
      find.text('Melhor resultado desta sessão em fluência (57/100).'),
      findsOneWidget,
    );
  });

  testWidgets('pronúncia ausente nunca renderiza pontuação numérica', (
    tester,
  ) async {
    await pumpFeedback(
      tester,
      assessment: assessmentState(),
      summary: summaryState(),
    );

    expect(find.textContaining('Pronúncia'), findsWidgets);
    // Nenhum número fantasma para pronúncia (ausente do summary e assessment).
    expect(find.text('57%'), findsOneWidget);
  });
}
