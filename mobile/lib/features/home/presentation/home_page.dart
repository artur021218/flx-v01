import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/goals/providers/goals_provider.dart';
import 'package:mobile/features/home/presentation/widgets/continue_learning_section.dart';
import 'package:mobile/features/home/presentation/widgets/stats_section.dart';
import 'package:mobile/features/home/presentation/widgets/today_goal_section.dart';
import 'package:mobile/features/profile/providers/profile_provider.dart';
import 'package:mobile/features/progress/providers/progress_provider.dart';
import 'package:mobile/features/runtime/providers/runtime_provider.dart';
import 'package:go_router/go_router.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    ref.read(progressProvider.notifier).load();
    ref.read(goalsProvider.notifier).load();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<RuntimeState>(runtimeProvider, (_, state) {
      if (state.sessionId != null &&
          state.status != RuntimeStatus.creatingSession &&
          state.status != RuntimeStatus.error) {
        context.go('/runtime/${state.sessionId}');
      }
    });

    final profile = ref.watch(profileProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.primary.withValues(alpha: 0.1),
                theme.colorScheme.secondary.withValues(alpha: 0.1),
              ],
            ),
          ),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              profile.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Text(error.toString()),
                data: (profile) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '👋 Good Morning ${profile.firstName ?? ''}',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Continue your learning journey',
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const TodayGoalSection(),
              const SizedBox(height: 24),
              const ContinueLearningSection(),
              const SizedBox(height: 24),
              const StatsSection(),
            ],
          ),
        ),
      ),
    );
  }
}
