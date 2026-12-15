import 'package:flutter/material.dart';

import 'router.dart';
import 'screen_source_overlay.dart';
import '../core/theme/app_theme.dart';

class FlyLangApp extends StatelessWidget {
  const FlyLangApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'FlyLang',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,

      routerConfig: router,
      builder: (context, child) => ScreenSourceRouterOverlay(child: child),
    );
  }
}