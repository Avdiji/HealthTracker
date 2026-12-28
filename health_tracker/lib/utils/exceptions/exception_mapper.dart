import 'dart:async';
import 'dart:io';

import 'app_exception.dart';

/// Central mapping of errors to user-facing text.
abstract final class ExceptionMapper {
  static String message(Object error) => switch (error) {
    AppException(:final message) => message,
    SocketException() || TimeoutException() => 'No connection. Check your network and try again.',
    FormatException(:final message) => 'Invalid data: $message',
    _ => 'Something went wrong: $error',
  };
}
