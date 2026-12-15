import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/core_providers.dart';

class CompetenciesScreen extends ConsumerStatefulWidget {
  const CompetenciesScreen({super.key});
  @override
  ConsumerState<CompetenciesScreen> createState() => _CompetenciesScreenState();
}

class _CompetenciesScreenState extends ConsumerState<CompetenciesScreen> {
  List<Map<String, dynamic>> _competencies = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = ref.read(apiClientProvider);
    try {
      final res = await api.get<List<dynamic>>('/progress/competencies');
      _competencies = (res.data as List).cast();
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Competências')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ..._competencies.map(
                  (c) => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                c['name'] as String? ?? '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text('${(c['score'] as num?)?.toInt() ?? 0}%'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value:
                                ((c['score'] as num?)?.toDouble() ?? 0) / 100,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Anterior: ${(c['previousScore'] as num?)?.toInt() ?? 0}%',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => context.go('/progress'),
                  child: const Text('Voltar ao Progresso'),
                ),
              ],
            ),
    );
  }
}
