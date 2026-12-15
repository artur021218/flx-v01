import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/providers/core_providers.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/summary/screens/learning_summary_screen.dart';

class _TokenStorage extends TokenStorage {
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
  _FakeApiClient({this.summary}) : super(_TokenStorage());
  final Map<String, dynamic>? summary;

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: (summary ?? <String, dynamic>{
        'sessionId': 'sess-1',
        'duration': 120,
        'xp': 52,
        'topicsCompleted': 3,
        'overallScore': 85,
        'competencies': [
          {'name': 'Fluência', 'score': 85},
        ],
        'exerciseSeconds': 690,
        'speechSeconds': 258,
        'sessionActiveSeconds': 690,
      }) as T,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpSummary(
    WidgetTester tester, {
    _FakeApiClient? api,
  }) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiClientProvider.overrideWithValue(api ?? _FakeApiClient()),
          tokenStorageProvider.overrideWithValue(_TokenStorage()),
        ],
        child: const MaterialApp(
          home: LearningSummaryScreen(sessionId: 'sess-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Summary: exerciseSeconds=690 -> 11m 30s e speechSeconds=258 -> 4m 18s',
    (tester) async {
      await pumpSummary(tester);

      expect(find.text('Tempo de exercício'), findsOneWidget);
      expect(find.text('11m 30s'), findsOneWidget);
      expect(find.text('Tempo de fala'), findsOneWidget);
      expect(find.text('4m 18s'), findsOneWidget);

      // Duração legada preservada e formatada (120s -> 2m 00s).
      expect(find.text('Duração'), findsOneWidget);
      expect(find.text('2m 00s'), findsOneWidget);

      // Nunca inteiro cru.
      expect(find.textContaining('690 min'), findsNothing);
      expect(find.textContaining('258 min'), findsNothing);
    },
  );

  testWidgets('Summary: zero segundos -> 0s sem texto inválido', (tester) async {
    await pumpSummary(
      tester,
      api: _FakeApiClient(
        summary: <String, dynamic>{
          'sessionId': 'sess-1',
          'duration': 60,
          'xp': 0,
          'topicsCompleted': 0,
          'overallScore': 0,
          'exerciseSeconds': 0,
          'speechSeconds': 0,
        },
      ),
    );

    expect(find.text('Tempo de exercício'), findsOneWidget);
    expect(find.text('0s'), findsNWidgets(2)); // exercício e fala
    expect(find.text('1m 00s'), findsOneWidget); // duração preservada
  });
}