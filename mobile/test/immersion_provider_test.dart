import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/immersion/providers/immersion_provider.dart';
import 'package:mobile/features/speech/services/player_service.dart';

/// Immersion V1.1 — voz real (provider).
///
/// Valida no ponto da arquitetura (notifier):
///  1. load(...) carrega a experiência do backend e expõe narração/prompts/dica;
///  2. startConversation() cria a sessão da conversa no endpoint existente;
///  3. submitAttemptAndFinish() envia o attempt e o finish das sessões na ordem
///     certa e expõe a transcrição (2ª produção);
///  4. falha de rede → estado de erro (sem dados fabricados).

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

class _FakePlayer extends PlayerService {
  final List<String> played = [];
  final List<Uint8List> playedBytes = [];

  @override
  Future<void> play(String source) async {
    played.add(source);
  }

  @override
  Future<void> playBytes(Uint8List bytes) async {
    playedBytes.add(bytes);
  }

  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
}

/// Adapter fake do Dio: serve o MP3 da narração em bytes (mesmo caminho que
/// o backend fará via StreamableFile), respeitando a opção de falha.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter({this.audioFail = false});
  final bool audioFail;
  final List<String> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    requests.add(path);

    if (audioFail) {
      throw DioException(
        requestOptions: options,
        response: Response<dynamic>(
          requestOptions: options,
          statusCode: 500,
        ),
        type: DioExceptionType.badResponse,
      );
    }

    if (path.endsWith('/audio')) {
      const mp3 = [0x49, 0x44, 0x33, 0x03, 0x00, 0x01, 0x02, 0x03];
      return ResponseBody.fromBytes(mp3, 200, headers: {
        Headers.contentTypeHeader: ['audio/mpeg'],
      });
    }

    return ResponseBody.fromString('{}', 200, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

class _FakeApiClient extends ApiClient {
  _FakeApiClient({this.fail = false, this.audioFail = false})
      : super(_TokenStorage()) {
    dio.httpClientAdapter = _FakeAdapter(audioFail: audioFail);
  }

  final bool fail;
  final bool audioFail;
  final List<String> requests = <String>[];

  List<String> get audioRequests =>
      (dio.httpClientAdapter as _FakeAdapter).requests;

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    if (fail) {
      throw DioException(
        requestOptions: RequestOptions(path: path),
        response: Response(
          requestOptions: RequestOptions(path: path),
          statusCode: 500,
        ),
      );
    }
    requests.add(path);

    if (path == '/immersion/sess-1') {
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data: <String, dynamic>{
          'sessionId': 'sess-1',
          'activityId': 'act-1',
          'topicId': 'topic-1',
          'theme': 'greetings',
          'level': 'A1',
          'narration': 'Hello! My name is Tom.',
          'narrationAudioUrl': 'https://cdn.example.com/a.mp3',
          'prompts': [
            'Where are you from?',
            'Do you like meeting new people?',
            'What do you enjoy most about meeting people?',
          ],
          'tip': 'Ótimo! Use frases curtas.',
        } as T,
      );
    }

    // V1.2 — encadeamento conversacional: devolve a próxima pergunta.
    if (path.endsWith('/turn')) {
      final body = data as Map<String, dynamic>? ?? const <String, dynamic>{};
      final text = (body['text'] as String? ?? '').trim();
      final prompt = text.contains('wife')
          ? 'You walk with your wife. What do you talk about?'
          : text.contains('gym')
              ? 'You go to the gym after work. What do you do there?'
              : 'Follow-up sobre a sua resposta.';
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data: <String, dynamic>{'prompt': prompt} as T,
      );
    }

    if (path == '/activity-session') {
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data: <String, dynamic>{'sessionId': 'conversa-1'} as T,
      );
    }

    if (path == '/runtime/conversa-1/attempt') {
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data: <String, dynamic>{'status': 'IN_PROGRESS'} as T,
      );
    }

    if (path == '/runtime/conversa-1/finish') {
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data: <String, dynamic>{
          'sessionId': 'conversa-1',
          'status': 'COMPLETED',
        } as T,
      );
    }

    throw UnimplementedError('Unexpected POST $path');
  }
}
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('load carrega a experiência e expõe narração, prompts, voz e dica', () async {
    final api = _FakeApiClient();
    final notifier = ImmersionNotifier(api, _FakePlayer());

    await notifier.load('sess-1');
    final state = notifier.state;

    expect(state.phase, ImmersionPhase.ready);
    expect(state.activityId, 'act-1');
    expect(state.topicId, 'topic-1');
    expect(state.theme, 'greetings');
    expect(state.level, 'A1');
    expect(state.narration, contains('Tom'));
    expect(state.prompts, hasLength(3));
    // V1.2 — primeira pergunta = ponte (retoma a produção do aluno).
    expect(state.currentPrompt, state.prompts.first);
    expect(state.conversationTurns, isEmpty);
    expect(state.turnCount, 0);
    expect(state.conversationFinished, isFalse);
    expect(state.narrationAudioUrl, 'https://cdn.example.com/a.mp3');
    expect(state.tip, isNotEmpty);
    // Immersion V1.1 — voz real: baixa o MP3 autenticado.
    expect(api.audioRequests, contains('/immersion/sess-1/audio'));
    expect(state.audioAvailable, isTrue);
    expect(state.audioBytes, isNotNull);
    expect(state.audioLoading, isFalse);
  });

  test('playNarration reproduz a voz (bytes) quando o áudio está disponível', () async {
    final player = _FakePlayer();
    final notifier = ImmersionNotifier(_FakeApiClient(), player);

    await notifier.load('sess-1');
    await notifier.playNarration();

    expect(player.playedBytes, hasLength(1));
    expect(player.playedBytes.first.length, greaterThan(0));
  });

  test('áudio indisponível → fallback textual preservado e tela segue para a conversa', () async {
    final api = _FakeApiClient(audioFail: true);
    final player = _FakePlayer();
    final notifier = ImmersionNotifier(api, player);

    await notifier.load('sess-1');
    expect(notifier.state.phase, ImmersionPhase.ready);
    expect(notifier.state.audioAvailable, isFalse);
    expect(notifier.state.audioBytes, isNull);
    // Narração em texto e conversa continuam disponíveis (não trava a tela).
    expect(notifier.state.narration, contains('Tom'));

    await notifier.startConversation();
    expect(notifier.state.conversationSessionId, 'conversa-1');

    await notifier.playNarration();
    expect(player.playedBytes, isEmpty);
  });

  test('startConversation cria a sessão da conversa no endpoint existente', () async {
    final api = _FakeApiClient();
    final notifier = ImmersionNotifier(api, _FakePlayer());

    await notifier.load('sess-1');
    await notifier.startConversation();

    expect(api.requests, contains('/activity-session'));
    expect(notifier.state.conversationSessionId, 'conversa-1');
    expect(notifier.state.phase, ImmersionPhase.conversation);
  });

  test('encadeamento: cada resposta gera a próxima pergunta e consolida a conversa', () async {
    final api = _FakeApiClient();
    final notifier = ImmersionNotifier(api, _FakePlayer());

    await notifier.load('sess-1');
    await notifier.startConversation();

    // Turno 1 (ponte) — não finaliza.
    await notifier.submitTurn('I am from Brazil.', durationMs: 1000);
    expect(notifier.state.turnCount, 1);
    expect(notifier.state.conversationFinished, isFalse);
    expect(notifier.state.conversationTurns, hasLength(1));
    expect(notifier.state.currentPrompt, contains('Follow-up'));

    // Turno 2 (encadeado) — não finaliza.
    await notifier.submitTurn('I like meeting new people.', durationMs: 1200);
    expect(notifier.state.turnCount, 2);
    expect(notifier.state.conversationFinished, isFalse);
    expect(notifier.state.conversationTurns, hasLength(2));

    // Turno 3 (limite) — finaliza a conversa.
    await notifier.submitTurn('I usually start with a hello.', durationMs: 800);
    expect(notifier.state.turnCount, 3);
    expect(notifier.state.conversationFinished, isTrue);
    expect(notifier.state.conversationTurns, hasLength(3));

    // Cada resposta foi para o endpoint de encadeamento (/turn).
    final turnHits = api.requests.where((p) => p.endsWith('/turn')).length;
    expect(turnHits, 3);

    // Consolida a conversa numa única produção → attempt + finish → Assessment #2.
    final ok = await notifier.finishConversation();
    expect(ok, isTrue);
    expect(api.requests, contains('/runtime/conversa-1/attempt'));
    expect(api.requests, contains('/runtime/conversa-1/finish'));
    expect(
      api.requests.indexOf('/runtime/conversa-1/attempt'),
      lessThan(api.requests.indexOf('/runtime/conversa-1/finish')),
    );
    // Transcript consolidado contém todas as falas do aluno.
    expect(notifier.state.transcript, contains('Brazil'));
    expect(notifier.state.transcript, contains('meeting new people'));
    expect(notifier.state.phase, ImmersionPhase.ready);
  });

  test('transcript curto/ruído ("You") não cria turno nem bolha vazia', () async {
    final api = _FakeApiClient();
    final notifier = ImmersionNotifier(api, _FakePlayer());

    await notifier.load('sess-1');
    await notifier.startConversation();

    // STT devolveu "You" (ruído/parcial).
    await notifier.submitTurn('You', durationMs: 500);
    expect(notifier.state.turnCount, 0);
    expect(notifier.state.conversationTurns, isEmpty);
    expect(notifier.state.conversationFinished, isFalse);
    // Prompt atual continua o mesmo (não avançou).
    expect(notifier.state.currentPrompt, 'Where are you from?');

    // Outro ruído "yes" também não avança.
    await notifier.submitTurn('yes', durationMs: 400);
    expect(notifier.state.turnCount, 0);
    expect(notifier.state.conversationTurns, isEmpty);

    // Fala real avança e grava a transcrição correta na bolha.
    await notifier.submitTurn('I walk every morning with my wife.', durationMs: 900);
    expect(notifier.state.turnCount, 1);
    expect(notifier.state.conversationTurns, hasLength(1));
    expect(notifier.state.conversationTurns.first['student'],
        'I walk every morning with my wife.');
  });

  test('falha de rede → estado de erro, sem dados fabricados', () async {
    final notifier = ImmersionNotifier(_FakeApiClient(fail: true), _FakePlayer());

    await notifier.load('sess-1');

    expect(notifier.state.phase, ImmersionPhase.error);
    expect(notifier.state.error, isNotNull);
    expect(notifier.state.narration, isNull);
  });
}