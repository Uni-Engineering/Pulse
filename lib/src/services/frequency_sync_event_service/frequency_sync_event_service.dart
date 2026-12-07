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

import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:pulse_plus_events_sdk/pulse_plus_events_sdk.dart';
import 'package:pulse_plus_events_sdk/src/constants/constants.dart';

import '../../core/sdk_scope.dart';
import '../../db_models/sdk_config_data_model.dart';
import '../../interfaces/events_service.dart';
import '../db/hive_database_service.dart';
import '../log/log.dart';
import '../network/dio_network_service.dart';
import '../synchronization/lock.dart';
import '../utils/extensions.dart';
import '../utils/utils.dart';
import 'background_worker.dart';
import 'models/events_sdk_config.dart';
import 'workers/single_task_worker.dart';
import 'workers/worker.dart';

part 'event_manager.dart';

enum Status { notConfigured, configured, failed }

class FrequencySyncEventService implements IEventsService {
  static const tag = 'FrequencySyncEventService';

  late EventManager _eventManager;
  late SdkScope _scope;

  Status _configurationStatus = Status.notConfigured;
  bool get _isSdkNotReady => _configurationStatus != Status.configured;

  @override
  Future<bool> init({
    required String baseUrl,
    required String configUrl,
    required String appId,
    required EventContext eventContext,
    required PulseEventsSdkConfig config,
    bool debugMode = false,
  }) async {
    final log = Log(
      sourceName: config.logSourceName,
      debugLogging: config.debugLogging || debugMode,
      onWarning: config.onWarning,
      onCriticalError: config.onCriticalError,
    );
    try {
      log.i(
        '$tag: init({...}) invoked with {baseUrl: $baseUrl, configUrl: $configUrl, appId: $appId, debugMode: $debugMode}',
      );

      _scope = SdkScope(
        config: config,
        log: log,
        database: HiveDatabaseService(databaseId: appId, baseDirectory: config.databaseDirectory, log: log),
        network: DioNetworkService(
          appType: appId,
          baseUrl: baseUrl,
          eventContext: eventContext,
          config: config,
          log: log,
        ),
      );

      _eventManager = EventManager(
        _scope,
        baseUrl: baseUrl,
        appId: appId,
        eventContext: eventContext,
        debugMode: debugMode,
      );

      await _eventManager.init(configUrl: configUrl);

      log.i('$tag: init({...}) configured - sdk now ready to accept events!');
      _configurationStatus = Status.configured;
    } on PulseEventsExceptions catch (e) {
      log.criticalError('$tag: init({...}) failed with exception: $e', e, StackTrace.current);
      _configurationStatus = Status.failed;
      return false;
    }

    return true;
  }

  @override
  void logout() {
    // ignore logout invocation if sdk is not yet ready
    if (_isSdkNotReady) return;

    _eventManager.logout();
  }

  @override
  void setUserId({required String userId}) {
    // ignore setUserId invocation if sdk is not yet ready
    if (_isSdkNotReady) return;

    _eventManager.userId = userId;
  }

  @override
  void trackEvent({
    required String eventName,
    required Map<String, dynamic> payload,
    int? priority,
  }) {
    if (_isSdkNotReady) throw NotReady('SDK status: $_configurationStatus');

    _eventManager.trackEvent(
      eventName: eventName,
      payload: payload,
      priority: priority ?? _scope.config.defaultEventPriority,
    );
  }

  @override
  void refreshEventContext(EventContext newEventContext) {
    _eventManager.setEventContext = newEventContext;
  }
}
