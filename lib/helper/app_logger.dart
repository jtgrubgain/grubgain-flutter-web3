import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warning, error }

class AppLogger {
  static bool _enabled = kDebugMode;

  static void init({bool forceEnable = false}) {
    _enabled = kDebugMode || forceEnable;
  }

  static void debug(Object? message, {String tag = 'DEBUG'}) {
    if (_enabled) {
      _printLog(tag, message);
    }
  }

  static void info(Object? message, {String tag = 'INFO'}) {
    if (_enabled) {
      _printLog(tag, message);
    }
  }

  static void warn(Object? message, {String tag = 'WARN'}) {
    if (_enabled) {
      _printLog(tag, message);
    }
  }

  static void error(Object? message, {String tag = 'ERROR'}) {
    if (_enabled) {
      _printLog(tag, message);
    }
  }

  static void log(Object? message, {LogLevel level = LogLevel.info, String tag = 'LOG'}) {
    if (!_enabled) return;

    switch (level) {
      case LogLevel.debug:
        debug(message, tag: tag);
        break;
      case LogLevel.info:
        info(message, tag: tag);
        break;
      case LogLevel.warning:
        warn(message, tag: tag);
        break;
      case LogLevel.error:
        error(message, tag: tag);
        break;
    }
  }

  static void _printLog(String tag, Object? message) {
    final timestamp = DateTime.now().toIso8601String();
    final formatted = '[$timestamp][$tag]: $message';

    debugPrint(formatted); // works well for long text and Flutter logs
    developer.log(formatted, name: tag);
  }
}
