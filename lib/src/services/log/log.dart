// Copyright 2025 Pulse Events SDK Contributors
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import 'dart:developer' as dev;

class Log {
  final String sourceName;
  final bool _ignoreLogging;
  final void Function(String code, String message, Map<String, dynamic>? details)? _onWarning;
  final void Function(String message, dynamic error, StackTrace? stackTrace)? _onCriticalError;

  Log({
    required this.sourceName,
    required bool debugLogging,
    void Function(String code, String message, Map<String, dynamic>? details)? onWarning,
    void Function(String message, dynamic error, StackTrace? stackTrace)? onCriticalError,
  })  : _ignoreLogging = !debugLogging,
        _onWarning = onWarning,
        _onCriticalError = onCriticalError;

  static int _index = 1;
  static get _sequenceNumber {
    return _index++;
  }

  static String _formatMessage(String message, DateTime time, int sequenceNo) {
    return '[$sequenceNo] $message';
  }

  void e(String message, [Error? error, StackTrace? stackTrace]) {
    if (!_ignoreLogging) {
      final time = DateTime.now();
      final sn = _sequenceNumber;

      dev.log(
        _formatMessage(message, time, sn),
        sequenceNumber: sn,
        error: error,
        stackTrace: stackTrace ?? StackTrace.current,
        name: sourceName,
        time: time,
      );
    }
  }

  void i(String message) {
    if (_ignoreLogging) return;

    final time = DateTime.now();
    final sn = _sequenceNumber;

    dev.log(
      _formatMessage(message, time, sn),
      sequenceNumber: sn,
      name: sourceName,
      time: time,
    );
  }

  void criticalError(String message, dynamic error, [StackTrace? stackTrace]) {
    e(message, error is Error ? error : null, stackTrace);
    try {
      _onCriticalError?.call(message, error, stackTrace ?? StackTrace.current);
    } catch (_) {}
  }

  void warning(
    String code,
    String message, [
    Map<String, dynamic>? details,
  ]) {
    if (!_ignoreLogging) {
      final time = DateTime.now();
      final sn = _sequenceNumber;
      dev.log(
        _formatMessage('warning[$code]: $message ${details ?? const <String, dynamic>{}}', time, sn),
        sequenceNumber: sn,
        name: sourceName,
        time: time,
      );
    }

    try {
      _onWarning?.call(code, message, details);
    } catch (_) {
      // Warning callbacks must never affect event capture.
    }
  }
}
