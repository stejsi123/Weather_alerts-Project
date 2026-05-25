class AlertMessage {
  final String area;
  final String metric;
  final String level;
  final double value;
  final double threshold;
  final DateTime? timestamp;
  final String? reason;

  AlertMessage({
    required this.area,
    required this.metric,
    required this.level,
    required this.value,
    required this.threshold,
    this.timestamp,
    this.reason,
  });

  factory AlertMessage.fromJson(Map<String, dynamic> json) {
    return AlertMessage(
      area: (json['area'] ?? 'unknown').toString(),
      metric: (json['metric'] ?? 'unknown').toString(),
      level: (json['level'] ?? 'GREEN').toString(),
      value: (json['value'] is num) ? (json['value'] as num).toDouble() : 0.0,
      threshold: (json['threshold'] is num) ? (json['threshold'] as num).toDouble() : 0.0,
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'].toString())
          : null,
      reason: json['reason']?.toString(),
    );
  }
}
