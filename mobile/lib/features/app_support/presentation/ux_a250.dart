import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_theme.dart';

class ShareAchievementScreen extends StatelessWidget {
  const ShareAchievementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.ios_share, size: 100, color: AppColors.primary),
              const SizedBox(height: 32),
              Text('Compartilhar conquista', style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Text('Compartilhe seu progresso nas redes sociais.', style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.center),
              const SizedBox(height: 32),
              const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.camera_alt), SizedBox(width: 20), Icon(Icons.link), SizedBox(width: 20), Icon(Icons.chat), SizedBox(width: 20), Icon(Icons.share)]),
            ],
          ),
        ),
      ),
    );
  }
}
