import 'dart:async';
import 'dart:convert';

import 'package:stomp_dart_client/stomp_dart_client.dart';


import '../models/alert_message.dart';
import '../models/metric_message.dart';

class WeatherStompService {
  WeatherStompService({
    required this.gatewayBaseUrl,
  });

  /// For Android emulator use: http://10.0.2.2:8081
  final String gatewayBaseUrl;

  StompClient? _client;

  final _metricsController = StreamController<MetricMessage>.broadcast();
  final _alertsController = StreamController<AlertMessage>.broadcast();

  Stream<MetricMessage> get metricsStream => _metricsController.stream;
  Stream<AlertMessage> get alertsStream => _alertsController.stream;

  String? _currentCity;

  StompUnsubscribe? _metricsUnsub;
  StompUnsubscribe? _alertsUnsub;

  bool get isConnected => _client?.connected ?? false;

  Future<void> connect() async {
    if (_client != null && _client!.connected) return;

    final url = '$gatewayBaseUrl/ws';

    _client = StompClient(
      config: StompConfig.sockJS(
        url: url,
        onConnect: _onConnect,
        beforeConnect: () async {
          await Future.delayed(const Duration(milliseconds: 200));
        },
        onWebSocketError: (dynamic err) {
          // print('WS error: $err');
        },
        onStompError: (StompFrame frame) {
          // print('STOMP error: ${frame.body}');
        },
        onDisconnect: (_) {
          // print('Disconnected');
        },
        heartbeatIncoming: const Duration(seconds: 10),
        heartbeatOutgoing: const Duration(seconds: 10),
        reconnectDelay: const Duration(seconds: 3),
      ),
    );

    _client!.activate();
  }

  void _onConnect(StompFrame frame) {
    // Re-subscribe if we already chose a city
    if (_currentCity != null) {
      subscribeCity(_currentCity!);
    }
  }

  /// Subscribe to live metrics + alerts for one city
  void subscribeCity(String cityNormalized) {
    _currentCity = cityNormalized;

    if (_client == null || !_client!.connected) return;

    // ✅ Prevent duplicate subscriptions
    _metricsUnsub?.call();
    _alertsUnsub?.call();

    final metricsDest = '/topic/metrics/$cityNormalized';
    final alertsDest = '/topic/alerts/$cityNormalized';

    _metricsUnsub = _client!.subscribe(
      destination: metricsDest,
      callback: (StompFrame frame) {
        if (frame.body == null) return;
        final data = json.decode(frame.body!);
        if (data is Map<String, dynamic>) {
          _metricsController.add(MetricMessage.fromJson(data));
        }
      },
    );

    _alertsUnsub = _client!.subscribe(
      destination: alertsDest,
      callback: (StompFrame frame) {
        if (frame.body == null) return;
        final data = json.decode(frame.body!);
        if (data is Map<String, dynamic>) {
          _alertsController.add(AlertMessage.fromJson(data));
        }
      },
    );
  }

  Future<void> disconnect() async {
    // ✅ Only unsubscribe and deactivate (don’t close streams unless app is shutting down)
    _metricsUnsub?.call();
    _alertsUnsub?.call();
    _metricsUnsub = null;
    _alertsUnsub = null;

    _client?.deactivate();
    _client = null;
  }

  /// Call this only when your app is closing completely
  Future<void> dispose() async {
    await disconnect();
    await _metricsController.close();
    await _alertsController.close();
  }
}
