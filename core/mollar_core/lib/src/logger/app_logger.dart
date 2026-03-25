/// Logging levels for the application.
enum LogLevel { debug, info, warning, error }

/// Abstract logging interface for the application.
///
/// Implement this to provide platform-specific logging (console, file,
/// remote service, etc.). Use [AppLogger.instance] for global access.
///
/// **Android analogy:** This is like `Timber` — a pluggable logging facade.
abstract class AppLogger {
  /// The global logger instance.
  ///
  /// Set once during app initialization via [AppLogger.init].
  /// Defaults to [_NoOpLogger] (silent) until initialized.
  static AppLogger instance = _NoOpLogger();

  /// Initializes the global logger.
  static void init(AppLogger logger) => instance = logger;

  /// Log a debug message (verbose, dev-only).
  void debug(String message, {String? tag});

  /// Log an informational message (notable events).
  void info(String message, {String? tag});

  /// Log a warning (unexpected but recoverable).
  void warning(String message, {String? tag, Object? error});

  /// Log an error (failures, exceptions).
  void error(String message, {String? tag, Object? error, StackTrace? stack});
}

/// Silent logger used before [AppLogger.init] is called.
class _NoOpLogger extends AppLogger {
  @override
  void debug(String message, {String? tag}) {}
  @override
  void info(String message, {String? tag}) {}
  @override
  void warning(String message, {String? tag, Object? error}) {}
  @override
  void error(String message, {String? tag, Object? error, StackTrace? stack}) {}
}
