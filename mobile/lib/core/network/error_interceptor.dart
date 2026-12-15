import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'network_provider.dart';

class ErrorInterceptor extends Interceptor {
  final Ref ref;

  ErrorInterceptor(this.ref);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final context = routerKey.currentContext;
    if (context == null) return handler.next(err);

    // Network error
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError) {
      ref.read(networkProvider.notifier).retry();
      context.go('/offline');
      return handler.next(err);
    }

    // 401 — Session expired
    if (err.response?.statusCode == 401) {
      context.go('/session-expired');
      return handler.next(err);
    }

    // 403 — Forbidden
    if (err.response?.statusCode == 403) {
      context.go('/access-denied');
      return handler.next(err);
    }

    // 5xx — Server error
    if (err.response?.statusCode != null && err.response!.statusCode! >= 500) {
      context.go('/server-error');
      return handler.next(err);
    }

    handler.next(err);
  }
}

final routerKey = GlobalKey<NavigatorState>();
