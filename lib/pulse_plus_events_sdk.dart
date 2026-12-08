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

library pulse_plus_events_sdk;

export 'src/core/pulse_events_sdk.dart';
export 'src/interfaces/event_context.dart';
export 'src/interfaces/warning_callback.dart';
export 'src/config/pulse_events_sdk_config.dart';
export 'src/exceptions/pulse_events_exceptions.dart';
export 'src/exceptions/internal_exceptions.dart';
export 'src/services/frequency_sync_event_service/background_worker.dart'
    show executePulsePlusEventsTask, pulsePlusEventsTaskName;
