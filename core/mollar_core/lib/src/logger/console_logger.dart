import 'dart:developer' as dev;

import 'package:mollar_core/src/logger/app_logger.dart';

/// ANSI color codes for terminal output.
const _reset = '\x1B[0m';
const _gray = '\x1B[90m';
const _green = '\x1B[32m';
const _yellow = '\x1B[33m';
const _red = '\x1B[31m';
const _cyan = '\x1B[36m';

/// Console logger implementation with colored output for development.
///
/// Uses `dart:developer` log for structured output visible in DevTools,
/// and prints colored lines to stdout for terminal readability.
class ConsoleLogger extends AppLogger {
  @override
  void debug(String message, {String? tag}) {
    final label = _label(tag);
    dev.log('$label$message', name: 'DEBUG');
    // ignore: avoid_print
    print('$_gray[DEBUG]$label $message$_reset');
  }

  @override
  void info(String message, {String? tag}) {
    final label = _label(tag);
    dev.log('$label$message', name: 'INFO');
    // ignore: avoid_print
    print('$_green[INFO]$_cyan$label $_reset$message');
  }

  @override
  void warning(String message, {String? tag, Object? error}) {
    final label = _label(tag);
    final suffix = error != null ? ' | $error' : '';
    dev.log('$label$message$suffix', name: 'WARN');
    // ignore: avoid_print
    print('$_yellow[WARN]$label $message$suffix$_reset');
  }

  @override
  void error(
    String message, {
    String? tag,
    Object? error,
    StackTrace? stack,
  }) {
    final label = _label(tag);
    final suffix = error != null ? ' | $error' : '';
    dev.log('$label$message$suffix', name: 'ERROR', stackTrace: stack);
    // ignore: avoid_print
    print('$_red[ERROR]$label $message$suffix$_reset');
    if (stack != null) {
      // ignore: avoid_print
      print('$_red$stack$_reset');
    }
  }

  String _label(String? tag) => tag != null ? ' [$tag]' : '';
}
