import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/alert_message.dart';
import '../../models/metric_message.dart';
import '../../services/location_service.dart';
import '../../services/weather_stomp_service.dart';
import '../../widgets/metric_tile.dart';

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  final _locationService = LocationService();

  // Android emulator: 10.0.2.2 points to your PC localhost
  final _stomp = WeatherStompService(gatewayBaseUrl: 'http://10.0.2.2:8081');

  StreamSubscription<MetricMessage>? _metricsSub;
  StreamSubscription<AlertMessage>? _alertsSub;

  String _city = '...';
  final Map<String, double> _latest = {};
  String? _pm10Level;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    // 1) Determine city from GPS
    final city = await _locationService.getCurrentCityNormalized();

    // 2) Connect STOMP and subscribe
    await _stomp.connect();
    _stomp.subscribeCity(city);

    // 3) Listen for updates
    _metricsSub = _stomp.metricsStream.listen((m) {
      setState(() {
        _city = m.area;
        _latest[m.metric] = m.value;
      });
    });

    _alertsSub = _stomp.alertsStream.listen((a) {
      if (a.metric.toLowerCase() == 'pm10') {
        setState(() {
          _pm10Level = a.level;
        });
      }
    });

    setState(() {
      _city = city;
    });
  }

  @override
  void dispose() {
    _metricsSub?.cancel();
    _alertsSub?.cancel();
    super.dispose();
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 18) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final temp = _latest['temperature'];
    final pm10 = _latest['pm10'];
    final pm25 = _latest['pm25'];
    final humidity = _latest['humidity'];
    final wind = _latest['wind'];

    // Big number: prefer temperature, otherwise pm10
    final bigValue = temp ?? pm10 ?? 0.0;
    final bigUnit = temp != null ? '°C' : 'PM10';

    final statusText = _pm10Level == null
        ? 'LIVE'
        : (_pm10Level == 'RED' ? 'AIR QUALITY ALERT' : 'AIR QUALITY OK');

    return Scaffold(
      backgroundColor: const Color(0xFF070A2A),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFD6B67A),
                Color(0xFFB5B8C6),
                Color(0xFF070A2A),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.white70, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      _city,
                      style: const TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: _boot,
                      icon: const Icon(Icons.refresh, color: Colors.white70),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  _greeting(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 18),

                // Cloud icon (simple)
                Center(
                  child: Icon(Icons.cloud, size: 140, color: Colors.white.withOpacity(0.85)),
                ),
                const SizedBox(height: 10),

                // Big value
                Center(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: bigValue.toStringAsFixed(temp != null ? 0 : 0),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 78,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(
                          text: bigUnit,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 42,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    statusText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Metric tiles
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.6,
                    children: [
                    MetricTile(label: 'PM10', value: pm10, unit: 'µg/m³'),
MetricTile(label: 'PM2.5', value: pm25, unit: 'µg/m³'),
MetricTile(label: 'Humidity', value: humidity, unit: '%', digits: 0),
MetricTile(label: 'Wind', value: wind, unit: 'm/s'),

                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
