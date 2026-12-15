import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/providers/core_providers.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/pronunciation_poc/pronunciation_poc_screen.dart';
import 'package:mobile/features/speech/providers/speech_provider.dart';
import 'package:mobile/features/speech/services/recorder_service.dart';

/// Widget test do POC de Pronunciation Assessment (isolado).
/// Valida o plumbing da tela: carregar engines/frases → gravar (fake) →
/// avaliar (fake API) → renderizar resultado normalizado.
/// Nenhuma engine real é chamada; nenhum score é fabricado fora do fake.

class _FakeTokenStorage implements TokenStorage {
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
  _FakeApiClient() : super(_FakeTokenStorage());

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    if (path == '/poc/pronunciation/engines') {
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data:
            <dynamic>[
                  {'id': 'azure', 'configured': false},
                  {'id': 'speechace', 'configured': false},
                ]
                as T,
      );
    }
    if (path == '/poc/pronunciation/phrases') {
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data:
            <dynamic>[
                  {
                    'id': 'sports-01',
                    'text': 'I play football on weekends.',
                    'domain': 'sports',
                    'cefrLevel': 'A1',
                    'variants': ['en-US', 'en-GB'],
                  },
                  {
                    'id': 'travel-01',
                    'text': 'I like traveling with my family.',
                    'domain': 'travel',
                    'cefrLevel': 'A1',
                    'variants': ['en-US', 'en-GB'],
                  },
                ]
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
    if (path == '/poc/pronunciation/assess') {
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data:
            <String, dynamic>{
                  'engine': 'azure',
                  'engineVersion': 'v1-rest',
                  'referenceText': 'I play football on weekends.',
                  'language': 'en',
                  'variant': 'en-US',
                  'overallScore': 82.0,
                  'pronunciationScore': 82.0,
                  'fluencyScore': 90.0,
                  'completenessScore': 100.0,
                  'wordResults': [
                    {'word': 'football', 'score': 72.0, 'errorType': null},
                    {'word': 'weekends', 'score': 88.0, 'errorType': null},
                  ],
                  'phonemeResults': [
                    {
                      'phoneme': 'f',
                      'score': 95.0,
                      'errorType': null,
                      'word': 'football',
                    },
                  ],
                  'errors': <Object>[],
                  'latencyMs': 700,
                }
                as T,
      );
    }
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: <String, dynamic>{'ok': true} as T,
    );
  }
}

class _FakeRecorder extends RecorderService {
  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<void> start(String path) async {}

  @override
  Future<String?> stop() async => 'pronunciation_poc.wav';
}

void main() {
  setUp(() async {
    await File('pronunciation_poc.wav').writeAsBytes(List.filled(44, 0));
  });

  tearDown(() async {
    final f = File('pronunciation_poc.wav');
    if (await f.exists()) await f.delete();
  });

  Future<void> pumpPoc(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiClientProvider.overrideWithValue(_FakeApiClient()),
          recorderServiceProvider.overrideWithValue(_FakeRecorder()),
        ],
        child: const MaterialApp(
          home: Scaffold(body: PronunciationPocScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('carrega engines (não configuradas) e frases do POC', (
    tester,
  ) async {
    await pumpPoc(tester);

    expect(find.text('Pronunciation POC'), findsOneWidget);
    expect(find.text('azure (não configurada)'), findsWidgets);
    expect(find.textContaining('speechace', skipOffstage: false), findsWidgets);
    expect(find.text('I play football on weekends.'), findsWidgets);
    expect(find.text('I like traveling with my family.'), findsNothing);
  });

  testWidgets('trocar domínio filtra frases (Travel)', (tester) async {
    await pumpPoc(tester);

    await tester.tap(find.text('Travel'));
    await tester.pumpAndSettle();

    expect(find.text('I like traveling with my family.'), findsWidgets);
  });

  testWidgets('grava → avalia → renderiza resultado normalizado', (
    tester,
  ) async {
    await pumpPoc(tester);

    // Gravar (inicia) → Parar (encerra)
    await tester.tap(find.text('Gravar'));
    await tester.pump();
    expect(find.text('Parar'), findsOneWidget);
    await tester.tap(find.text('Parar'));
    await tester.pump();

    // Avaliar
    await tester.tap(find.text('Avaliar'));
    await tester.pumpAndSettle();

    // Resultado normalizado renderizado
    expect(find.text('Resultado — azure'), findsOneWidget);
    expect(find.text('82/100'), findsWidgets);
    expect(find.text('90/100'), findsOneWidget);
    expect(find.text('100/100'), findsOneWidget);
    expect(find.text('football'), findsWidgets);
    expect(find.text('72'), findsWidgets);
    expect(find.textContaining('700ms'), findsOneWidget);

    // rawResponse nunca é exibida (não existe campo na UI).
    expect(find.textContaining('rawResponse'), findsNothing);
  });
}
