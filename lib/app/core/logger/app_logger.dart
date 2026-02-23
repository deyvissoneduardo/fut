import 'dart:developer' as developer;

enum LogLevel { debug, info, warning, error }

class AppLogger {
  final bool enableLogs;
  final String environment;

  AppLogger({this.enableLogs = true, this.environment = 'development'});

  void debug(String message, {Object? data}) {
    _log(LogLevel.debug, message, data: data);
  }

  void info(String message, {Object? data}) {
    _log(LogLevel.info, message, data: data);
  }

  void warning(String message, {Object? data}) {
    _log(LogLevel.warning, message, data: data);
  }

  void error(String message, {Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.error, message, error: error, stackTrace: stackTrace);
  }

  void _log(
    LogLevel level,
    String message, {
    Object? data,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!enableLogs) return;

    final emoji = _getEmoji(level);
    final levelName = level.name.toUpperCase();
    final timestamp = DateTime.now().toIso8601String();

    final formattedMessage = '[$timestamp] $emoji $levelName: $message';

    developer.log(
      formattedMessage,
      name: 'app fut',
      error: error,
      stackTrace: stackTrace,
    );

    if (data != null) {
      developer.log('Data: $data', name: 'PortalRH');
    }
  }

  String _getEmoji(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return '🔍';
      case LogLevel.info:
        return 'ℹ️';
      case LogLevel.warning:
        return '⚠️';
      case LogLevel.error:
        return '❌';
    }
  }
}
