import 'dart:developer' as developer;

enum LogLevel { debug, info, warning, error, success }

class Logger {
  static void log(
    String message, {
    LogLevel level = LogLevel.info,
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    final timestamp = DateTime.now().toIso8601String();
    final logTag = tag ?? 'App';
    final prefix = _getPrefix(level);

    final logMessage = '[$timestamp] $prefix [$logTag] $message';

    switch (level) {
      case LogLevel.debug:
        developer.log(logMessage, name: logTag);
        break;
      case LogLevel.info:
        developer.log(logMessage, name: logTag);
        break;
      case LogLevel.warning:
        developer.log(logMessage, name: logTag, level: 900);
        if (error != null) {
          developer.log('Error: $error', name: logTag, level: 900);
        }
        break;
      case LogLevel.error:
        developer.log(logMessage, name: logTag, level: 1000, error: error, stackTrace: stackTrace);
        break;
      case LogLevel.success:
        developer.log(logMessage, name: logTag);
        break;
    }

    // Also print to console for visibility
    print(logMessage);
    if (error != null) {
      print('Error details: $error');
    }
  }

  static String _getPrefix(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return '🔍 DEBUG';
      case LogLevel.info:
        return 'ℹ️  INFO';
      case LogLevel.warning:
        return '⚠️  WARNING';
      case LogLevel.error:
        return '❌ ERROR';
      case LogLevel.success:
        return '✅ SUCCESS';
    }
  }

  // Convenience methods
  static void debug(String message, {String? tag}) {
    log(message, level: LogLevel.debug, tag: tag);
  }

  static void info(String message, {String? tag}) {
    log(message, level: LogLevel.info, tag: tag);
  }

  static void warning(String message, {String? tag, Object? error}) {
    log(message, level: LogLevel.warning, tag: tag, error: error);
  }

  static void error(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    log(message, level: LogLevel.error, tag: tag, error: error, stackTrace: stackTrace);
  }

  static void success(String message, {String? tag}) {
    log(message, level: LogLevel.success, tag: tag);
  }
}

