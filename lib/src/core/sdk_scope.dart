import '../config/pulse_events_sdk_config.dart';
import '../services/interfaces/database_service.dart';
import '../services/log/log.dart';
import '../services/network/dio_network_service.dart';

class SdkScope {
  final PulseEventsSdkConfig config;
  final IDatabaseService database;
  final Log log;
  DioNetworkServiceType _network;

  SdkScope({
    required this.config,
    required this.database,
    required this.log,
    required DioNetworkServiceType network,
  }) : _network = network;

  DioNetworkServiceType get network => _network;

  void replaceNetwork(DioNetworkServiceType network) {
    _network = network;
  }
}
