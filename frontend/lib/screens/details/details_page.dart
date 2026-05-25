import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../models/alert_message.dart';
import '../../models/live_city_metrics.dart';
import '../../models/metric_message.dart';
import '../../services/appservice.dart';

class DetailsPage extends StatefulWidget {
  const DetailsPage({super.key});

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  final _metrics = LiveCityMetrics();

  StreamSubscription<MetricMessage>? _metricsSub;
  StreamSubscription<AlertMessage>? _alertsSub;

  String _city = 'skopje';

  String? _alertLevel; // GREEN / RED
  String? _alertText;

  bool _connected = false;
  bool _connecting = false;

  int _selectedIndex = 0;

  // ---------- NAV ----------
  void _navigateBottomBar(int index) {
    setState(() => _selectedIndex = index);

    if (index == 1) {
      // Your "all cities" route (change if needed)
      Navigator.pushNamed(context, "/locations");
    } else if (index == 2) {
      // Your map route (change if needed)
      Navigator.pushNamed(context, "/map");
    }
  }

  // ---------- LIFE CYCLE ----------
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context)?.settings.arguments;
    final newCity = (args is String && args.isNotEmpty) ? args : 'skopje';

    // Only resubscribe if city changed, otherwise do it once
    if (newCity != _city || (!_connected && !_connecting)) {
      _city = newCity;
      _subscribeForCity();
    }
  }

  Future<void> _subscribeForCity() async {
    if (_connecting) return;
    _connecting = true;

    await _metricsSub?.cancel();
    await _alertsSub?.cancel();
    _metricsSub = null;
    _alertsSub = null;

    if (mounted) {
      setState(() {
        _connected = false;
        _alertLevel = null;
        _alertText = null;
      });
    }

    // ✅ Connect STOMP
    await AppServices.stomp.connect();

    // ✅ Subscribe to this city topics
    AppServices.stomp.subscribeCity(_city);

    // ✅ Listen metrics
    _metricsSub = AppServices.stomp.metricsStream.listen((msg) {
      if (!mounted) return;
      if (msg.area.toLowerCase() != _city.toLowerCase()) return;

      setState(() {
        _connected = true;
        _metrics.update(msg.metric, msg.value, msg.timestamp);
      });
    });

    // ✅ Listen alerts
    _alertsSub = AppServices.stomp.alertsStream.listen((msg) {
      if (!mounted) return;
      if (msg.area.toLowerCase() != _city.toLowerCase()) return;

      setState(() {
        _connected = true;
        _alertLevel = msg.level;
        _alertText = msg.reason ?? '${msg.metric} is ${msg.level}';
      });
    });

    _connecting = false;
  }

  @override
  void dispose() {
    _metricsSub?.cancel();
    _alertsSub?.cancel();
    super.dispose();
  }

  // ---------- HELPERS ----------
  String _fmt(double? v, {int digits = 1}) {
    if (v == null) return '--';
    return v.toStringAsFixed(digits);
  }

  String _fmtTime(DateTime? t) {
    if (t == null) return '--:--:--';
    return '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}:'
        '${t.second.toString().padLeft(2, '0')}';
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return "Good Morning";
    if (h < 18) return "Good Afternoon";
    return "Good Evening";
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    final cityTitle = _city[0].toUpperCase() + _city.substring(1);

    // We'll display temperature if it exists, otherwise show "--"
    final temp = _metrics.temperature;

    // You had this image in your UI (make sure it exists)
    // If it doesn’t exist, comment it out.
    const heroImagePath = "assets/images/8.png";

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 8, 9, 42),
      extendBodyBehindAppBar: true,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.fromLTRB(40, 1.2 * kToolbarHeight, 40, 20),
        child: SizedBox(
          height: MediaQuery.of(context).size.height,
          child: Stack(
            children: [
              // --- BLUR BACKGROUND SHAPES ---
              Align(
                alignment: const AlignmentDirectional(10, -0.3),
                child: Container(
                  height: 300,
                  width: 300,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.fromARGB(255, 228, 234, 245),
                  ),
                ),
              ),
              Align(
                alignment: const AlignmentDirectional(-10, -0.3),
                child: Container(
                  height: 300,
                  width: 300,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.fromARGB(255, 228, 234, 245),
                  ),
                ),
              ),
              Align(
                alignment: const AlignmentDirectional(0, -1.2),
                child: Container(
                  height: 300,
                  width: 500,
                  decoration: const BoxDecoration(
                    shape: BoxShape.rectangle,
                    color: Color.fromARGB(255, 227, 204, 167),
                  ),
                ),
              ),

              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 150.0, sigmaY: 150.0),
                child: Container(decoration: const BoxDecoration(color: Colors.transparent)),
              ),

              // --- CONTENT ---
              SizedBox(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // City + status
                      Text("📍 $cityTitle", style: const TextStyle(color: Colors.white)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            _connected ? Icons.check_circle : Icons.sync,
                            size: 16,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _connected ? 'Live connected' : 'Waiting for live data...',
                            style: TextStyle(color: Colors.white.withOpacity(0.9)),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      Text(
                        _greeting(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Optional image
                      Center(
                        child: Image.asset(
                          heroImagePath,
                          height: 180,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            // In case asset doesn't exist, don't crash
                            return const SizedBox(height: 180);
                          },
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Temperature
                      Center(
                        child: Text(
                          '${_fmt(temp, digits: 1)}℃',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 65,
                            color: Colors.white,
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      // Static label (you can later compute based on thresholds)
                      Center(
                        child: Text(
                          (_alertLevel != null && _alertLevel!.toUpperCase() == 'RED')
                              ? "ALERT"
                              : "CLOUDY",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 25,
                            color: Colors.white,
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      Center(
                        child: Text(
                          'Last update • ${_fmtTime(_metrics.lastUpdated)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w200,
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      if (_alertLevel != null)
                        _AlertBanner(
                          level: _alertLevel!,
                          text: _alertText,
                        ),

                      const SizedBox(height: 40),

                      // --- METRICS ROWS (like your new UI) ---
                      _TwoColsRow(
                        leftIcon: Icons.air,
                        leftLabel: "PM10",
                        leftValue: "${_fmt(_metrics.pm10)} µg/m³",
                        rightIcon: Icons.air,
                        rightLabel: "PM2.5",
                        rightValue: "${_fmt(_metrics.pm25)} µg/m³",
                      ),

                      const SizedBox(height: 15),

                      _TwoColsRow(
                        leftIcon: Icons.water_drop,
                        leftLabel: "Humidity",
                        leftValue: "${_fmt(_metrics.humidity, digits: 0)} %",
                        rightIcon: Icons.wind_power,
                        rightLabel: "Wind",
                        rightValue: "${_fmt(_metrics.wind)} m/s",
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color.fromARGB(255, 8, 9, 42),
        currentIndex: _selectedIndex,
        onTap: _navigateBottomBar,
        selectedItemColor: const Color.fromARGB(255, 177, 185, 197),
        unselectedItemColor: Colors.white,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.location_on),
            label: "My Location",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.location_city),
            label: "All",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: "Map",
          ),
        ],
      ),
    );
  }
}

// ---------- Small UI pieces ----------
class _AlertBanner extends StatelessWidget {
  const _AlertBanner({required this.level, this.text});

  final String level;
  final String? text;

  @override
  Widget build(BuildContext context) {
    final isRed = level.toUpperCase() == 'RED';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
        color: Colors.white.withOpacity(0.08),
      ),
      child: Row(
        children: [
          Icon(isRed ? Icons.warning : Icons.info, color: Colors.white),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text ?? (isRed ? 'Air quality alert' : 'All good'),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(width: 10),
          Text(level.toUpperCase(), style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}

class _TwoColsRow extends StatelessWidget {
  const _TwoColsRow({
    required this.leftIcon,
    required this.leftLabel,
    required this.leftValue,
    required this.rightIcon,
    required this.rightLabel,
    required this.rightValue,
  });

  final IconData leftIcon;
  final String leftLabel;
  final String leftValue;

  final IconData rightIcon;
  final String rightLabel;
  final String rightValue;

  @override
  Widget build(BuildContext context) {
    Widget cell(IconData icon, String label, String value) {
      return Expanded(
        child: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        cell(leftIcon, leftLabel, leftValue),
        const SizedBox(width: 18),
        cell(rightIcon, rightLabel, rightValue),
      ],
    );
  }
}
