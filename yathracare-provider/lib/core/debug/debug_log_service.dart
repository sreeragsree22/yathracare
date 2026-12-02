import 'dart:io';
import 'package:flutter/foundation.dart';

enum DebugLogLevel {
  info,
  network,
  success,
  warning,
  error,
}

class DebugLogEntry {
  final int id;
  final DateTime timestamp;
  final String message;
  final DebugLogLevel level;
  final String? tag;

  const DebugLogEntry({
    required this.id,
    required this.timestamp,
    required this.message,
    required this.level,
    this.tag,
  });

  String get formattedTime {
    final h = timestamp.hour.toString().padLeft(2, '0');
    final m = timestamp.minute.toString().padLeft(2, '0');
    final s = timestamp.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}

class DebugLogService {
  DebugLogService._() {
    if (kDebugMode) {
      _initDebugPrintHook();
    }
  }

  static final DebugLogService instance = DebugLogService._();

  static const int maxLogs = 200;
  final List<DebugLogEntry> _logs = [];
  int _counter = 0;

  final ValueNotifier<int> logCountNotifier = ValueNotifier<int>(0);
  final ValueNotifier<String?> latestOtpNotifier = ValueNotifier<String?>(null);

  List<DebugLogEntry> get logs => List.unmodifiable(_logs);
  String? get latestOtp => latestOtpNotifier.value;

  bool _hookInitialized = false;

  bool get _isTesting {
    try {
      return !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }

  void _initDebugPrintHook() {
    if (_hookInitialized || _isTesting) return;
    _hookInitialized = true;

    final originalDebugPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      originalDebugPrint(message, wrapWidth: wrapWidth);
      if (message != null && message.isNotEmpty) {
        _ingestMessage(message);
      }
    };
  }

  void log(
    String message, {
    DebugLogLevel? level,
    String? tag,
  }) {
    if (!kDebugMode) return;
    _addEntry(message, level: level ?? _detectLevel(message), tag: tag);
  }

  void _ingestMessage(String rawMessage) {
    _addEntry(rawMessage, level: _detectLevel(rawMessage));
  }

  DebugLogLevel _detectLevel(String rawMessage) {
    if (rawMessage.contains('❌') ||
        rawMessage.contains('ERROR') ||
        rawMessage.contains('Error') ||
        rawMessage.contains('Exception') ||
        rawMessage.contains('failed')) {
      return DebugLogLevel.error;
    } else if (rawMessage.contains('⚠️') ||
        rawMessage.contains('WARNING') ||
        rawMessage.contains('Warning')) {
      return DebugLogLevel.warning;
    } else if (rawMessage.contains('✅') ||
        rawMessage.contains('success: true') ||
        rawMessage.contains('succeeded')) {
      return DebugLogLevel.success;
    } else if (rawMessage.contains('🌐') ||
        rawMessage.contains('[DIO') ||
        rawMessage.contains('HTTP')) {
      return DebugLogLevel.network;
    }
    return DebugLogLevel.info;
  }

  void _addEntry(String message, {required DebugLogLevel level, String? tag}) {
    // Extract OTP if present in log message
    _checkForOtp(message);

    final entry = DebugLogEntry(
      id: ++_counter,
      timestamp: DateTime.now(),
      message: message,
      level: level,
      tag: tag,
    );

    if (_logs.length >= maxLogs) {
      _logs.removeAt(0);
    }
    _logs.add(entry);
    logCountNotifier.value = _logs.length;
  }

  void setLatestOtp(String? otp) {
    if (otp != null && otp.isNotEmpty && RegExp(r'^\d{4,6}$').hasMatch(otp)) {
      latestOtpNotifier.value = otp;
    }
  }

  void _checkForOtp(String text) {
    // Look for patterns like "otp: 123456", "otp:123456", "OTP: 123456", "otp = 123456"
    final regexWithKeyword = RegExp(
      r'(?:otp|OTP|code)[\s:=]+([0-9]{4,6})\b',
      caseSensitive: false,
    );
    final match = regexWithKeyword.firstMatch(text);
    if (match != null) {
      final code = match.group(1);
      if (code != null) {
        latestOtpNotifier.value = code;
      }
    }
  }

  void clearLogs() {
    _logs.clear();
    logCountNotifier.value = 0;
  }
}
