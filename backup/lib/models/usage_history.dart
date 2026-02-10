class UsageHistory {
  final String id;
  final DateTime date;
  final double totalKWh;
  final double totalCost;

  UsageHistory({
    required this.id,
    required this.date,
    required this.totalKWh,
    required this.totalCost,
  });

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'totalKWh': totalKWh,
      'totalCost': totalCost,
    };
  }

  factory UsageHistory.fromMap(Map<String, dynamic> map, String id) {
    final dynamic dateValue = map['date'];
    DateTime parsedDate = DateTime.now();
    
    if (dateValue is String) {
      parsedDate = DateTime.parse(dateValue);
    }

    return UsageHistory(
      id: id,
      date: parsedDate,
      totalKWh: (map['totalKWh'] ?? 0).toDouble(),
      totalCost: (map['totalCost'] ?? 0).toDouble(),
    );
  }
}
