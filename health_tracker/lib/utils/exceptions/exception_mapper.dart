import 'dart:async';
import 'dart:io';

import 'app_exception.dart';

/// Central mapping of errors to user-facing text and MCP / JSON-RPC error codes.
abstract final class ExceptionMapper {
  static String message(Object error) => switch (error) {
    AppException(:final message) => message,
    SocketException() || TimeoutException() => 'No connection. Check your network and try again.',
    FormatException(:final message) => 'Invalid data: $message',
    _ => 'Something went wrong: $error',
  };

  /// JSON-RPC error code for an error raised inside a tool or request handler.
  static int jsonRpcCode(Object error) => switch (error) {
    ValidationException() || FormatException() => -32602, // invalid params
    NotFoundException() => -32004,
    AuthException() => -32001,
    _ => -32603, // internal error
  };
}
