import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:go_router/go_router.dart';
import 'package:mobile/app/providers.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/auth/domain/login_request.dart';
import 'package:mobile/features/auth/domain/login_response.dart';
import 'package:mobile/features/auth/domain/register_request.dart';
import 'package:mobile/features/auth/domain/registration_rules.dart';
import 'package:mobile/features/auth/domain/user_model.dart';
import 'package:mobile/features/register/presentation/register_page.dart';

/// Modo de falha simulada do repositório fake para comportamento de registro.
enum FailMode {
  none,
  conflictEmail, // 409 Email already registered.
  validation400, // 400 validação.
  validation422, // 422 validação.
  server500, // 500 backend indisponível.
  network, // DioException de conexão (sem response).
}

/// Repositório fake: nenhuma chamada HTTP real; `register` configura falha
/// simulada e `login` lança UnimplementedError para provar que não há
/// auto-login após 409.
class FakeAuthRepository implements AuthRepository {
  const FakeAuthRepository({this.failMode = FailMode.none});

  final FailMode failMode;

  static UserModel _fakeUser() => UserModel(
    id: 'u1',
    email: 'ana@flylang.dev',
    isActive: true,
    isEmailVerified: false,
    createdAt: DateTime(2026, 8, 16),
  );

  @override
  ApiClient get apiClient => throw UnimplementedError();

  @override
  TokenStorage get tokenStorage => throw UnimplementedError();

  DioException _dio(int statusCode, Map<String, dynamic> body) {
    final requestOptions = RequestOptions(path: '/auth/register');
    return DioException.badResponse(
      statusCode: statusCode,
      requestOptions: requestOptions,
      response: Response(
        requestOptions: requestOptions,
        statusCode: statusCode,
        data: body,
      ),
    );
  }

  @override
  Future<UserModel> register(RegisterRequest request) async {
    switch (failMode) {
      case FailMode.none:
        return _fakeUser();
      case FailMode.conflictEmail:
        throw _dio(409, {
          'message': 'Email already registered.',
          'error': 'Conflict',
          'statusCode': 409,
        });
      case FailMode.validation400:
        throw _dio(400, {
          'message': 'Password too weak.',
          'error': 'Bad Request',
          'statusCode': 400,
        });
      case FailMode.validation422:
        throw _dio(422, {
          'message': 'Invalid birthday format.',
          'error': 'Unprocessable Entity',
          'statusCode': 422,
        });
      case FailMode.server500:
        throw _dio(500, {
          'message': 'Internal server error.',
          'error': 'Internal Server Error',
          'statusCode': 500,
        });
      case FailMode.network:
        throw DioException(
          requestOptions: RequestOptions(path: '/auth/register'),
          type: DioExceptionType.connectionError,
          message: 'Connection failed',
        );
    }
  }

  @override
  Future<LoginResponse> login(LoginRequest request) async {
    if (failMode == FailMode.none) {
      return LoginResponse(
        accessToken: 'fake-access',
        refreshToken: 'fake-refresh',
        user: _fakeUser(),
      );
    }
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {}

  @override
  Future<void> refresh() async {}

  @override
  Future<void> forgotPassword(String email) async {}

  @override
  Future<bool> hasSession() async => false;

  @override
  Future<void> clearSession() async {}
}

void main() {
  Future<void> pumpRegisterPage(
    WidgetTester tester, {
    FailMode failMode = FailMode.none,
  }) async {
    final router = GoRouter(
      initialLocation: '/register',
      routes: [
        GoRoute(path: '/register', builder: (_, _) => const RegisterPage()),
        GoRoute(
          path: '/welcome',
          builder: (_, _) => const Scaffold(body: Text('Welcome')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(failMode: failMode),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          // Evita splash InkSparkle (asset 'shaders/ink_sparkle.frag' ausente
          // no test bundle) ao tocar FilledButton — ver auth_journey_test.
          theme: ThemeData(splashFactory: InkRipple.splashFactory),
        ),
      ),
    );
  }

  Future<void> fillCommonFields(WidgetTester tester) async {
    await tester.enterText(find.widgetWithText(TextFormField, 'Nome'), 'Ana');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Sobrenome'),
      'Silva',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'ana@flylang.dev',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Senha'),
      'TestPass123!',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirmar senha'),
      'TestPass123!',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Data de nascimento'),
      '15/01/2000',
    );

    final dropdown = find.byType(DropdownButtonFormField<String>);
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Feminino').last);
    await tester.pumpAndSettle();

    final checkbox = find.byType(Checkbox);
    await tester.ensureVisible(checkbox);
    await tester.tap(checkbox);
    await tester.pump();
  }

  Future<void> submitRegister(WidgetTester tester) async {
    final submit = find.widgetWithText(FilledButton, 'Criar conta');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('cadastro sem birthday/sexo exige campos obrigatórios', (
    tester,
  ) async {
    await pumpRegisterPage(tester);
    // Preenche só os campos comuns, sem birthday/sexo.
    await tester.enterText(find.widgetWithText(TextFormField, 'Nome'), 'Ana');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Sobrenome'),
      'Silva',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'ana@flylang.dev',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Senha'),
      'TestPass123!',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirmar senha'),
      'TestPass123!',
    );

    final checkbox = find.byType(Checkbox);
    await tester.ensureVisible(checkbox);
    await tester.tap(checkbox);
    await tester.pump();

    await submitRegister(tester);
    expect(find.text(regBirthDateRequiredMessage), findsOneWidget);
    expect(find.text(regGenderRequiredMessage), findsOneWidget);
  });

  testWidgets(
    'Registro ok: com dados completos então chama repository e não quebra',
    (tester) async {
      await pumpRegisterPage(tester);
      await fillCommonFields(tester); // preenche birthday + sexo
      await submitRegister(tester);

      // Sucesso: sem snackbar de erro; nenhuma exception técnica.
      expect(find.byType(SnackBar), findsNothing);
    },
  );

  testWidgets(
    'Email já existente: mostra mensagem amigável, não exception técnica, tela continua utilizável',
    (tester) async {
      await pumpRegisterPage(tester, failMode: FailMode.conflictEmail);
      await fillCommonFields(tester);
      await submitRegister(tester);

      expect(
        find.text(
          'Este e-mail já está cadastrado. Entre na sua conta ou use outro e-mail.',
        ),
        findsOneWidget,
      );
      // Nenhum texto técnico de DioException/HTTP na UI.
      expect(find.textContaining('DioException'), findsNothing);
      expect(find.textContaining('bad response'), findsNothing);
      expect(find.textContaining('409'), findsNothing);
      expect(find.textContaining('Email already registered'), findsNothing);

      // Botão de submit ainda habilitado (tela segue utilizável).
      await tester.tap(find.widgetWithText(FilledButton, 'Criar conta'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(SnackBar), findsWidgets);
    },
  );

  testWidgets('HTTP 400 de validação NÃO trata como email duplicado', (
    tester,
  ) async {
    await pumpRegisterPage(tester, failMode: FailMode.validation400);
    await fillCommonFields(tester);
    await submitRegister(tester);

    expect(
      find.text(
        'Este e-mail já está cadastrado. Entre na sua conta ou use outro e-mail.',
      ),
      findsNothing,
    );
    expect(find.text('Password too weak.'), findsOneWidget);
  });

  testWidgets('HTTP 422 de validação: NÃO trata como email duplicado', (
    tester,
  ) async {
    await pumpRegisterPage(tester, failMode: FailMode.validation422);
    await fillCommonFields(tester);
    await submitRegister(tester);

    expect(
      find.text(
        'Este e-mail já está cadastrado. Entre na sua conta ou use outro e-mail.',
      ),
      findsNothing,
    );
    expect(find.text('Invalid birthday format.'), findsOneWidget);
  });

  testWidgets('HTTP 500/backend indisponível: NÃO trata como email duplicado', (
    tester,
  ) async {
    await pumpRegisterPage(tester, failMode: FailMode.server500);
    await fillCommonFields(tester);
    await submitRegister(tester);

    expect(
      find.text(
        'Este e-mail já está cadastrado. Entre na sua conta ou use outro e-mail.',
      ),
      findsNothing,
    );
    expect(find.text('Internal server error.'), findsOneWidget);
  });

  testWidgets(
    'Falha de rede: NÃO trata como email duplicado (message genérica)',
    (tester) async {
      await pumpRegisterPage(tester, failMode: FailMode.network);
      await fillCommonFields(tester);
      await submitRegister(tester);

      expect(
        find.text(
          'Este e-mail já está cadastrado. Entre na sua conta ou use outro e-mail.',
        ),
        findsNothing,
      );
      expect(find.textContaining('Connection failed'), findsOneWidget);
    },
  );
}
