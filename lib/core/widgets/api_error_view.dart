import 'dart:developer';

import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import 'generic_error_view.dart';
import 'message_view.dart';
import 'not_found_view.dart';
import 'offline_view.dart';
import 'server_error_view.dart';

// one message per kind of error. no default: ApiException is sealed,
// so a new subclass doesn't compile until it has a view here
class ApiErrorView extends StatelessWidget {
  const ApiErrorView(this.error, {super.key, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (error) {
      NoConnectionException() => OfflineView(onRetry: onRetry),
      // the app already went back to login, this is only seen for a frame
      UnauthorizedException() => const MessageView(
        icon: Icons.lock_outline,
        text: 'Session expired, sign in again',
      ),
      NotFoundException() => const NotFoundView(),
      ServerException(:final status) => ServerErrorView(
        status,
        onRetry: onRetry,
      ),
      BadResponseException(:final detail) => _logged(detail),
    };
  }

  // bad JSON is a bug report, not a Retry: log the field, show a generic error
  Widget _logged(String? detail) {
    log('bad response: $detail', name: 'api');
    return const GenericErrorView();
  }
}
