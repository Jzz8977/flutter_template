import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:talker_flutter/talker_flutter.dart';

class AppLogger {
  AppLogger._();

  static final Talker _talker = TalkerFlutter.init(
    settings: TalkerSettings(
      useConsoleLogs: kDebugMode,
      maxHistoryItems: 500,
    ),
  );

  static Talker get talker => _talker;

  static void verbose(Object? msg) => _talker.verbose(msg);
  static void debug(Object? msg) => _talker.debug(msg);
  static void info(Object? msg) => _talker.info(msg);
  static void warning(Object? msg) => _talker.warning(msg);
  static void error(Object? msg, [Object? error, StackTrace? st]) =>
      _talker.error(msg, error, st);
  static void handle(Object error, [StackTrace? st, String? msg]) =>
      _talker.handle(error, st, msg);

  static void setupErrorHandlers() {
    FlutterError.onError = (FlutterErrorDetails details) {
      _talker.handle(details.exception, details.stack, 'FlutterError');
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace st) {
      _talker.handle(error, st, 'PlatformDispatcher');
      return true;
    };

    ErrorWidget.builder = (FlutterErrorDetails details) {
      if (kReleaseMode) {
        return const Material(
          color: Colors.transparent,
          child: Center(
            child: Icon(Icons.error_outline, color: Colors.red, size: 32),
          ),
        );
      }
      return Material(
        color: Colors.transparent,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Render error:\n${details.exceptionAsString()}',
              style: const TextStyle(color: Colors.red, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    };
  }
}
