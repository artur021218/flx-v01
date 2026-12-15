import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/app/route_guard.dart';

/// Rote Guard — matriz de protección de rutas (A/B/C/D).
RouteGuard _guard({
  bool auth = true,
  bool onboarding = true,
  String? resume,
}) {
  final g = RouteGuard();
  g.initialize(
    authenticated: auth,
    onboardingCompleted: onboarding,
    resumeSessionId: resume,
  );
  return g;
}

void main() {
  test('boot: guard sin decidir fica na splash y deep-link vuelve a splash', () {
    final g = RouteGuard(); // not initialized
    expect(resolveRoute(g, '/'), isNull);
    expect(resolveRoute(g, '/home'), '/');
    expect(resolveRoute(g, '/runtime/1'), '/');
  });

  test('boot resuelto (splash) despacha segun estado', () {
    expect(resolveRoute(_guard(auth: false), '/'), '/login');
    expect(resolveRoute(_guard(onboarding: false), '/'), '/welcome');
    expect(resolveRoute(_guard(resume: 'exec-1'), '/'), '/runtime/exec-1');
    expect(resolveRoute(_guard(), '/'), '/home');
  });

  test('A) no autenticado bloquea rutas internas -> /login', () {
    expect(resolveRoute(_guard(auth: false), '/home'), '/login');
    expect(resolveRoute(_guard(auth: false), '/runtime/1'), '/login');
    expect(resolveRoute(_guard(auth: false), '/settings'), '/login');
    expect(resolveRoute(_guard(auth: false), '/login'), isNull);
    expect(resolveRoute(_guard(auth: false), '/forgot-password'), isNull);
  });

  test('B) onboarding incompleto retoma /welcome (etapa exata por /profile)', () {
    expect(resolveRoute(_guard(onboarding: false), '/home'), '/welcome');
    expect(resolveRoute(_guard(onboarding: false), '/profile'), '/welcome');
    expect(resolveRoute(_guard(onboarding: false), '/welcome'), isNull);
    expect(
      resolveRoute(_guard(onboarding: false), '/onboarding?step=avatar'),
      isNull,
    );
  });

  test('C) onboarding completo sin runtime: acceso liberado', () {
    expect(resolveRoute(_guard(), '/home'), isNull);
    expect(resolveRoute(_guard(), '/profile'), isNull);
    expect(resolveRoute(_guard(), '/settings'), isNull);
  });

  test('D) runtime ACTIVE fuerza /runtime/:id desde rutas de landing', () {
    expect(resolveRoute(_guard(resume: 'exec-1'), '/home'), '/runtime/exec-1');
    expect(resolveRoute(_guard(resume: 'exec-1'), '/settings'),
        '/runtime/exec-1');
  });

  test('D) progresión de sesión activa NO se fuerza de vuelta al runtime', () {
    expect(resolveRoute(_guard(resume: 'exec-1'), '/runtime/exec-1'), isNull);
    expect(resolveRoute(_guard(resume: 'exec-1'), '/assessment/exec-1'),
        isNull);
    expect(resolveRoute(_guard(resume: 'exec-1'), '/summary/exec-1'), isNull);
  });
}