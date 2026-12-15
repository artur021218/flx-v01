/// Auth Journey Validation
///
/// Validates the full authentication state machine without network calls:
///   Register → Login → Store JWT → Auto-Login (rehydration) → Logout
///
/// Run: flutter test test/auth_journey_test.dart
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/app/providers.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/providers/core_providers.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/auth/domain/login_request.dart';
import 'package:mobile/features/auth/domain/login_response.dart';
import 'package:mobile/features/auth/domain/register_request.dart';
import 'package:mobile/features/auth/domain/user_model.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';

import 'package:mobile/features/login/presentation/login_page.dart';
import 'package:mobile/features/register/presentation/register_page.dart';
import 'package:mobile/features/forgot_password/presentation/forgot_password_page.dart';

// ── Fakes ─────────────────────────────────────────────────────────────────────

class _InMemoryTokenStorage extends TokenStorage {
  String? _access;
  String? _refresh;

  @override
  Future<void> saveAccessToken(String t) async => _access = t;
  @override
  Future<void> saveRefreshToken(String t) async => _refresh = t;
  @override
  Future<String?> getAccessToken() async => _access;
  @override
  Future<String?> getRefreshToken() async => _refresh;
  @override
  Future<void> clearTokens() async {
    _access = null;
    _refresh = null;
  }

  @override
  Future<bool> hasTokens() async => _access != null && _access!.isNotEmpty;
}

class _FakeApiClient extends ApiClient {
  _FakeApiClient(super.s);
}

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository(TokenStorage storage)
    : super(apiClient: _FakeApiClient(storage), tokenStorage: storage);

  static final _user = UserModel(
    id: 'u1',
    email: 't@t.com',
    isActive: true,
    isEmailVerified: false,
    createdAt: DateTime(2024),
  );

  @override
  Future<UserModel> register(RegisterRequest r) async => _user;

  @override
  Future<LoginResponse> login(LoginRequest r) async {
    await tokenStorage.saveAccessToken('fake-access');
    await tokenStorage.saveRefreshToken('fake-refresh');
    return LoginResponse(
      accessToken: 'fake-access',
      refreshToken: 'fake-refresh',
      user: _user,
    );
  }

  @override
  Future<void> logout() => tokenStorage.clearTokens();

  @override
  Future<bool> hasSession() => tokenStorage.hasTokens();

  @override
  Future<void> forgotPassword(String email) async {}
}

// ── Helpers ───────────────────────────────────────────────────────────────────

final _storage = _InMemoryTokenStorage();
final _repo = _FakeAuthRepository(_storage);

ProviderContainer _makeContainer() => ProviderContainer(
  overrides: [
    tokenStorageProvider.overrideWithValue(_storage),
    authRepositoryProvider.overrideWithValue(_repo),
  ],
);

Widget _wrap(Widget child) => ProviderScope(
  overrides: [
    tokenStorageProvider.overrideWithValue(_storage),
    authRepositoryProvider.overrideWithValue(_repo),
  ],
  child: MaterialApp(
    // Material 3 padrão usa splash InkSparkle, que carrega o asset
    // 'shaders/ink_sparkle.frag' — ausente no bundle de testes. InkRipple
    // clássico desenha no canvas e evita o crash ("Asset not found") ao
    // tocar em FilledButton dentro de widget tests.
    theme: ThemeData(splashFactory: InkRipple.splashFactory),
    home: child,
  ),
);

// ── Tests ─────────────────────────────────────────────────────────────────────

void main() {
  setUp(() async => _storage.clearTokens());

  group('AuthNotifier – state machine', () {
    test('initial state is initializing', () {
      final c = _makeContainer();
      addTearDown(c.dispose);
      expect(c.read(authProvider).isInitializing, isTrue);
    });

    test('checkSession → unauthenticated when no tokens', () async {
      final c = _makeContainer();
      addTearDown(c.dispose);
      await c.read(authProvider.notifier).checkSession();
      expect(c.read(authProvider).isUnauthenticated, isTrue);
    });

    test('login → authenticated and tokens persisted', () async {
      final c = _makeContainer();
      addTearDown(c.dispose);
      await c
          .read(authProvider.notifier)
          .login(email: 't@t.com', password: 'pass1234');
      expect(c.read(authProvider).isAuthenticated, isTrue);
      expect(await _storage.getAccessToken(), 'fake-access');
    });

    test(
      'checkSession → authenticated when tokens exist (auto-login)',
      () async {
        await _storage.saveAccessToken('tok');
        await _storage.saveRefreshToken('ref');
        final c = _makeContainer();
        addTearDown(c.dispose);
        await c.read(authProvider.notifier).checkSession();
        expect(c.read(authProvider).isAuthenticated, isTrue);
      },
    );

    test('logout → unauthenticated and tokens cleared', () async {
      final c = _makeContainer();
      addTearDown(c.dispose);
      await c
          .read(authProvider.notifier)
          .login(email: 't@t.com', password: 'pass1234');
      await c.read(authProvider.notifier).logout();
      expect(c.read(authProvider).isUnauthenticated, isTrue);
      expect(await _storage.hasTokens(), isFalse);
    });

    test('register → auto-login → authenticated + tokens stored', () async {
      final c = _makeContainer();
      addTearDown(c.dispose);
      await c
          .read(authProvider.notifier)
          .register(
            email: 'new@t.com',
            password: 'pass1234',
            birthday: '2000-01-15',
            gender: 'female',
          );
      expect(c.read(authProvider).isAuthenticated, isTrue);
      expect(await _storage.hasTokens(), isTrue);
    });
  });

  group('Full lifecycle: Register→Login→Persist→Rehydrate→Logout', () {
    test('complete round-trip', () async {
      final c1 = _makeContainer();
      addTearDown(c1.dispose);
      await c1
          .read(authProvider.notifier)
          .register(
            email: 'u@t.com',
            password: 'pass1234',
            birthday: '2000-01-15',
            gender: 'female',
          );
      expect(c1.read(authProvider).isAuthenticated, isTrue);
      expect(await _storage.hasTokens(), isTrue);

      // Simulate app restart: new container, same storage
      final c2 = _makeContainer();
      addTearDown(c2.dispose);
      await c2.read(authProvider.notifier).checkSession();
      expect(
        c2.read(authProvider).isAuthenticated,
        isTrue,
        reason: 'Tokens rehydrated → authenticated',
      );

      await c2.read(authProvider.notifier).logout();
      expect(c2.read(authProvider).isUnauthenticated, isTrue);
      expect(await _storage.hasTokens(), isFalse);

      // Another restart → no session
      final c3 = _makeContainer();
      addTearDown(c3.dispose);
      await c3.read(authProvider.notifier).checkSession();
      expect(c3.read(authProvider).isUnauthenticated, isTrue);
    });
  });

  group('Token storage', () {
    test('hasTokens false when empty', () async {
      expect(await _storage.hasTokens(), isFalse);
    });
    test('hasTokens true after save', () async {
      await _storage.saveAccessToken('tok');
      expect(await _storage.hasTokens(), isTrue);
    });
    test('clearTokens purges both tokens', () async {
      await _storage.saveAccessToken('a');
      await _storage.saveRefreshToken('r');
      await _storage.clearTokens();
      expect(await _storage.hasTokens(), isFalse);
      expect(await _storage.getRefreshToken(), isNull);
    });
  });

  group('LoginPage widget', () {
    testWidgets('renders email, senha and Entrar', (t) async {
      await t.pumpWidget(_wrap(const LoginPage()));
      await t.pump();
      expect(find.widgetWithText(TextFormField, 'Email'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Senha'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
    });
    testWidgets('validation errors on empty submit', (t) async {
      await t.pumpWidget(_wrap(const LoginPage()));
      await t.pump();
      await t.tap(find.widgetWithText(FilledButton, 'Entrar'));
      await t.pump();
      expect(find.text('Informe o email.'), findsOneWidget);
      expect(find.text('Informe a senha.'), findsOneWidget);
    });
    testWidgets('has links to Register and ForgotPassword', (t) async {
      await t.pumpWidget(_wrap(const LoginPage()));
      await t.pump();
      expect(find.widgetWithText(TextButton, 'Criar conta'), findsOneWidget);
      expect(
        find.widgetWithText(TextButton, 'Esqueci minha senha'),
        findsOneWidget,
      );
    });
  });

  group('RegisterPage widget', () {
    testWidgets('renders form fields and Criar conta button', (t) async {
      await t.pumpWidget(_wrap(const RegisterPage()));
      await t.pump();
      // FIX: Expect new name and last name fields.
      expect(find.widgetWithText(TextFormField, 'Nome'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Sobrenome'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Email'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Senha'), findsOneWidget);
      expect(
        find.widgetWithText(TextFormField, 'Confirmar senha'),
        findsOneWidget,
      );
      expect(find.widgetWithText(FilledButton, 'Criar conta'), findsOneWidget);
    });
    testWidgets('password mismatch shows validation error', (t) async {
      await t.pumpWidget(_wrap(const RegisterPage()));
      await t.pump();
      // FIX: Also fill in the new first and last name fields to pass their validation.
      await t.enterText(find.widgetWithText(TextFormField, 'Nome'), 'Test');
      await t.enterText(find.widgetWithText(TextFormField, 'Sobrenome'), 'User');
      await t.enterText(find.widgetWithText(TextFormField, 'Email'), 'a@b.com');
      await t.enterText(
        find.widgetWithText(TextFormField, 'Senha'),
        'password123',
      );
      await t.enterText(
        find.widgetWithText(TextFormField, 'Confirmar senha'),
        'different1',
      );

      // FIX: Tap the checkbox to accept terms and enable submission.
      // Form ganhou campos (data de nascimento/sexo) e saiu da viewport 600px.
      final checkbox = find.byType(Checkbox);
      await t.ensureVisible(checkbox);
      await t.pump();
      await t.tap(checkbox);
      // FIX: Re-render the widget so the button's onPressed is enabled.
      await t.pump();

      // Trigger validation by tapping the submit button.
      final submit = find.widgetWithText(FilledButton, 'Criar conta');
      await t.ensureVisible(submit);
      await t.pump();
      await t.tap(submit);
      // Re-render the widget to show validation errors.
      await t.pump();

      expect(find.text('As senhas não coincidem.'), findsOneWidget);
    });
  });

  group('ForgotPasswordPage widget', () {
    testWidgets('renders email field and Enviar link button', (t) async {
      await t.pumpWidget(_wrap(const ForgotPasswordPage()));
      await t.pump();
      expect(find.widgetWithText(TextFormField, 'Email'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Enviar link'), findsOneWidget);
    });
  });
}
