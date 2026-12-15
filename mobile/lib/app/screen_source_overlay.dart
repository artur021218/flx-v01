import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'router.dart';
import '../core/network/error_interceptor.dart' show routerKey;

/// Camada de identificação de telas, ativa somente em debug.
///
/// Shift + clique esquerdo no ponto invisível do canto superior esquerdo abre
/// arquivo e rota da tela atual. Clique normal permanece sem efeito.
class ScreenSourceOverlay extends StatelessWidget {
  const ScreenSourceOverlay({
    required this.sourceFile,
    required this.route,
    required this.child,
    super.key,
  });

  final String sourceFile;
  final String route;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return child;

    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        Positioned(
          top: 0,
          left: 0,
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (event) {
              if (event.buttons == kPrimaryButton &&
                  HardwareKeyboard.instance.isShiftPressed) {
                _showSourceDialog(context);
              }
            },
            child: const SizedBox(
              width: 20,
              height: 20,
              child: Icon(
                Icons.edit_note,
                size: 20,
                color: Color(0xFF064EFF),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showSourceDialog(BuildContext context) {
    final navigator =
        Navigator.maybeOf(context, rootNavigator: true) ??
        routerKey.currentState;
    final navigatorContext = navigator?.overlay?.context;
    if (navigatorContext == null) return;

    showDialog<void>(
      context: navigatorContext,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Origem da tela'),
        content: SelectableText('Rota: $route\nArquivo: mobile/lib/$sourceFile'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }
}

Widget screenSource({
  required String route,
  required String sourceFile,
  required Widget child,
}) {
  return ScreenSourceOverlay(
    route: route,
    sourceFile: sourceFile,
    child: child,
  );
}

/// Overlay global: cobre qualquer tela exibida pelo GoRouter.
class ScreenSourceRouterOverlay extends StatelessWidget {
  const ScreenSourceRouterOverlay({required this.child, super.key});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<RouteInformation>(
      valueListenable: router.routeInformationProvider,
      builder: (context, information, _) {
        final route = information.uri.path;

        return ScreenSourceOverlay(
          route: route,
          sourceFile: sourceFileForRoute(route),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}

String sourceFileForRoute(String route) {
  if (route == '/') return 'features/splash/presentation/splash_page.dart';
  if (route == '/login') return 'features/login/presentation/login_page.dart';
  if (route == '/register') return 'features/register/presentation/register_page.dart';
  if (route == '/forgot-password') return 'features/forgot_password/presentation/forgot_password_page.dart';
  if (route == '/welcome') return 'features/onboarding/welcome_page.dart';
  if (route == '/onboarding') return 'features/onboarding/onboarding_screen.dart';
  if (route == '/learning-profile') return 'features/learning_profile/learning_profile_screen.dart';
  if (route == '/mic-test') return 'features/speech/screens/mic_test_screen.dart';
  if (route == '/ready') return 'features/onboarding/ready_screen.dart';
  if (route == '/profile') return 'features/profile/screens/profile_screen.dart';
  if (route == '/settings') return 'features/settings/presentation/screens/settings_screen.dart';
  if (route == '/home' || route == '/ux-020-030-jornada-2-tela-1') {
    return 'features/home/presentation/ux_020_030_jornada_2_tela_1.dart';
  }
  if (route == '/ux-020-030-jornada-2-tela-2') return 'features/home/presentation/ux_020_030_jornada_2_tela_2.dart';
  if (route == '/ux-020-030-jornada-2-tela-3' || route.startsWith('/feedback/')) return 'features/home/presentation/ux_020_030_jornada_2_tela_3.dart';
  if (route.startsWith('/ux-020-040-jornada-2-tela-1')) return 'features/home/presentation/ux_020_030_jornada_2_tela_1.dart';
  if (route.startsWith('/ux-020-040-jornada-2-tela-2')) return 'features/home/presentation/ux_020_040_jornada_2_tela_2.dart';
  if (route.startsWith('/ux-020-040-jornada-2-tela-3')) return 'features/home/presentation/ux_020_040_jornada_2_tela_3.dart';
  if (route.startsWith('/ux-020-040-jornada-2-tela-4') || route.startsWith('/start/')) return 'features/home/presentation/ux_020_040_jornada_2_tela_4.dart';
  if (route.startsWith('/ux-020-050-jornada-2-tela-1')) return 'features/home/presentation/ux_020_050_jornada_2_tela_1.dart';
  if (route.startsWith('/ux-020-050-jornada-2-tela-2')) return 'features/home/presentation/ux_020_050_jornada_2_tela_2.dart';
  if (route.startsWith('/ux-020-050-jornada-2-tela-3')) return 'features/home/presentation/ux_020_050_jornada_2_tela_3.dart';
  if (route.startsWith('/ux-020-050-jornada-2-tela-4')) return 'features/home/presentation/ux_020_050_jornada_2_tela_4.dart';
  if (route.startsWith('/ux-020-050-jornada-2-tela-5')) return 'features/home/presentation/ux_020_050_jornada_2_tela_5.dart';
  if (route.startsWith('/ux-020-060-jornada-2-tela-1')) return 'features/home/presentation/ux_020_060_jornada_2_tela_1.dart';
  if (route.startsWith('/ux-020-060-jornada-2-tela-2')) return 'features/home/presentation/ux_020_060_jornada_2_tela_2.dart';
  if (route.startsWith('/ux-020-060-jornada-2-tela-3')) return 'features/home/presentation/ux_020_060_jornada_2_tela_3.dart';
  if (route.startsWith('/ux-020-060-jornada-2-tela-4')) return 'features/home/presentation/ux_020_060_jornada_2_tela_4.dart';
  if (route.startsWith('/ux-020-060-jornada-2-tela-5')) return 'features/home/presentation/ux_020_060_jornada_2_tela_5.dart';
  if (route.startsWith('/ux-020-060-jornada-2-tela-6')) return 'features/home/presentation/ux_020_060_jornada_2_tela_6.dart';
  if (route.startsWith('/ux-020-070-tela-1')) return 'features/home/presentation/ux_020_070_tela_1.dart';
  if (route.startsWith('/ux-020-070-tela-2')) return 'features/home/presentation/ux_020_070_tela_2.dart';
  if (route.startsWith('/ux-020-070-tela-3')) return 'features/home/presentation/ux_020_070_tela_3.dart';
  if (route.startsWith('/ux-020-070-tela-4')) return 'features/home/presentation/ux_020_070_tela_4.dart';
  if (route.startsWith('/ux-020-070-tela-5')) return 'features/home/presentation/ux_020_070_tela_5.dart';
  if (route.startsWith('/ux-020-080-tela-1')) return 'features/home/presentation/ux_020_080_tela_1.dart';
  if (route.startsWith('/ux-020-080-tela-2')) return 'features/home/presentation/ux_020_080_tela_2.dart';
  if (route.startsWith('/ux-020-080-tela-3')) return 'features/home/presentation/ux_020_080_tela_3.dart';
  if (route.startsWith('/ux-020-080-tela-4')) return 'features/home/presentation/ux_020_080_tela_4.dart';
  if (route.startsWith('/ux-020-080-tela-5')) return 'features/home/presentation/ux_020_080_tela_5.dart';
  if (route.startsWith('/ux-020-090/1')) return 'features/home/presentation/ux_020_090_screen_1.dart';
  if (route.startsWith('/ux-020-090/2')) return 'features/home/presentation/ux_020_090_screen_2.dart';
  if (route.startsWith('/ux-020-090/3')) return 'features/home/presentation/ux_020_090_screen_3.dart';
  if (route.startsWith('/ux-020-090/4')) return 'features/home/presentation/ux_020_090_screen_4.dart';
  if (route.startsWith('/ux-020-090/5')) return 'features/home/presentation/ux_020_090_screen_5.dart';
  if (route == '/activities') return 'features/activity_selection/screens/activity_selection_screen.dart';
  if (route.startsWith('/runtime/')) return 'features/runtime/screens/lesson_runtime_screen.dart';
  if (route.startsWith('/assessment/')) return 'features/assessment/screens/assessment_screen.dart';
  if (route.startsWith('/summary/')) return 'features/summary/screens/learning_summary_screen.dart';
  if (route == '/recommendation') return 'features/recommendation/screens/next_recommendation_screen.dart';
  if (route == '/progress') return 'features/progress/screens/progress_screen.dart';
  if (route == '/competencies') return 'features/competencies/screens/competencies_screen.dart';
  if (route == '/goals') return 'features/goals/screens/goals_screen.dart';
  if (route == '/achievements') return 'features/achievements/screens/achievements_screen.dart';
  if (route == '/offline') return 'features/error_pages/screens/offline_screen.dart';
  if (route == '/server-error' || route == '/session-expired' || route == '/access-denied') {
    return 'features/error_pages/screens/permission_screens.dart';
  }
  if (route == '/mic-denied' || route == '/speech-unavailable') {
    return 'features/error_pages/screens/permission_screens.dart';
  }
  if (route == '/tutorial-runtime' || route == '/tutorial-conversation') {
    return 'features/error_pages/screens/tutorial_screens.dart';
  }
  if (route.startsWith('/empty-')) return 'features/error_pages/screens/empty_screens.dart';
  if (route == '/subscription' || route == '/checkout' || route == '/trial-expired' || route == '/upgrade-premium' || route == '/account-blocked' || route == '/account-disabled') {
    return 'features/error_pages/screens/subscription_screens.dart';
  }
  if (route == '/certificate' || route == '/share-result' || route == '/help' || route == '/faq' || route == '/about' || route == '/debug') {
    return 'features/error_pages/screens/misc_screens.dart';
  }
  if (route == '/speech-test') return 'features/speech/screens/speech_test_screen.dart';
  return 'rota não mapeada';
}