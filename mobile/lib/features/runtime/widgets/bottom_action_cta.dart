import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/runtime/providers/runtime_provider.dart';

class BottomActionCta extends ConsumerWidget {
  const BottomActionCta({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(runtimeProvider);

    return FilledButton(
      onPressed: () {
        switch (state.status) {
          case RuntimeStatus.topicFinished:
            ref.read(runtimeProvider.notifier).nextTopic();
            break;
          case RuntimeStatus.error:
            ref.read(runtimeProvider.notifier).retry();
            break;
          default:
            break;
        }
      },
      child: Text(_getButtonText(state.status)),
    );
  }

  String _getButtonText(RuntimeStatus status) {
    switch (status) {
      case RuntimeStatus.topicFinished:
        return 'Continue';
      case RuntimeStatus.error:
        return 'Retry';
      default:
        return '';
    }
  }
}