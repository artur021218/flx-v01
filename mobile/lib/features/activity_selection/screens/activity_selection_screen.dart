import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/activity_selection_provider.dart';

class ActivitySelectionScreen extends ConsumerStatefulWidget {
  const ActivitySelectionScreen({super.key});

  @override
  ConsumerState<ActivitySelectionScreen> createState() => _ActivitySelectionScreenState();
}

class _ActivitySelectionScreenState extends ConsumerState<ActivitySelectionScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(activitySelectionProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(activitySelectionProvider);

    ref.listen<ActivitySelectionState>(activitySelectionProvider, (_, state) {
      if (state.status == ActivitySelectionStatus.sessionReady && state.sessionId != null) {
        context.go('/runtime/${state.sessionId}');
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Atividades')),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.status == ActivitySelectionStatus.error
              ? _buildError(state)
              : _buildContent(state),
    );
  }

  Widget _buildError(ActivitySelectionState state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(state.error ?? 'Erro ao carregar'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => ref.read(activitySelectionProvider.notifier).load(),
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(ActivitySelectionState state) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (state.recommended != null) ...[
          Text('Recomendado para hoje',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _RecommendationCard(
            activity: state.recommended!,
            onStart: () => ref.read(activitySelectionProvider.notifier).startActivity(
              state.recommended!['activityId'] as String,
            ),
          ),
          const SizedBox(height: 24),
        ],

        Text('Todas as atividades',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),

        ...state.catalog.map((activity) => _ActivityCard(
          activity: activity,
          onSelect: () => ref.read(activitySelectionProvider.notifier).startActivity(
            activity['id'] as String,
          ),
        )),
      ],
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  final Map<String, dynamic> activity;
  final VoidCallback onStart;

  const _RecommendationCard({required this.activity, required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    activity['title'] as String? ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.star, color: Colors.amber),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              activity['reason'] as String? ?? '',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Flexible(child: _buildChip(activity['category'] as String? ?? '')),
                const SizedBox(width: 8),
                Flexible(child: _buildChip(activity['difficulty'] as String? ?? '')),
                const Spacer(),
                Flexible(
                  child: Text(
                    '${activity['estimatedMinutes'] ?? ''} min',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: onStart, child: const Text('Começar')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final Map<String, dynamic> activity;
  final VoidCallback onSelect;

  const _ActivityCard({required this.activity, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.play_circle_outline),
        title: Text(activity['title'] as String? ?? ''),
        subtitle: Text('${activity['category'] ?? ''} • ${activity['difficulty'] ?? ''}'),
        trailing: Text('${activity['estimatedMinutes'] ?? ''} min'),
        onTap: onSelect,
      ),
    );
  }
}