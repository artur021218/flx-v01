import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../core/network/error_interceptor.dart' show routerKey;
import 'route_guard.dart' show routeGuard, resolveRoute;
import '../features/home/presentation/ux_020_030_jornada_2_tela_1.dart';
import '../features/home/presentation/ux_020_030_jornada_2_tela_2.dart';
import '../features/home/presentation/ux_020_030_jornada_2_tela_3.dart';
import '../features/home/presentation/ux_020_030_t2a.dart';
import '../features/home/presentation/ux_020_040_t1.dart';
import '../features/home/presentation/ux_020_040_t2.dart';
import '../features/home/presentation/ux_020_040_t3.dart';
import '../features/home/presentation/ux_020_040_t4.dart';
import '../features/home/presentation/ux_020_050_t1.dart';
import '../features/home/presentation/ux_020_050_t2.dart';
import '../features/home/presentation/ux_020_050_t3.dart';
import '../features/home/presentation/ux_020_050_t4.dart';
import '../features/home/presentation/ux_020_050_t5.dart';
import '../features/home/presentation/ux_020_060_t1.dart';
import '../features/home/presentation/ux_020_060_t2.dart';
import '../features/home/presentation/ux_020_060_t3.dart';
import '../features/home/presentation/ux_020_060_t4.dart';
import '../features/home/presentation/ux_020_060_t5.dart';
import '../features/home/presentation/ux_020_060_t6.dart';
import '../features/home/presentation/ux_020_070_t1.dart';
import '../features/home/presentation/ux_020_070_t2.dart';
import '../features/home/presentation/ux_020_070_t3.dart';
import '../features/home/presentation/ux_020_070_t4.dart';
import '../features/home/presentation/ux_020_070_t5.dart';
import '../features/home/presentation/ux_020_080_t1.dart';
import '../features/home/presentation/ux_020_080_t2.dart';
import '../features/home/presentation/ux_020_080_t3.dart';
import '../features/home/presentation/ux_020_080_t4.dart';
import '../features/home/presentation/ux_020_080_t5.dart';
import '../features/home/presentation/ux_020_090_t1.dart';
import '../features/home/presentation/ux_020_090_t2.dart';
import '../features/home/presentation/ux_020_090_t3.dart';
import '../features/home/presentation/ux_020_090_t4.dart';
import '../features/home/presentation/ux_020_090_t5.dart';
import '../features/login/presentation/login_page.dart';
import '../features/register/presentation/register_page.dart';
import '../features/forgot_password/presentation/forgot_password_page.dart';
import '../features/splash/presentation/splash_page.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/onboarding/ready_screen.dart';
import '../features/onboarding/welcome_page.dart';
import '../features/learning_profile/learning_profile_screen.dart';
import '../features/speech/screens/mic_test_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/activity_selection/screens/activity_selection_screen.dart';
import '../features/runtime/screens/lesson_runtime_screen.dart';
import '../features/assessment/screens/assessment_screen.dart';
import '../features/summary/screens/learning_summary_screen.dart';
import '../features/recommendation/screens/next_recommendation_screen.dart';
import '../features/immersion/screens/immersion_screen.dart';
import '../features/pronunciation_poc/pronunciation_poc_screen.dart';
import '../features/learning/presentation/ux_020_100_t1_screen.dart';
import '../features/learning/presentation/ux_020_110_t1_screen.dart';
import '../features/learning/presentation/ux_020_120_t2_screen.dart';
import '../features/learning/presentation/ux_020_130_t2_screen.dart';
import '../features/learning/presentation/ux_020_140_t1_screen.dart';
import '../features/learning/presentation/ux_020_150_t2_screen.dart';
import '../features/learning/presentation/ux_020_150_t3_screen.dart';
import '../features/learning/presentation/ux_020_160_t1_screen.dart';
import '../features/learning/presentation/ux_020_170_t1_screen.dart';
import '../features/learning/presentation/ux_020_180_t1_screen.dart';
import '../features/progress/screens/progress_screen.dart';
import '../features/competencies/screens/competencies_screen.dart';
import '../features/goals/screens/goals_screen.dart';
import '../features/achievements/screens/achievements_screen.dart';
import '../features/error_pages/screens/offline_screen.dart';
import '../features/error_pages/screens/permission_screens.dart';
import '../features/error_pages/screens/tutorial_screens.dart';
import '../features/error_pages/screens/empty_screens.dart';
import '../features/error_pages/screens/subscription_screens.dart';
import '../features/error_pages/screens/misc_screens.dart';

// Telas de apoio (app_support / UX-A) — conversão de mockups, rotas isoladas,
// independentes do Gold Path. Ações internas são neutras nesta fase.
import '../features/app_support/presentation/ux_a030.dart';
import '../features/app_support/presentation/ux_a040.dart';
import '../features/app_support/presentation/ux_a050.dart';
import '../features/app_support/presentation/ux_a060.dart';
import '../features/app_support/presentation/ux_a070.dart';
import '../features/app_support/presentation/ux_a080.dart';
import '../features/app_support/presentation/ux_a220.dart';
import '../features/app_support/presentation/ux_a280.dart';

import '../features/speech/screens/speech_test_screen.dart';

final router = GoRouter(
  initialLocation: '/',
  // Route Guard: decisões de navegación residentes no roteador. `resolveRoute`
  // implementa la matriz (no autenticado → /login; onboarding INCOMPLETO →
  // /welcome; complete + runtime ACTIVE → /runtime/:id; caso contrario acceso
  // liberado). `refreshListenable` hace que el navegador re-aválue el redirect
  // a cada mudança relevante (startup/auth/onboarding) — sin llamadas de API.
  refreshListenable: routeGuard,
  redirect: (_, state) => resolveRoute(routeGuard, state.uri.path),
  // Wires the navigator key the ErrorInterceptor uses to redirect to /offline,
  // /session-expired, etc. Without this, routerKey.currentContext stays null
  // and the automatic error-page navigation never fires.
  navigatorKey: routerKey,
  routes: [
    GoRoute(path: '/', builder: (_, _) => const SplashPage()),

    GoRoute(path: '/login', builder: (_, _) => const LoginPage()),

    GoRoute(path: '/register', builder: (_, _) => const RegisterPage()),

    GoRoute(
      path: '/forgot-password',
      builder: (_, _) => const ForgotPasswordPage(),
    ),

    GoRoute(path: '/welcome', builder: (_, _) => const WelcomePage()),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) {
        final step = state.uri.queryParameters['step'];
        // Key por valor: garante que mudanças de ?step= recriem o State e
        // reposicionem o PageView no passo correto (retomada / alterar).
        return OnboardingScreen(
          key: ValueKey(step ?? 'start'),
          initialStep: step,
        );
      },
    ),

    GoRoute(
      path: '/learning-profile',
      builder: (_, _) => const LearningProfileScreen(),
    ),

    GoRoute(path: '/mic-test', builder: (_, _) => const MicTestScreen()),
    GoRoute(path: '/ready', builder: (_, _) => const ReadyScreen()),

    GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
    GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),

    GoRoute(path: '/home', builder: (_, _) => const Ux020030Jornada2Tela1()),

    GoRoute(
      path: '/ux-020-030-jornada-2-tela-1',
      builder: (_, _) => const HomeScreen(),
    ),
    GoRoute(
      path: '/ux-020-030-jornada-2-tela-2',
      builder: (_, _) => const Ux020030Jornada2Tela2(),
    ),
    GoRoute(
      path: '/ux-020-030-jornada-2-tela-3',
      builder: (_, _) => const Ux020030Jornada2Tela3(),
    ),
    GoRoute(path: '/ux-020-030-t2a', builder: (_, _) => const AudioSetupStep()),
    GoRoute(
      path: '/ux-020-040-jornada-2-tela-1',
      builder: (_, _) => const HomeScreen(),
    ),
    GoRoute(
      path: '/ux-020-040-jornada-2-tela-2',
      builder: (_, _) => const Ux020040Jornada2Tela2(),
    ),
    GoRoute(
      path: '/ux-020-040-jornada-2-tela-3',
      builder: (_, _) => const Ux020040Jornada2Tela3(),
    ),
    GoRoute(
      path: '/ux-020-040-jornada-2-tela-4',
      builder: (_, _) => const Ux020040Jornada2Tela4(),
    ),

    // 110 Prepare & Start — destino da nova sessão criada via
    // POST /activity-session a partir da Recommendation 160.
    GoRoute(
      path: '/start/:sessionId',
      builder: (context, state) => const Ux020040Jornada2Tela4(),
    ),
    GoRoute(
      path: '/ux-020-050-jornada-2-tela-1',
      builder: (_, _) => const Ux020050Jornada2Tela1(),
    ),
    GoRoute(
      path: '/ux-020-050-jornada-2-tela-2',
      builder: (_, _) => const Ux020050Jornada2Tela2(),
    ),
    GoRoute(
      path: '/ux-020-050-jornada-2-tela-3',
      builder: (_, _) => const Ux020050Jornada2Tela3(),
    ),
    GoRoute(
      path: '/ux-020-050-jornada-2-tela-4',
      builder: (_, _) => const Ux020050Jornada2Tela4(),
    ),
    GoRoute(
      path: '/ux-020-050-jornada-2-tela-5',
      builder: (_, _) => const Ux020050Jornada2Tela5(),
    ),
    GoRoute(
      path: '/ux-020-060-jornada-2-tela-1',
      builder: (_, _) => const Ux020060Jornada2Tela1(),
    ),
    GoRoute(
      path: '/ux-020-060-jornada-2-tela-2',
      builder: (_, _) => const Ux020060Jornada2Tela2(),
    ),
    GoRoute(
      path: '/ux-020-060-jornada-2-tela-3',
      builder: (_, _) => const Ux020060Jornada2Tela3(),
    ),
    GoRoute(
      path: '/ux-020-060-jornada-2-tela-4',
      builder: (_, _) => const Ux020060Jornada2Tela4(),
    ),
    GoRoute(
      path: '/ux-020-060-jornada-2-tela-5',
      builder: (_, _) => const Ux020060Jornada2Tela5(),
    ),
    GoRoute(
      path: '/ux-020-060-jornada-2-tela-6',
      builder: (_, _) => const Ux020060Jornada2Tela6(),
    ),
    GoRoute(
      path: '/ux-020-070-tela-1',
      builder: (_, _) => const Ux020070Tela1(),
    ),
    GoRoute(
      path: '/ux-020-070-tela-2',
      builder: (_, _) => const Ux020070Tela2(),
    ),
    GoRoute(
      path: '/ux-020-070-tela-3',
      builder: (_, _) => const Ux020070Tela3(),
    ),
    GoRoute(
      path: '/ux-020-070-tela-4',
      builder: (_, _) => const Ux020070Tela4(),
    ),
    GoRoute(
      path: '/ux-020-070-tela-5',
      builder: (_, _) => const Ux020070Tela5(),
    ),
    GoRoute(
      path: '/ux-020-080-tela-1',
      builder: (_, _) => const Ux020080Tela1(),
    ),
    GoRoute(
      path: '/ux-020-080-tela-2',
      builder: (_, _) => const Ux020080Tela2(),
    ),
    GoRoute(
      path: '/ux-020-080-tela-3',
      builder: (_, _) => const Ux020080Tela3(),
    ),
    GoRoute(
      path: '/ux-020-080-tela-4',
      builder: (_, _) => const Ux020080Tela4(),
    ),
    GoRoute(
      path: '/ux-020-080-tela-5',
      builder: (_, _) => const Ux020080Tela5(),
    ),
    GoRoute(path: '/ux-020-090/1', builder: (_, _) => const UX020090Screen1()),
    GoRoute(path: '/ux-020-090/2', builder: (_, _) => const UX020090Screen2()),
    GoRoute(path: '/ux-020-090/3', builder: (_, _) => const UX020090Screen3()),
    GoRoute(path: '/ux-020-090/4', builder: (_, _) => const UX020090Screen4()),
    GoRoute(path: '/ux-020-090/5', builder: (_, _) => const UX020090Screen5()),

    GoRoute(
      path: '/activities',
      builder: (_, _) => const ActivitySelectionScreen(),
    ),

    GoRoute(
      path: '/runtime/:sessionId',
      builder: (context, state) {
        return LessonRuntimeScreen(
          sessionId: state.pathParameters['sessionId']!,
        );
      },
    ),

    GoRoute(
      path: '/assessment/:sessionId',
      builder: (context, state) =>
          AssessmentScreen(sessionId: state.pathParameters['sessionId']!),
    ),

    // Immersion V1 — primeiro fluxo funcional. Entrada: sessão do Assessment #1
    // (tentativa 1). Saída: conversa natural → Assessment #2 → Summary.
    GoRoute(
      path: '/immersion/:sessionId',
      builder: (context, state) =>
          ImmersionScreen(sourceSessionId: state.pathParameters['sessionId']!),
    ),

    GoRoute(
      path: '/summary/:sessionId',
      builder: (context, state) =>
          LearningSummaryScreen(sessionId: state.pathParameters['sessionId']!),
    ),

    // 150 Feedback — Mock da Jornada 2 (tela aprovada/congelada). Rota com o
    // sessionId canônico para preservar contexto; o conteúdo visual pertence
    // ao mock aprovado em UX-020-030.
    GoRoute(
      path: '/feedback/:sessionId',
      builder: (context, state) =>
          Ux020030Jornada2Tela3(sessionId: state.pathParameters['sessionId']),
    ),

    GoRoute(
      path: '/recommendation',
      builder: (_, _) => const NextRecommendationScreen(),
    ),

    GoRoute(path: '/progress', builder: (_, _) => const ProgressScreen()),
    // UX-020-100 — Conclusão de Jornada (telas de celebração pós-jornada).
    GoRoute(
      path: '/journey-complete',
      builder: (_, _) => const Ux020100T1Screen(),
    ),
    // UX-020-110 — Continue evoluindo (progressão).
    GoRoute(
      path: '/journey-continue',
      builder: (_, _) => const Ux020110T1Screen(),
    ),
    // UX-020-170 — Conquistas bloqueadas.
    GoRoute(
      path: '/journey-locked',
      builder: (_, _) => const Ux020170T1Screen(),
    ),
    // UX-020-120 — Novas conquistas (conquistas recém-desbloqueadas).
    GoRoute(
      path: '/journey-rewards',
      builder: (_, _) => const Ux020120T2Screen(),
    ),
    // UX-020-130 — Um grande passo (resumo geral de desempenho).
    GoRoute(
      path: '/journey-summary',
      builder: (_, _) => const Ux020130T2Screen(),
    ),
    // UX-020-140 — Próxima etapa (celebração de transição).
    GoRoute(path: '/journey-next', builder: (_, _) => const Ux020140T1Screen()),
    // UX-020-150 — Próximos desafios (Seu desempenho).
    GoRoute(
      path: '/journey-performance',
      builder: (_, _) => const Ux020150T2Screen(),
    ),
    // UX-020-150 — Próximos desafios (escolha de jornada).
    GoRoute(
      path: '/journey-choose',
      builder: (_, _) => const Ux020150T3Screen(),
    ),
    // UX-020-160 — Escolha • Pratique • Conquiste (catálogo de atividades).
    GoRoute(
      path: '/journey-activities',
      builder: (_, _) => const Ux020160T1Screen(),
    ),
    // UX-020-170 — Conquistas bloqueadas (próximos desafios).
    GoRoute(
      path: '/journey-locked',
      builder: (_, _) => const Ux020170T1Screen(),
    ),
    // UX-020-180 — Conquista Finalizada (celebração da conquista).
    GoRoute(
      path: '/journey-achieved',
      builder: (_, _) => const Ux020180T1Screen(),
    ),
    GoRoute(
      path: '/competencies',
      builder: (_, _) => const CompetenciesScreen(),
    ),
    GoRoute(path: '/goals', builder: (_, _) => const GoalsScreen()),
    GoRoute(
      path: '/achievements',
      builder: (_, _) => const AchievementsScreen(),
    ),

    // Error pages
    GoRoute(path: '/offline', builder: (_, _) => const OfflineScreen()),
    GoRoute(
      path: '/server-error',
      builder: (_, _) => const ServerErrorScreen(),
    ),
    GoRoute(
      path: '/session-expired',
      builder: (_, _) => const SessionExpiredScreen(),
    ),
    GoRoute(
      path: '/access-denied',
      builder: (_, _) => const NotFoundScreen(route: '403'),
    ),

    // Permission & speech pages
    GoRoute(
      path: '/mic-denied',
      builder: (_, _) => const MicrophoneDeniedScreen(),
    ),
    GoRoute(
      path: '/speech-unavailable',
      builder: (_, _) => const SpeechUnavailableScreen(),
    ),

    // Tutorials
    GoRoute(
      path: '/tutorial-runtime',
      builder: (_, _) => const RuntimeTutorialScreen(),
    ),
    GoRoute(
      path: '/tutorial-conversation',
      builder: (_, _) => const ConversationTutorialScreen(),
    ),

    // Empty states
    GoRoute(
      path: '/first-lesson',
      builder: (_, _) => const FirstLessonScreen(),
    ),
    GoRoute(
      path: '/empty-history',
      builder: (_, _) => const EmptyHistoryScreen(),
    ),
    GoRoute(
      path: '/empty-achievements',
      builder: (_, _) => const EmptyAchievementsScreen(),
    ),
    GoRoute(
      path: '/empty-notifications',
      builder: (_, _) => const EmptyNotificationsScreen(),
    ),

    // Subscription & account
    GoRoute(
      path: '/subscription',
      builder: (_, _) => const SubscriptionScreen(),
    ),
    GoRoute(path: '/checkout', builder: (_, _) => const CheckoutScreen()),
    GoRoute(
      path: '/trial-expired',
      builder: (_, _) => const TrialExpiredScreen(),
    ),
    GoRoute(
      path: '/upgrade-premium',
      builder: (_, _) => const UpgradePremiumScreen(),
    ),
    GoRoute(
      path: '/account-blocked',
      builder: (_, _) => const AccountBlockedScreen(),
    ),
    GoRoute(
      path: '/account-disabled',
      builder: (_, _) => const AccountDisabledScreen(),
    ),

    // Misc
    GoRoute(path: '/certificate', builder: (_, _) => const CertificateScreen()),
    GoRoute(
      path: '/share-result',
      builder: (_, _) => const ShareResultScreen(),
    ),
    GoRoute(path: '/help', builder: (_, _) => const HelpCenterScreen()),
    GoRoute(path: '/faq', builder: (_, _) => const FAQScreen()),
    GoRoute(path: '/about', builder: (_, _) => const AboutScreen()),
    GoRoute(path: '/debug', builder: (_, _) => const DebugScreen()),

    // App Support — rotas isoladas de visualização (ações neutras, sem fluxo).
    GoRoute(
      path: '/app-support/session-expired',
      builder: (_, _) => const UxSessionExpiredScreen(),
    ),
    GoRoute(
      path: '/app-support/new-version',
      builder: (_, _) => const UxNewVersionScreen(),
    ),
    GoRoute(
      path: '/app-support/server-error',
      builder: (_, _) => const UxServerErrorScreen(),
    ),
    GoRoute(
      path: '/app-support/about',
      builder: (_, _) => const UxAboutScreen(),
    ),
    GoRoute(
      path: '/app-support/session-locked',
      builder: (_, _) => const UxSessionLockedScreen(),
    ),
    GoRoute(
      path: '/app-support/mic-permission',
      builder: (_, _) => const UxMicPermissionScreen(),
    ),
    GoRoute(
      path: '/app-support/speech-unavailable',
      builder: (_, _) => const UxSpeechUnavailableScreen(),
    ),
    GoRoute(
      path: '/app-support/preparing-activity',
      builder: (_, _) => const UxPreparingActivityScreen(),
    ),

    GoRoute(path: '/speech-test', builder: (_, _) => const SpeechTestScreen()),

    // POC isolado de Pronunciation Assessment (fora do Gold Path).
    GoRoute(
      path: '/poc-pronunciation',
      builder: (_, _) => const PronunciationPocScreen(),
    ),
  ],
);
