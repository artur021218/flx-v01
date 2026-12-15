import 'dart:async';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum NetworkStatus { online, offline, limited, unknown }

class NetworkState {
  final NetworkStatus status;
  final bool wasOffline;
  final DateTime? lastOnlineAt;

  const NetworkState({
    this.status = NetworkStatus.online,
    this.wasOffline = false,
    this.lastOnlineAt,
  });

  bool get isOnline => status == NetworkStatus.online;
}

final networkProvider = StateNotifierProvider<NetworkNotifier, NetworkState>((
  ref,
) {
  return NetworkNotifier();
});

class NetworkNotifier extends StateNotifier<NetworkState> {
  NetworkNotifier() : super(const NetworkState()) {
    _startMonitoring();
  }

  Timer? _timer;

  void _startMonitoring() {
    _check();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _check());
  }

  Future<void> _check() async {
    try {
      final result = await InternetAddress.lookup(
        'google.com',
      ).timeout(const Duration(seconds: 3));
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        if (!state.isOnline) {
          state = NetworkState(
            status: NetworkStatus.online,
            lastOnlineAt: DateTime.now(),
          );
        }
      } else {
        state = NetworkState(status: NetworkStatus.offline, wasOffline: true);
      }
    } catch (_) {
      if (state.isOnline) {
        state = NetworkState(status: NetworkStatus.offline, wasOffline: true);
      }
    }
  }

  Future<bool> retry() async {
    await _check();
    return state.isOnline;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
