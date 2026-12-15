import 'package:flutter/foundation.dart';

/// Route Guard — fonte única de verdade para as decisões de navegación.
///
/// NÃO faz chamadas de API: consume apenas estado já materializado pelos
/// providers (startup/auth/onboarding). É repassado ao `GoRouter` como
/// `refreshListenable`: quando o estado muda, o navegador reaválida o
/// `redirect` e re-routea o usuário sem chamadas redundantes.
class RouteGuard extends ChangeNotifier {
  bool _initialized = false;
  bool _authenticated = false;
  bool _onboardingCompleted = false;
  String? _resumeSessionId;

  bool get isInitialized => _initialized;
  bool get isAuthenticated => _authenticated;
  bool get isOnboardingCompleted => _onboardingCompleted;
  String? get resumeSessionId => _resumeSessionId;

  /// Marca a decisión resolvida (startup terminado) e deja los campos.
  void initialize({
    required bool authenticated,
    required bool onboardingCompleted,
    String? resumeSessionId,
  }) {
    _initialized = true;
    _authenticated = authenticated;
    _onboardingCompleted = onboardingCompleted;
    _resumeSessionId = resumeSessionId;
    notifyListeners();
  }

  void setAuthenticated(bool value) {
    _authenticated = value;
    notifyListeners();
  }

  void setOnboardingCompleted(bool value) {
    _onboardingCompleted = value;
    notifyListeners();
  }

  /// Invalida a sessão resumível. Usado quando a execução associada a esse
  /// `resumeSessionId` foi concluída (COMPLETED) dentro do MESMO ciclo de vida
  /// do app: garante que `/home` não seja redirecionado de volta ao runtime
  /// finalizado (evita o loop Home → runtime COMPLETED → assessment).
  ///
  /// Não afeta a retomada de uma sessão realmente incompleta/ativa: ela só é
  /// invalidada aqui quando o Runtime sabe, de forma autoritativa (status
  /// COMPLETED vindo do backend), que a execução terminou.
  void clearResumeSession() {
    if (_resumeSessionId != null) {
      _resumeSessionId = null;
      notifyListeners();
    }
  }
}

final routeGuard = RouteGuard();

/// Puertas públicas (no exigen autenticación) en el Route Guard.
final _publicPaths = {
  '/login',
  '/register',
  '/forgot-password',
  '/offline',
  '/session-expired',
  '/access-denied',
  '/server-error',
  '/mic-denied',
  '/speech-unavailable',
};

/// Progreso normal de una sesión activa; su navegación NO se fuerza de vuelta
/// al runtime (evita abortar T1 → T2 → T2A → T3 após que el runtime ya navegu).
bool _isProgressionPath(String path) =>
    path.startsWith('/runtime/') ||
    path.startsWith('/assessment/') ||
    path.startsWith('/summary/') ||
    path.startsWith('/feedback/');

/// Rutas permitidas mientras el onboarding esté incompleto (retomada por pasos).
bool _isOnboardingPath(String path) =>
    path == '/welcome' ||
    path.startsWith('/onboarding') ||
    path == '/learning-profile' ||
    path == '/mic-test' ||
    path == '/ready';

/// Implementação SSP / matriz de protección de rutas. Función pura (fácil de
/// testear): dado el estado de guard y la ruta solicitada, devuelve el destino
/// efectivo o `null` (acceso liberado).
String? resolveRoute(RouteGuard guard, String location) {
  final path = location.split('?').first;

  // Boot loader: aún sin decidir → fica na splash '/'.
  if (!guard.isInitialized) {
    return path == '/' ? null : '/';
  }

  // Splash resuelto: despacho único de boot.
  if (path == '/') {
    if (!guard.isAuthenticated) return '/login';
    if (!guard.isOnboardingCompleted) return '/welcome';
    final r = guard.resumeSessionId;
    if (r != null && r.isNotEmpty) return '/runtime/$r';
    return '/home';
  }

  // A) No autenticado → bloquea rutas internas hacia /login.
  if (!guard.isAuthenticated) {
    if (_publicPaths.contains(path)) return null;
    return '/login';
  }

  // B) Autenticado + onboarding incompleto → /welcome (retoma el paso exacto).
  if (!guard.isOnboardingCompleted) {
    if (_isOnboardingPath(path)) return null;
    return '/welcome';
  }

  // D) Autenticado + onboarding completo + runtime ACTIVE → rehidrata /runtime/:id.
  final resume = guard.resumeSessionId;
  if (resume != null && resume.isNotEmpty) {
    final r = '/runtime/$resume';
    if (_isProgressionPath(path)) return null;
    return r;
  }

  // C) Acceso liberado.
  return null;
}