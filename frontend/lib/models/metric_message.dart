class MetricMessage {
  final String area;
  final String metric;
  final double value;
  final DateTime? timestamp;

  MetricMessage({
    required this.area,
    required this.metric,
    required this.value,
    this.timestamp,
  });

  factory MetricMessage.fromJson(Map<String, dynamic> json) {
    return MetricMessage(
      area: (json['area'] ?? 'unknown').toString(),
      metric: (json['metric'] ?? 'unknown').toString(),
      value: (json['value'] is num) ? (json['value'] as num).toDouble() : 0.0,
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'].toString())
          : null,
    );
  }
}
