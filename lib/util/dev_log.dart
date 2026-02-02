import 'dart:convert';
import 'package:logger/logger.dart';

class DevLog {
  static const String tag = "DEV-LOG";
  static bool isEnabledLog = true;

  static final Logger logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,            // number of method calls to show
      errorMethodCount: 8,       // number of method calls if stacktrace is provided
      lineLength: 120,           // width of output
      colors: false,              // colorful log messages
      printEmojis: false,        // no emoji
      dateTimeFormat: DateTimeFormat.dateAndTime, // include timestamp
    ),
  );

  // ---------- Public shortcuts (default tag) ----------
  static void d(Object msg) => dWithTag(tag, msg);
  static void i(Object msg) => iWithTag(tag, msg);
  static void t(Object msg) => tWithTag(tag, msg);

  /// Error with optional error + stackTrace
  static void e(
      Object msg, {
        Object? error,
        StackTrace? stackTrace,
      }) =>
      eWithTag(tag, msg, error: error, stackTrace: stackTrace);

  // ---------- Tagged variants ----------
  static void dWithTag(String tag, Object msg) {
    if (!isEnabledLog) return;
    logger.d(_fmt(tag, msg));
  }

  static void iWithTag(String tag, Object msg) {
    if (!isEnabledLog) return;
    logger.i(_fmt(tag, msg));
  }

  static void tWithTag(String tag, Object msg) {
    if (!isEnabledLog) return;
    // logger.t exists in logger ^2.x; if not, switch to logger.v/wtf as needed.
    logger.t(_fmt(tag, msg));
  }

  static void eWithTag(
      String tag,
      Object msg, {
        Object? error,
        StackTrace? stackTrace,
      }) {
    if (!isEnabledLog) return;
    logger.e(_fmt(tag, msg), error: error, stackTrace: stackTrace);
  }

  // ---------- Helpers ----------
  /// Pretty-print Maps/Lists as JSON; everything else via toString().
  static String _fmt(String tag, Object? msg) {
    final String body = (msg is Map || msg is List)
        ? const JsonEncoder.withIndent('  ').convert(msg)
        : msg.toString();
    return "[$tag]\n$body";
  }
}
