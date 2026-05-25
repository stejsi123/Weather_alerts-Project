class LiveCityMetrics {
  double? pm10;
  double? pm25;
  double? temperature;
  double? humidity;
  double? wind;

  DateTime? lastUpdated;

  void update(String metric, double value, DateTime? ts) {
    final m = metric.toLowerCase();
    if (m == 'pm10') {
      pm10 = value;
    } else if (m == 'pm25') pm25 = value;
    else if (m == 'temperature') temperature = value;
    else if (m == 'humidity') humidity = value;
    else if (m == 'wind') wind = value;

    lastUpdated = ts ?? DateTime.now();
  }
}
